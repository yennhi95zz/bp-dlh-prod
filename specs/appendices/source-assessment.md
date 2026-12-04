# Source assessment — inspected workbook

**Observed on 4 December 2026.** Source: [games-db workbook](https://docs.google.com/spreadsheets/d/1gvZMlP0BfqMfcd_2bpoJh_C-FvV4wOgKhKPd02FGdTk/edit?gid=260401#gid=260401). Read-only inspection; no spreadsheet writes or sharing changes.

## Method and limits

Read workbook metadata, all 39 header rows and samples, then all configured data columns across every tab in bounded blocks of at most 1,000 rows. Counts below exclude the header and entirely blank rows. Allocated grid size is not record count. Repeated the 129-block pass: returned values were identical and the modification marker stayed 2026-12-04T07:55:35.536Z before and after that pass. This is a consistent observed read, not a transactional Google Sheets snapshot. The workbook may change after inspection.

Checked unique first-column IDs in identity/record tables, blank fields, exact foreign-key membership, normalized name collisions, source URL duplicates and provenance subject references. Normalized names use Unicode NFKC, lowercase, trimmed and collapsed whitespace; no fuzzy matching. All 32 listed direct FK paths passed and all 25,930 polymorphic observation subjects resolved to their declared record type. This does not validate the truth, recency or redistribution rights of the underlying websites. Source websites were not crawled as part of profiling. Formatting, formulas, validation and hidden-tab access controls were not audited; counts are returned cell values.

No private contact values, names, raw profiles or complete row exports are reproduced here. All source assertions remain unverified research claims until steward review.

## Complete inventory

All tables have a header in row 1. Sheet IDs remain important across tab renames. The first three tabs are hidden; all others were visible in metadata.

| Tab | sheetId / gid | Populated records | Allocated grid | Header fields |
|---|---:|---:|---|---|
| 2026 Games Events | 209288288 | 49 | 1000 × 26 | Event name; Start date; End date; Status; Region; Country / market; City; Venue; Audience; Focus area; Size; Size metric; Size basis; Event source; Supporting source; Notes |
| 2027 Games Events | 20271202 | 50 | 1000 × 26 | Event name; Start date; End date; Status; Region; Country / market; City; Venue; Audience; Focus area; Size; Size metric; Size basis; Event source; Supporting source; Notes |
| Past Event Participants | 20261204 | 1,419 | 1470 × 16 | Event name; Event end date; City; Country / market; Category; Name or source title; Organization; Role, tier, booth or detail; Evidence basis; Source URL; Organization website |
| Events | 260401 | 99 | 150 × 20 | Event ID; Year; Event name; Start date; End date; Status; Region; Country / market; City; Venue; Audience; Focus area; Size; Size metric; Size basis; Event source ID; Supporting source ID; Notes; created_at; updated_at |
| Companies | 260402 | 10,574 | 10582 × 10 | Company ID; Company or organization name; Website |
| People | 260403 | 1,911 | 1912 × 10 | Person ID; Full name |
| Participants | 260404 | 9,323 | 9324 × 10 | Participation ID; Event ID; Company ID; Person ID; Category; Role, tier, booth or detail; Evidence basis; Source ID |
| Sources | 260405 | 464 | 465 × 10 | Source ID; Event ID; Source URL; Source title; Source category; Notes |
| Event Metrics | 260406 | 26 | 150 × 10 | Metric ID; Event ID; Reported figure; Detail; Evidence basis; Source ID; created_at; updated_at |
| Contacts | 260407 | 235 | 356 × 12 | Contact ID; Company ID; Person ID; Name; Contact type; Contact value; Purpose or notes; Source URL; created_at; updated_at |
| Sessions | 260408 | 23 | 150 × 15 | Session ID; Event ID; Agenda session ID; Track; Local time; Session title; Format; Topic summary; Evidence status; Source ID; Agenda URL; Recording URL; Slides URL; created_at; updated_at |
| Session Speakers | 260409 | 47 | 150 × 10 | Session Speaker ID; Session ID; Person ID; Source ID; created_at; updated_at |
| Roster Coverage | 260410 | 97 | 150 × 12 | Event ID; Event name; Linked organizations; Linked people; Participation records; Published size; Size metric; Size basis; Coverage note |
| Company Profiles | 260411 | 4,036 | 4044 × 13 | Company ID; Organization; Country / territory in source; City in source; Ecosystem roles; Company status; Company profile; Website; Profile source; Evidence basis; Event editions linked; Event IDs; Checked |
| Game Credits | 260412 | 3,859 | 3860 × 8 | Company ID; Organization; Game title; Credit type; Release status; Release date / year; Source; Checked |
| Key Members | 260413 | 314 | 315 × 8 | Company ID; Organization; Person ID; Full name; Role / affiliation; Evidence basis; Source; Checked |
| Database Guide | 260414 | 8 | 100 × 2 | Topic; How to read the database |
| companies_v2 | 260420 | 10,574 | 10575 × 4 | company_id; canonical_name; created_at; updated_at |
| people_v2 | 260421 | 1,911 | 1912 × 4 | person_id; full_name; created_at; updated_at |
| company_profile_history | 260422 | 4,036 | 4037 × 14 | company_profile_id; company_id; display_name; website; operating_status; profile_summary; valid_from; valid_to; is_current; date_basis; source_id; observed_on; created_at; updated_at |
| company_locations | 260423 | 3,870 | 3871 × 11 | company_location_id; company_id; country_label; city; location_type; valid_from; valid_to; source_id; observed_on; created_at; updated_at |
| company_ecosystem_roles | 260424 | 4,518 | 4519 × 9 | company_ecosystem_role_id; company_id; role_code; valid_from; valid_to; source_id; observed_on; created_at; updated_at |
| organization_roles | 260425 | 314 | 315 × 11 | organization_role_id; company_id; person_id; role_title; role_status; valid_from; valid_to; source_id; observed_on; created_at; updated_at |
| games | 260426 | 3,854 | 3855 × 5 | game_id; display_title; identity_basis; created_at; updated_at |
| game_credits_v2 | 260427 | 3,859 | 3860 × 8 | game_credit_id; game_id; company_id; credit_type; source_id; observed_on; created_at; updated_at |
| game_releases | 260428 | 10 | 100 × 6 | release_id; game_id; platform_code; market_code; created_at; updated_at |
| game_release_history | 260429 | 10 | 100 × 14 | release_state_id; release_id; release_status; release_date; release_year; date_precision; valid_from; valid_to; is_current; date_basis; source_id; observed_on; created_at; updated_at |
| sources_v2 | 260430 | 555 | 556 × 5 | source_id; source_url; source_title; created_at; updated_at |
| source_observations | 260431 | 25,930 | 25931 × 9 | observation_id; source_id; ingestion_run_id; subject_type; subject_id; observed_on; evidence_basis; created_at; updated_at |
| entity_aliases | 260432 | 0 | 100 × 7 | alias_id; entity_type; entity_id; alias_name; source_id; created_at; updated_at |
| external_ids | 260433 | 5 | 100 × 8 | external_id; entity_type; entity_id; namespace; external_value; source_id; created_at; updated_at |
| company_relationships | 260434 | 0 | 100 × 9 | company_relationship_id; from_company_id; to_company_id; relationship_type; valid_from; valid_to; source_id; created_at; updated_at |
| entity_merges | 260435 | 0 | 100 × 9 | entity_merge_id; entity_type; retired_entity_id; surviving_entity_id; reason; merged_at; source_id; created_at; updated_at |
| ingestion_runs | 260436 | 1 | 100 × 8 | ingestion_run_id; origin; started_at; completed_at; run_status; idempotency_key; created_at; updated_at |
| event_participation | 260437 | 9,323 | 9324 × 10 | participation_id; event_id; company_id; person_id; participation_type; event_detail; evidence_basis; source_id; created_at; updated_at |
| design_checklist | 260438 | 17 | 100 × 5 | area; decision; implementation_status; created_at; updated_at |
| data_dictionary | 260439 | 226 | 227 × 8 | table_name; column_name; postgres_type; requiredness; meaning; postgres_integrity; created_at; updated_at |
| migration_checks | 260440 | 7 | 100 × 5 | check_name; result; detail; created_at; updated_at |
| event_metric_values | 260441 | 46 | 100 × 11 | event_metric_value_id; legacy_metric_id; event_id; metric_code; metric_value; comparison_operator; figure_basis; measurement_year; source_id; created_at; updated_at |

## Measured findings and design consequences

| Finding | Measurement | Required treatment |
|---|---|---|
| Overlapping legacy and v2 representations | Companies and companies_v2 each 10,574; Participants and event_participation each 9,323 | Choose canonical tabs, retain legacy as evidence and crosswalk inputs |
| Identity exceeds profile coverage | 6,538 companies have no profile row | Publish identity-only records with profile completeness flags; never infer a full profile |
| Unknown historical effective periods | All 4,036 company profiles, 3,870 locations, 4,518 ecosystem roles and 314 organization roles have blank valid_from and valid_to | Separate warehouse accepted-state validity from nullable source/business dates |
| Current-state flags are not enforced history | All 4,036 profiles carry a current flag; all date_basis values are effective_date_unknown | Seed a warehouse acceptance boundary; never backdate to company founding or source migration |
| Missing descriptive attributes | 2,385/4,036 profiles lack website; 3,290 lack summary; 2,990/3,870 locations lack city | Missingness is useful metadata, not automatically rejection |
| Uncertain operating status | 2,774 profiles Unverified; other labels include Active, Operating, Closed and Closure reported | Controlled vocabulary with raw label retained; closure report is not a confirmed closure |
| Location ambiguity | Source guide says source location can mean office/directory location rather than headquarters | Preserve country_label and location_type; do not invent HQ country |
| Provisional games | 3,849/3,854 identity_basis values provisional_company_title; five storefront_id | Keep IDs stable and identity confidence explicit; no title-only merges |
| Ambiguous game credits | 2,902 portfolio_association, 951 developer, six publisher | Keep each credit meaning; do not upgrade association into development/publishing |
| Name collisions | Company names: two collision groups/two excess rows; people: 47/57; game titles: 217/250 | Candidates for review, not proven duplicate identities |
| Sparse release coverage | Ten release identities/states; six lack exact release_date; eight lack release_year | Date precision explicit; coverage of releases is incomplete |
| Date-only provenance gap | 9,323/25,930 observations have no observed_on | Preserve null plus ingestion timestamp and observation_date_basis; no fake research date |
| Legacy source namespace differs | 464 legacy source rows, 429 distinct exact URLs; 555 v2 sources with no duplicate exact URL | Many-to-one SRC → SRCV crosswalk through exact URL; normalize only under review |
| Missing source titles | 194/555 v2 sources lack title | URL still identifies source; completeness warning, not fabricated titles |
| Participants may identify both parties | 1,579 records identify person and company; 401 lack company, 7,343 lack person; none lack both | Require at least one party, permit both; company is event-context affiliation |
| Statistics mix meanings | 26 text metric reports become 46 parsed values; 44 lack measurement_year | Keep original text, metric, bound/operator, actual/forecast and measured period separate |
| Sessions are agenda evidence | 23 sessions; recording and slides fields all blank | Scheduled/published does not prove delivered attendance or a talk recording |
| Contacts mix organizations and people | 235 records; 199 LinkedIn, 21 work email, 11 contact form, three business phone, one speaker profile | Restricted dataset and purpose review; exclude from default paid extract |
| Empty extension tables | entity_aliases, company_relationships and entity_merges contain no data | Ready schema, not functioning identity resolution or ownership intelligence |
| Existing schema guidance is PostgreSQL-specific | data_dictionary uses postgres_type; migration_checks lists physical controls as pending | Translate into BigQuery types; implement explicit quality gates, not PostgreSQL indexes |

Missing fields are counted from the observed values, not inferred from grid dimensions. “No duplicate source URL” means exact returned URL strings only; redirects and alternate URLs can still refer to the same document.

## Direct foreign-key checks

Each check ignores nullable blank child values and verifies every nonblank value against its declared parent ID set. All returned zero unresolved values.

| Child table | Checked column | Parent |
|---|---|---|
| company_profile_history | company_id | companies_v2 |
| company_profile_history | source_id | sources_v2 |
| company_locations | company_id | companies_v2 |
| company_locations | source_id | sources_v2 |
| company_ecosystem_roles | company_id | companies_v2 |
| company_ecosystem_roles | source_id | sources_v2 |
| organization_roles | company_id | companies_v2 |
| organization_roles | person_id | people_v2 |
| organization_roles | source_id | sources_v2 |
| game_credits_v2 | game_id | games |
| game_credits_v2 | company_id | companies_v2 |
| game_credits_v2 | source_id | sources_v2 |
| game_releases | game_id | games |
| game_release_history | release_id | game_releases |
| game_release_history | source_id | sources_v2 |
| source_observations | source_id | sources_v2 |
| source_observations | ingestion_run_id | ingestion_runs |
| event_participation | event_id | Events |
| event_participation | company_id | companies_v2 |
| event_participation | person_id | people_v2 |
| event_participation | source_id | sources_v2 |
| event_metric_values | event_id | Events |
| event_metric_values | source_id | sources_v2 |
| Sessions | Event ID | Events |
| Sessions | Source ID | Sources |
| Session Speakers | Session ID | Sessions |
| Session Speakers | Person ID | people_v2 |
| Session Speakers | Source ID | Sources |
| Contacts | Company ID | companies_v2 |
| Contacts | Person ID | people_v2 |
| Events | Event source ID | Sources |
| Events | Supporting source ID | Sources |

Observation subjects additionally resolve company_profile, company_location, company_ecosystem_role, organization_role, game_credit, game_release_state and event_participation record IDs. They are not all company or game entity IDs.

## Baseline accounting

The 69,220-row canonical baseline comprises Events, companies_v2, people_v2, company_profile_history, company_locations, company_ecosystem_roles, organization_roles, games, game_credits_v2, game_releases, game_release_history, sources_v2, source_observations, entity_aliases, external_ids, company_relationships, entity_merges, ingestion_runs, event_participation, event_metric_values, Contacts, Sessions and Session Speakers. The zero-row tables contribute zero. This total excludes source browsing copies, legacy metric reports and derived reports; those can still be archived as Bronze.

The workbook's migration checks report preserved IDs and no broken seed foreign keys. Independent checks here confirm the direct paths listed above; they do not imply enforced constraints in Sheets or BigQuery.

## Open evidence gaps

- No measured GCP logical/physical storage, query volume, ingest runtime, concurrency or API demand exists.
- Workbook created_at/updated_at values largely describe migration, not original collection history.
- Existing sources lack a commercial licensing registry and field-level release decisions.
- Country normalization, subsidiary/brand distinctions, provisional game matching, source-date recovery and outlier checking still need a steward.
- No production transactional controls, backup drills or deployed history pipeline were observed in the repository.
