# Contributing to NGSForge

Thank you for helping improve NGSForge. This is both a learning repository and a
research-software project. Contributions should make the science, implementation,
validation, or reproducibility clearer.

## Before starting

1. Read `README.md` and `docs/PROJECT_CHARTER.md`.
2. Check existing issues and the roadmap before starting duplicate work.
3. For a substantial change, open an issue describing the problem and proposed design.
4. For algorithmic or scientific changes, include relevant literature and assumptions.
5. Never add private genomic data, credentials, or data whose licence/terms do not
   permit redistribution.

## Development principles

- Prefer small, reviewable changes.
- Keep reusable package code in `src/ngsforge/`.
- Keep exploratory work in `notebooks/` and controlled experiments in `experiments/`.
- Add tests for implementation changes.
- Document public APIs, assumptions, input formats, and failure modes.
- Benchmark performance claims against a defined baseline and dataset.
- Preserve existing file formats and interfaces unless a migration is documented.

## Local checks

The initial scaffold provides a minimal smoke test. Run:

```bash
uv run --with pytest pytest -q
uv run --with ruff ruff check src tests
uv run --with ruff ruff format --check src tests
```

As project dependencies and tooling are formalized, these commands will move into
managed dependency groups in `pyproject.toml`.

## Research contributions

For a new algorithm or model, provide:

- Problem statement and motivation.
- Relevant related work and citations.
- Mathematical formulation or model assumptions.
- Baseline methods and datasets.
- Reproducible configuration and software versions.
- Evaluation metrics and leakage controls.
- Ablations, limitations, and negative results where relevant.

Use the templates in `docs/templates/` and `templates/`.

## Pull requests

Complete the pull-request template, link related issues, explain how the change was
validated, and identify any data, dependency, or compatibility implications.

By contributing, you agree that your contribution is submitted under the repository's
license once the maintainers select and publish one. Until a license is selected, do
not assume that external reuse rights have been granted.
