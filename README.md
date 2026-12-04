# BytePilot Data Lakehouse (bp-dlh-prod)

Specification-first repository for a global games industry intelligence lakehouse on Google Cloud Platform.

**Status:** Design / Phase 1. No cloud resources or pipelines have been deployed.

## Source and objectives

- Initial inventory: [Google Sheets input](https://docs.google.com/spreadsheets/d/1gvZMlP0BfqMfcd_2bpoJh_C-FvV4wOgKhKPd02FGdTk/edit?gid=260401#gid=260401)
- Data discovery/enrichment: ChatGPT or Claude assisted research, with source evidence and human verification.
- Storage/analytics: GCP, prioritizing free-tier eligibility and low running costs.
- History: SCD Type 2 for change-tracked entities.
- Future goal: trustworthy, licensable games-industry intelligence products.

See [specs/README.md](specs/README.md) for the specification index, assumptions, decisions and acceptance criteria.

**Do not put credentials, private contacts, scraped personal data, or production exports in Git.** This repository is currently public. 
