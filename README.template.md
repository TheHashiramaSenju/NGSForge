# NGSForge

**NGS Algorithm & Systems Research Lab**

> Understand. Implement. Optimize. Discover.

NGSForge is a long-running learning and research project focused on next-generation
sequencing (NGS), computational genomics, algorithm engineering, scientific machine
learning, high-performance computing, and reproducible research workflows.

This repository is developed incrementally. The directory structure is a roadmap,
not a claim that every module is implemented or production-ready.

## Project goals

1. Understand sequencing technologies, data formats, biological assumptions, and
   statistical foundations.
2. Implement selected algorithms to understand their mechanics and limitations.
3. Use mature, community-standard tools for infrastructure and baseline comparisons.
4. Reproduce published methods before proposing modifications.
5. Benchmark accuracy, runtime, memory use, scalability, and robustness.
6. Build reusable, configuration-driven workflows that research teams can adopt.

## Current status

Early-stage learning and architecture setup. See [the roadmap](docs/ROADMAP.md) and
[the project charter](docs/PROJECT_CHARTER.md) for scope and staged milestones.

## Development environment

The project uses [uv](https://docs.astral.sh/uv/) for Python project and dependency
management. Start by inspecting the existing `pyproject.toml`; do not replace it
blindly. A reproducible environment can be created with:

```bash
uv sync
uv run pytest
```

The initial scaffold keeps dependencies deliberately minimal. Add a dependency only
when a learning milestone or implementation needs it, and commit the resulting
`pyproject.toml` and `uv.lock` changes together.

## Repository map

- `src/ngsforge/` — reusable Python package code.
- `workflows/` — Nextflow DSL2 workflows and reusable components.
- `config/`, `schemas/` — user configuration, presets, and validation schemas.
- `data/` — data-zone structure; raw, private, and large datasets are excluded from Git.
- `experiments/`, `notebooks/` — exploratory work and controlled experiments.
- `papers/` — literature reviews, paper notes, and reproductions.
- `benchmarks/` — benchmark definitions, truth sets, metrics, and reports.
- `tests/` — unit, integration, end-to-end, property, and performance tests.
- `docs/` — technical, research, architecture, and reproducibility documentation.

## Scientific integrity

- Distinguish established results, hypotheses, and personal interpretations.
- Cite papers, software, datasets, and reference resources.
- Record versions, accessions, checksums, parameters, and random seeds.
- Prevent sample-, donor-, and genomic-region leakage in model evaluation.
- Report limitations and negative results, not only successful experiments.
- Do not claim novelty until the relevant literature has been reviewed.

Read [the citation policy](docs/research/CITATION_POLICY.md) and
[the reproducibility guide](docs/REPRODUCIBILITY.md).

## Data and privacy

Do not commit human genomic data, controlled-access data, credentials, or private
sample metadata. Check the applicable dataset terms before downloading, processing,
sharing, or publishing any data. See [data management](docs/DATA_MANAGEMENT.md).

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Issues and pull requests should be small,
reproducible, and linked to a learning objective, bug, experiment, or research question.

## Citation

A draft `CITATION.cff` is provided. Complete its author metadata and release details
before asking others to cite a public release. See [CITATION.cff](CITATION.cff).

## License

No license has been selected yet. Review `LICENSE_DECISION.md` before making the
repository public or inviting external reuse. Do not assume that public visibility
alone grants permission to reuse the code.
