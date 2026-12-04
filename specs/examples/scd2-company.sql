-- PROPOSED REFERENCE ONLY. Not deployed, not executed in BigQuery.
-- GoogleSQL; datasets and location must be approved and created separately.
-- Run DDL separately from the transaction script. CREATE IF NOT EXISTS does not
-- migrate an existing schema. Validate schema compatibility before use.
-- Execute the DML script with named parameters:
-- @run_id STRING, @input_sha256 STRING, @accepted_at TIMESTAMP,
-- @accepted_by STRING. Parameters are immutable across retries.
-- Preconditions: single active writer under the GCS lease; immutable staging;
-- full resolved snapshots, approved claims, normalized values, parent company
-- IDs and observations already loaded or included in the wider publication unit.
-- The unit ledger below commits only company history, not the entire lakehouse.

CREATE TABLE IF NOT EXISTS bp_silver.company (
  company_id STRING NOT NULL,
  canonical_name STRING NOT NULL,
  identity_status STRING NOT NULL,
  merged_into_id STRING,
  created_at TIMESTAMP NOT NULL,
  updated_at TIMESTAMP NOT NULL
) CLUSTER BY company_id;

CREATE TABLE IF NOT EXISTS bp_stage.company_accepted (
  run_id STRING NOT NULL,
  record_id STRING NOT NULL,
  company_id STRING NOT NULL,
  display_name STRING NOT NULL,
  website STRING,
  operating_status STRING NOT NULL,
  operating_status_raw STRING,
  profile_summary STRING,
  founded_year INT64,
  founded_date_precision STRING,
  is_deleted BOOL NOT NULL,
  source_effective_from DATE,
  source_effective_to DATE,
  date_basis STRING NOT NULL,
  observation_ids ARRAY<STRING>
) OPTIONS (expiration_timestamp = TIMESTAMP_ADD(CURRENT_TIMESTAMP(), INTERVAL 2 DAY));

CREATE TABLE IF NOT EXISTS bp_silver.company_history (
  version_sk STRING NOT NULL,
  company_id STRING NOT NULL,
  display_name STRING NOT NULL,
  website STRING,
  operating_status STRING NOT NULL,
  operating_status_raw STRING,
  profile_summary STRING,
  founded_year INT64,
  founded_date_precision STRING,
  is_deleted BOOL NOT NULL,
  source_effective_from DATE,
  source_effective_to DATE,
  date_basis STRING NOT NULL,
  attr_hash STRING NOT NULL,
  hash_schema_version STRING NOT NULL,
  valid_from TIMESTAMP NOT NULL,
  valid_to TIMESTAMP,
  is_current BOOL NOT NULL,
  run_id STRING NOT NULL,
  accepted_by STRING NOT NULL,
  observation_ids ARRAY<STRING>,
  created_at TIMESTAMP NOT NULL,
  updated_at TIMESTAMP NOT NULL
) CLUSTER BY company_id;

CREATE TABLE IF NOT EXISTS bp_ops.unit_commit (
  publication_unit STRING NOT NULL,
  run_id STRING NOT NULL,
  input_sha256 STRING NOT NULL,
  accepted_at TIMESTAMP NOT NULL,
  committed_at TIMESTAMP NOT NULL,
  changed_entities INT64 NOT NULL
) CLUSTER BY publication_unit, run_id;

-- END OF DDL. The following is one separate parameterized script.

ASSERT @run_id IS NOT NULL AND LENGTH(@run_id) > 0 AS 'run_id required';
ASSERT @input_sha256 IS NOT NULL AND LENGTH(@input_sha256) = 64
  AS 'manifest SHA-256 required';
ASSERT @accepted_at IS NOT NULL AS 'immutable acceptance boundary required';
ASSERT @accepted_by IS NOT NULL AND LENGTH(@accepted_by) > 0
  AS 'acceptance authority required';

CREATE TEMP TABLE candidates AS
SELECT
  s.*,
  'company_profile_v1' AS hash_schema_version,
  TO_HEX(SHA256(TO_JSON_STRING(STRUCT(
    'company_profile_v1' AS schema_version,
    display_name AS display_name,
    website AS website,
    operating_status AS operating_status,
    operating_status_raw AS operating_status_raw,
    profile_summary AS profile_summary,
    founded_year AS founded_year,
    founded_date_precision AS founded_date_precision,
    is_deleted AS is_deleted,
    source_effective_from AS source_effective_from,
    source_effective_to AS source_effective_to,
    date_basis AS date_basis
  )))) AS attr_hash
FROM bp_stage.company_accepted AS s
WHERE run_id = @run_id;

ASSERT NOT EXISTS (
  SELECT 1 FROM candidates
  WHERE TRIM(company_id) = '' OR TRIM(display_name) = ''
    OR TRIM(operating_status) = '' OR TRIM(date_basis) = ''
    OR ARRAY_LENGTH(observation_ids) = 0 AND NOT is_deleted
    OR observation_ids IS NULL
    OR (source_effective_from IS NOT NULL
        AND source_effective_to IS NOT NULL
        AND source_effective_to <= source_effective_from)
) AS 'invalid or unsupported accepted snapshot';

ASSERT NOT EXISTS (
  SELECT 1 FROM candidates
  GROUP BY record_id
  HAVING COUNT(DISTINCT TO_JSON_STRING(STRUCT(company_id, attr_hash))) > 1
) AS 'record ID reused for a different payload';

ASSERT NOT EXISTS (
  SELECT 1 FROM candidates GROUP BY company_id
  HAVING COUNT(DISTINCT attr_hash) > 1
) AS 'multiple business states in one batch need review or ordered replay';

ASSERT NOT EXISTS (
  SELECT 1 FROM candidates AS c
  LEFT JOIN bp_silver.company AS p USING (company_id)
  WHERE p.company_id IS NULL
) AS 'unresolved company identity';

-- Identical business snapshots may share evidence; retain every observation ID.
-- Distinct state transitions are rejected above, never silently last-row-wins.
CREATE TEMP TABLE incoming AS
SELECT
  c.* EXCEPT (observation_ids),
  ARRAY(
    SELECT DISTINCT oid
    FROM candidates AS c2, UNNEST(c2.observation_ids) AS oid
    WHERE c2.company_id = c.company_id
    ORDER BY oid
  ) AS observation_ids,
  TO_HEX(SHA256(TO_JSON_STRING(STRUCT(
    'company' AS entity_type, c.company_id AS entity_id, @run_id AS run_id
  )))) AS version_sk
FROM candidates AS c
QUALIFY ROW_NUMBER() OVER (
  PARTITION BY company_id ORDER BY record_id
) = 1;

BEGIN TRANSACTION;

ASSERT (
  SELECT COUNT(*) FROM bp_ops.unit_commit
  WHERE publication_unit = 'company_history' AND run_id = @run_id
) <= 1 AS 'duplicate unit ledger key';

ASSERT NOT EXISTS (
  SELECT 1 FROM bp_ops.unit_commit
  WHERE publication_unit = 'company_history' AND run_id = @run_id
    AND (input_sha256 != @input_sha256 OR accepted_at != @accepted_at)
) AS 'same run_id has different input or acceptance boundary';

IF NOT EXISTS (
  SELECT 1 FROM bp_ops.unit_commit
  WHERE publication_unit = 'company_history' AND run_id = @run_id
) THEN

  ASSERT NOT EXISTS (
    SELECT 1 FROM bp_ops.unit_commit
    WHERE publication_unit = 'company_history' AND accepted_at >= @accepted_at
  ) AS 'out-of-order acceptance run; queue or rebuild explicitly';

  ASSERT NOT EXISTS (
    SELECT 1 FROM bp_silver.company_history GROUP BY company_id
    HAVING COUNTIF(is_current) != 1
  ) AS 'pre-existing current-row invariant failure';

  CREATE TEMP TABLE changes AS
  SELECT i.*
  FROM incoming AS i
  LEFT JOIN bp_silver.company_history AS h
    ON h.company_id = i.company_id AND h.is_current
  WHERE h.company_id IS NULL OR h.attr_hash != i.attr_hash;

  -- Close current rows for changed entities. New identities have no match.
  MERGE bp_silver.company_history AS t
  USING changes AS s
  ON t.company_id = s.company_id AND t.is_current
  WHEN MATCHED THEN UPDATE SET
    valid_to = @accepted_at,
    is_current = FALSE,
    updated_at = @accepted_at;

  -- Insert new and changed versions. An update arm alone cannot also insert.
  MERGE bp_silver.company_history AS t
  USING changes AS s
  ON t.version_sk = s.version_sk
  WHEN NOT MATCHED THEN INSERT (
    version_sk, company_id, display_name, website, operating_status,
    operating_status_raw, profile_summary, founded_year, founded_date_precision,
    is_deleted, source_effective_from, source_effective_to, date_basis,
    attr_hash, hash_schema_version, valid_from, valid_to, is_current,
    run_id, accepted_by, observation_ids, created_at, updated_at
  ) VALUES (
    s.version_sk, s.company_id, s.display_name, s.website, s.operating_status,
    s.operating_status_raw, s.profile_summary, s.founded_year,
    s.founded_date_precision, s.is_deleted, s.source_effective_from,
    s.source_effective_to, s.date_basis, s.attr_hash, s.hash_schema_version,
    @accepted_at, NULL, TRUE, @run_id, @accepted_by,
    s.observation_ids, @accepted_at, @accepted_at
  );

  ASSERT NOT EXISTS (
    SELECT 1 FROM bp_silver.company_history GROUP BY company_id
    HAVING COUNTIF(is_current) != 1
  ) AS 'must have one current row including tombstones';

  ASSERT NOT EXISTS (
    SELECT 1 FROM bp_silver.company_history GROUP BY version_sk
    HAVING COUNT(*) > 1
  ) AS 'duplicate surrogate version key';

  ASSERT NOT EXISTS (
    SELECT 1 FROM bp_silver.company_history
    WHERE is_current != (valid_to IS NULL)
      OR valid_to <= valid_from
  ) AS 'invalid interval or current flag';

  ASSERT NOT EXISTS (
    SELECT 1 FROM (
      SELECT company_id, valid_to,
        LEAD(valid_from) OVER (
          PARTITION BY company_id ORDER BY valid_from
        ) AS next_from
      FROM bp_silver.company_history
    )
    WHERE next_from IS NOT NULL
      AND (valid_to IS NULL OR valid_to > next_from)
  ) AS 'overlapping accepted-state intervals';

  INSERT INTO bp_ops.unit_commit
  SELECT 'company_history', @run_id, @input_sha256, @accepted_at,
    CURRENT_TIMESTAMP(), COUNT(*) FROM changes;

END IF;

COMMIT TRANSACTION;

-- Evidence-only refreshes do not create profile versions. Every new observation,
-- claim and selection decision must still be preserved in their own tables by
-- the wider publication process. This script does not ingest those tables.
