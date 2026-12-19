# Data directory

Use this directory as a data-zone convention, not as a place to commit bulk genomic data.

- `raw/`: immutable source data; keep bulk data outside Git.
- `interim/`: temporary intermediate data; excluded from Git.
- `processed/`: derived datasets; excluded from Git by default.
- `references/`: reference genomes and annotations; store externally and record release/checksum.
- `metadata/`: safe provenance and accession metadata; inspect for sensitive fields.
- `test/`: small synthetic fixtures suitable for version control.

For each dataset, record source, accession, version, retrieval date, checksum, terms of use,
and processing history. See `docs/DATA_MANAGEMENT.md`.
