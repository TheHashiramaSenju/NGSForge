# Data management and governance

## Data classes

- **Synthetic test data:** generated specifically for tests; may be versioned if small.
- **Public research data:** downloaded from an authoritative repository; follow its
  terms, attribution requirements, and redistribution restrictions.
- **Controlled-access data:** keep outside Git and only in approved storage and compute
  environments; follow access agreements and institutional policies.
- **Human genomic data:** treat as potentially identifying and sensitive even when
  direct identifiers are absent.
- **Derived data:** assess whether derived outputs remain sensitive or restricted.

## Repository rules

- Commit metadata, scripts, checksums, accessions, and download instructions—not bulk
  FASTQ/BAM/CRAM/VCF/reference datasets.
- Never commit credentials, access tokens, private keys, consent forms, or identifiable
  sample metadata.
- Use synthetic fixtures for issues, tests, and examples.
- Check licenses and data-use agreements before redistribution.
- Record provenance and checksums for every benchmark input.

## Storage and retention

Choose storage and retention according to data sensitivity, access terms, and the
requirements of the institution or data provider. Git is not a data lake or secure
storage system.
