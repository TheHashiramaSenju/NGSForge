# Reproducibility guide

Every material experiment should record:

- Git commit and dirty/clean working-tree status.
- Python, uv, Nextflow, OS, and container/runtime versions.
- Package lockfile and external tool/container versions.
- Input dataset accession and checksum; do not copy controlled data into the repository.
- Reference genome build, FASTA checksum, and annotation release.
- Full resolved configuration and sample-sheet version (with sensitive fields removed).
- Random seeds, data splits, filters, and genomic regions.
- Execution profile, CPU/GPU model, allocated resources, and relevant system settings.
- Outputs, metrics, logs, and report locations.

Use deterministic settings where feasible, but document algorithms and hardware where
bitwise determinism is not guaranteed. Re-run a small smoke test after environment or
workflow changes.
