# Architecture overview

## Intended boundaries

- `src/ngsforge/`: reusable Python logic and public interfaces.
- `workflows/`: orchestration (initially Nextflow DSL2), not the home of core algorithms.
- `config/` and `schemas/`: user intent, presets, validation, and configuration versions.
- `integrations/`: thin adapters around established tools and libraries.
- `experiments/`: controlled investigations that may later promote into stable modules.
- `benchmarks/`: independent evaluation harnesses and benchmark definitions.
- `tui/`: user interface; it must call the same configuration and execution services as the CLI.

## Core design constraints

1. Do not duplicate the same algorithm in the TUI, CLI, and workflow layer.
2. Keep raw data out of Git; track accession, checksum, location, and permissions instead.
3. Keep pipeline configuration separate from per-sample metadata.
4. Preserve tool versions, reference builds, parameters, and output provenance.
5. Treat experimental modules as experimental until tested against defined baselines.

## Future execution flow

User TOML / TUI -> configuration model -> validation and preflight -> generated
Nextflow parameters and execution profile -> workflow processes -> standard outputs ->
provenance manifest -> benchmark/reporting.

The TUI is a presentation layer, not an independent workflow engine.
