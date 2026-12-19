#!/usr/bin/env bash
# NGSForge additive repository scaffold
# Safe by default: existing files are never overwritten.
# Usage: bash scaffold_ngsforge_full.sh [PROJECT_ROOT]

set -Eeuo pipefail

SCRIPT_VERSION="1.0.0"
ROOT_INPUT="${1:-.}"

if ! command -v bash >/dev/null 2>&1; then
  printf 'ERROR: Bash is required.\n' >&2
  exit 1
fi

if [[ ! -d "$ROOT_INPUT" ]]; then
  printf 'ERROR: Project directory does not exist: %s\n' "$ROOT_INPUT" >&2
  exit 1
fi

ROOT="$(cd "$ROOT_INPUT" && pwd -P)"

if [[ ! -f "$ROOT/pyproject.toml" ]]; then
  printf 'ERROR: No pyproject.toml found in %s\n' "$ROOT" >&2
  printf 'Run this script from the existing NGSForge uv project root.\n' >&2
  exit 1
fi

printf '\nNGSForge repository scaffold v%s\n' "$SCRIPT_VERSION"
printf 'Target: %s\n\n' "$ROOT"
printf 'Safe mode: existing files will be preserved.\n\n'

CREATED_FILES=0
SKIPPED_FILES=0

write_if_missing() {
  local relative_path="$1"
  local destination="$ROOT/$relative_path"
  mkdir -p "$(dirname "$destination")"

  if [[ -e "$destination" ]]; then
    cat >/dev/null
    printf '  SKIP    %s (already exists)\n' "$relative_path"
    SKIPPED_FILES=$((SKIPPED_FILES + 1))
  else
    cat > "$destination"
    printf '  CREATE  %s\n' "$relative_path"
    CREATED_FILES=$((CREATED_FILES + 1))
  fi
}

append_gitignore_block() {
  local marker="# >>> NGSFORGE MANAGED RULES >>>"
  local gitignore="$ROOT/.gitignore"
  local temp_file

  if [[ ! -f "$gitignore" ]]; then
    : > "$gitignore"
  fi

  if grep -Fq "$marker" "$gitignore"; then
    printf '  SKIP    .gitignore managed block (already present)\n'
    return
  fi

  temp_file="$(mktemp)"
  cat "$gitignore" > "$temp_file"
  {
    printf '\n%s\n' "$marker"
    cat <<'IGNORE'
# Python environments, caches, and build outputs
.venv/
venv/
__pycache__/
*.py[cod]
*.pyo
.pytest_cache/
.ruff_cache/
.mypy_cache/
.pyright/
.coverage
.coverage.*
htmlcov/
site/
build/
dist/
*.egg-info/

# uv and tool caches
.uv-cache/

# Jupyter transient files
.ipynb_checkpoints/

# Secrets and local environment files
.env
.env.*
!.env.example
*.pem
*.key
*.p12
*.pfx

# Local editor and operating-system files
.DS_Store
Thumbs.db
.idea/
.vscode/
*.swp
*.swo

# Sequencing data and reference data: keep metadata/instructions, not bulk data
/data/raw/**
!/data/raw/.gitkeep
/data/interim/**
!/data/interim/.gitkeep
/data/processed/**
!/data/processed/.gitkeep
/data/references/**
!/data/references/.gitkeep

# Generated outputs and large artifacts
/results/**
!/results/.gitkeep
/artifacts/models/**
!/artifacts/models/.gitkeep
/artifacts/checkpoints/**
!/artifacts/checkpoints/.gitkeep
/artifacts/embeddings/**
!/artifacts/embeddings/.gitkeep
/work/
.nextflow/
.nextflow.log*
pipeline_info/

# Local experiment outputs; keep experiment definitions and metadata
/experiments/**/outputs/
/experiments/**/runs/

# Common large sequencing / alignment / model files (do not blanket-ignore
# small, synthetic fixtures under tests/fixtures or data/test)
*.fastq
*.fastq.gz
*.fq
*.fq.gz
*.fastq.bgz
*.fq.bgz
*.bam
*.cram
*.bai
*.crai
*.vcf.gz
*.bcf
*.pod5
*.fast5
*.h5
*.hdf5
*.pt
*.pth
*.onnx
*.safetensors

# <<< NGSFORGE MANAGED RULES <<<
IGNORE
  } >> "$temp_file"
  mv "$temp_file" "$gitignore"
  printf '  UPDATE  .gitignore (appended managed rules)\n'
}

printf 'Creating directory architecture...\n'
while IFS= read -r directory; do
  # Trim leading/trailing whitespace so indented directory-list entries are safe.
  directory="${directory#"${directory%%[![:space:]]*}"}"
  directory="${directory%"${directory##*[![:space:]]}"}"
  [[ -z "$directory" || "$directory" == \#* ]] && continue
  mkdir -p "$ROOT/$directory"
done <<'DIRECTORIES'
# Python package: reusable production/research code
src/ngsforge/cli/commands
src/ngsforge/config
src/ngsforge/core
src/ngsforge/provenance
src/ngsforge/validation
src/ngsforge/io/fastq
src/ngsforge/io/fasta
src/ngsforge/io/alignment
src/ngsforge/io/variants
src/ngsforge/io/annotations
src/ngsforge/io/tabular
src/ngsforge/sequence
src/ngsforge/genomics/qc
src/ngsforge/genomics/reads
src/ngsforge/genomics/kmers
src/ngsforge/genomics/alignment
src/ngsforge/genomics/assembly
src/ngsforge/genomics/variants
src/ngsforge/genomics/transcriptomics
src/ngsforge/genomics/metagenomics
src/ngsforge/genomics/single_cell
src/ngsforge/genomics/long_reads
src/ngsforge/genomics/pangenomics
src/ngsforge/genomics/simulation
src/ngsforge/algorithms/string_matching
src/ngsforge/algorithms/sequence_alignment
src/ngsforge/algorithms/indexing
src/ngsforge/algorithms/graphs
src/ngsforge/algorithms/probabilistic
src/ngsforge/algorithms/optimization
src/ngsforge/statistics/quality
src/ngsforge/statistics/genotype
src/ngsforge/statistics/population
src/ngsforge/statistics/models
src/ngsforge/ml/data
src/ngsforge/ml/features
src/ngsforge/ml/models
src/ngsforge/ml/training
src/ngsforge/ml/inference
src/ngsforge/ml/evaluation
src/ngsforge/ml/interpretability
src/ngsforge/ml/distributed
src/ngsforge/compute/vectorization
src/ngsforge/compute/profiling
src/ngsforge/compute/memory
src/ngsforge/compute/parallel
src/ngsforge/compute/gpu
src/ngsforge/distributed/ray
src/ngsforge/distributed/spark
src/ngsforge/integrations/fastp
src/ngsforge/integrations/fastqc
src/ngsforge/integrations/multiqc
src/ngsforge/integrations/bwa_mem2
src/ngsforge/integrations/minimap2
src/ngsforge/integrations/samtools
src/ngsforge/integrations/bcftools
src/ngsforge/integrations/gatk
src/ngsforge/integrations/deepvariant
src/ngsforge/integrations/bioconductor
src/ngsforge/integrations/glow
src/ngsforge/benchmarking
src/ngsforge/reporting
src/ngsforge/tui/screens
src/ngsforge/tui/widgets
src/ngsforge/plugins

# TOML configuration, presets, and schemas
config/defaults
config/profiles/local
config/profiles/slurm
config/profiles/cloud
config/presets
config/examples
schemas

# Nextflow workflow components and example pipelines
workflows/nextflow/conf
workflows/nextflow/modules/local
workflows/nextflow/modules/nf_core
workflows/nextflow/subworkflows/local
workflows/nextflow/tests
workflows/pipelines/illumina_wgs
workflows/pipelines/long_read_wgs
workflows/pipelines/rnaseq
workflows/pipelines/variant_benchmark

# Data zones; bulk or sensitive data must remain outside Git
 data
 data/raw
 data/interim
 data/processed
 data/references
 data/metadata
 data/test/fastq
 data/test/fasta
 data/test/vcf
 data/test/expected

# Learning and research work
notebooks/00_orientation
notebooks/01_foundations
notebooks/02_genomics
notebooks/03_algorithms
notebooks/04_statistics
notebooks/05_machine_learning
notebooks/06_performance
notebooks/07_distributed
notebooks/08_research
experiments/templates
experiments/genomics
experiments/algorithms
experiments/statistics
experiments/machine_learning
experiments/systems
experiments/distributed
experiments/reproductions
papers/reading_lists
papers/reviews
papers/reproductions
papers/notes
benchmarks/datasets
benchmarks/truth_sets
benchmarks/configurations
benchmarks/metrics
benchmarks/scripts
benchmarks/reports

# Tests and test fixtures
 tests
 tests/unit
 tests/integration
 tests/e2e
 tests/property
 tests/performance
 tests/fixtures/fastq
 tests/fixtures/fasta
 tests/fixtures/sam_bam
 tests/fixtures/vcf
 tests/fixtures/reference
 tests/fixtures/expected

# Scripts and developer tooling
scripts/development
scripts/data
scripts/benchmarking
scripts/release

# Documentation
 docs
 docs/getting_started
 docs/concepts
 docs/architecture
 docs/genomics
 docs/algorithms
 docs/statistics
 docs/machine_learning
 docs/hpc_distributed
 docs/workflows
 docs/configuration
 docs/tui
 docs/research
 docs/benchmarking
 docs/decisions
 docs/standards
 docs/templates

# Templates and extension examples
templates/configurations
templates/papers
templates/experiments
templates/algorithm_proposals
examples/configurations
examples/samplesheets
examples/custom_algorithms
examples/notebooks

# Containers and deployment
containers/docker
containers/apptainer
containers/environments
deploy/hpc/slurm
deploy/cloud
 deploy/local

# Generated outputs and artifacts
results
results/reports
results/figures
results/tables
artifacts/models
artifacts/checkpoints
artifacts/embeddings
artifacts/figures

# GitHub community, automation, and project operations
.github/ISSUE_TEMPLATE
.github/workflows
.github/DISCUSSION_TEMPLATE
DIRECTORIES

# Normalize a few accidental leading spaces in the directory list are harmless

printf '\nCreating starter package and project files...\n'

write_if_missing "src/ngsforge/__init__.py" <<'EOF'
"""NGSForge: a learning and research laboratory for computational genomics.

The package starts intentionally small. Implementations will be added as each
concept is studied, tested, benchmarked, and documented.
"""
EOF

write_if_missing "tests/unit/test_package_import.py" <<'EOF'
"""Smoke test for the initial source package."""


def test_ngsforge_package_imports():
    import ngsforge

    assert ngsforge.__name__ == "ngsforge"
EOF

write_if_missing "pytest.ini" <<'EOF'
[pytest]
pythonpath = src
testpaths = tests
addopts = -ra
EOF

write_if_missing "README.template.md" <<'EOF'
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
EOF

write_if_missing "CONTRIBUTING.md" <<'EOF'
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
EOF

write_if_missing "CODE_OF_CONDUCT.md" <<'EOF'
# Code of Conduct

## Our commitment

NGSForge is a learning and research environment. We aim to make participation
respectful, constructive, inclusive, and focused on evidence and ideas.

## Expected behavior

- Be respectful and assume good faith while remaining rigorous about evidence.
- Critique methods, assumptions, code, and interpretations—not people.
- Explain technical disagreements with reproducible examples or references where
  possible.
- Acknowledge contributions and cite prior work.
- Protect privacy and do not post identifiable, controlled-access, or sensitive
  genomic data.

## Unacceptable behavior

Harassment, discrimination, intimidation, personal attacks, doxxing, deliberate
misrepresentation, and unauthorized disclosure of sensitive data are not acceptable.

## Scope and enforcement

This policy applies to project spaces, issues, pull requests, discussions, and project-
related events. Project maintainers may edit, reject, or remove contributions that
violate this policy and may restrict participation where necessary.

Report conduct concerns privately to the repository maintainers through an available
private GitHub contact channel. Do not include sensitive personal or genomic data in
public reports.

This document is a project-specific starting policy and should be reviewed as the
contributor community grows.
EOF

write_if_missing "SECURITY.md" <<'EOF'
# Security Policy

## Scope

Security reports may concern code execution, dependency vulnerabilities, credential
exposure, unsafe file handling, workflow isolation, or unintended disclosure of
research data.

## Reporting a vulnerability

Please do **not** report exploitable vulnerabilities in public issues or discussions.
Use GitHub's private vulnerability reporting feature for this repository when it is
enabled. Otherwise, contact a repository maintainer through a private GitHub channel.

Include the affected version or commit, impact, reproduction steps, and a suggested
mitigation where possible. Do not attach real human genomic data, secrets, or personal
information; use synthetic examples.

## Supported versions

During early development, only the latest development branch is expected to receive
security fixes. This policy will be updated when tagged releases are maintained.

## Data safety

NGSForge is not automatically compliant with any clinical, institutional, or
controlled-access data policy. Users are responsible for authorization, consent,
security controls, retention rules, and applicable law before processing data.
EOF

write_if_missing "SUPPORT.md" <<'EOF'
# Support

- **How-to questions:** Open a GitHub Discussion if Discussions are enabled, or an
  issue tagged `question`.
- **Bug reports:** Use the bug-report issue template with a minimal reproducible case.
- **Research questions:** Use the research-proposal template and cite relevant work.
- **Security concerns:** Follow `SECURITY.md`; do not disclose vulnerabilities publicly.
- **Data questions:** Do not upload private, identifiable, or controlled-access data.

NGSForge is an evolving research and learning project. Features may be incomplete;
check the roadmap and release notes before relying on a component.
EOF

write_if_missing "GOVERNANCE.md" <<'EOF'
# Governance

NGSForge begins as a maintainer-led learning and research project. The maintainer is
responsible for project direction, releases, repository access, and review of proposed
changes.

Technical decisions should be documented in Architecture Decision Records (ADRs) under
`docs/decisions/`. Scientific decisions should be documented in experiment records and
research notes. Contributions are reviewed for correctness, reproducibility, clarity,
maintainability, and fit with the project scope.

This governance model may be revised if the project develops a broader contributor
community.
EOF

write_if_missing "CHANGELOG.md" <<'EOF'
# Changelog

All notable project changes will be documented here. The format follows the spirit of
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and releases should use
[Semantic Versioning](https://semver.org/spec/v2.0.0.html) where applicable.

## [Unreleased]

### Added
- Initial NGSForge project scaffold and research documentation.

### Changed

### Fixed

### Removed
EOF

write_if_missing "CITATION.cff" <<'EOF'
cff-version: 1.2.0
message: "If you use NGSForge, please cite the version you used and the relevant methods or datasets. Replace the placeholder author metadata before a public release."
title: "NGSForge: NGS Algorithm and Systems Research Lab"
type: software
version: 0.0.1
abstract: >-
  A learning and research software project for next-generation sequencing,
  computational genomics, algorithm engineering, scientific machine learning,
  high-performance computing, and reproducible workflows.
authors:
  - name: "TODO: replace with the actual author or contributor list"
EOF

write_if_missing "LICENSE_DECISION.md" <<'EOF'
# License selection is pending

No software license has been selected for this repository.

Before making the repository public or accepting external contributions, the
maintainer should choose a license after considering:

- Whether the project is intended to be reused commercially.
- Whether patent grants are important.
- Whether derivative works must remain under the same license.
- Compatibility with dependencies, reference datasets, and copied code.
- Institutional, employer, or funder intellectual-property requirements.

Common options to evaluate include MIT, BSD-3-Clause, Apache-2.0, and GPL-3.0. They
are not interchangeable. Apache-2.0 includes an express patent license; copyleft
licenses impose different distribution obligations. Dataset and model licenses must
be considered separately from the repository's software license.

Do not copy a license into `LICENSE` until a deliberate choice has been made. Until
then, assume that third parties do not have permission to reuse the project merely
because the repository is publicly visible. This note is informational, not legal advice.
EOF

write_if_missing ".editorconfig" <<'EOF'
root = true

[*]
charset = utf-8
end_of_line = lf
insert_final_newline = true
indent_style = space
indent_size = 4
trim_trailing_whitespace = true

[*.{yml,yaml,json,toml,nf,md,bib,cff}]
indent_size = 2

[Makefile]
indent_style = tab
EOF

write_if_missing ".gitattributes" <<'EOF'
# Normalize text files across operating systems.
* text=auto
*.py text eol=lf
*.sh text eol=lf
*.nf text eol=lf
*.toml text eol=lf
*.yml text eol=lf
*.yaml text eol=lf
*.md text eol=lf
*.json text eol=lf
*.csv text eol=lf

# Binary scientific data should not be line-ending converted.
*.fastq binary
*.fq binary
*.bam binary
*.cram binary
*.bcf binary
*.h5 binary
*.hdf5 binary
*.pod5 binary
*.fast5 binary
*.pt binary
*.pth binary
EOF

write_if_missing "Makefile" <<'EOF'
.PHONY: help test lint format-check check tree

help:
	@printf '%s\n' 'NGSForge developer commands:' \
	  '  make test          Run tests' \
	  '  make lint          Run Ruff lint checks' \
	  '  make format-check  Check Ruff formatting' \
	  '  make check         Run all lightweight checks' \
	  '  make tree          Show repository structure'

test:
	uv run --with pytest pytest -q

lint:
	uv run --with ruff ruff check src tests

format-check:
	uv run --with ruff ruff format --check src tests

check: test lint format-check

tree:
	tree -a -L 4
EOF


write_if_missing ".github/ISSUE_TEMPLATE/bug_report.yml" <<'EOF'
name: Bug report
description: Report a reproducible defect in NGSForge.
title: "[Bug]: "
labels: ["bug", "triage"]
body:
  - type: markdown
    attributes:
      value: "Do not attach private human genomic data, credentials, or controlled-access files. Use synthetic or public test data."
  - type: input
    id: version
    attributes:
      label: NGSForge version or commit
      placeholder: "0.0.1 / commit SHA"
    validations:
      required: true
  - type: textarea
    id: environment
    attributes:
      label: Environment
      description: OS, Python, uv, Nextflow, tool/container versions, and execution profile.
    validations:
      required: true
  - type: textarea
    id: expected
    attributes:
      label: Expected behavior
    validations:
      required: true
  - type: textarea
    id: actual
    attributes:
      label: Actual behavior
    validations:
      required: true
  - type: textarea
    id: reproduce
    attributes:
      label: Minimal reproduction
      description: Include safe synthetic inputs, configuration, and exact commands.
    validations:
      required: true
  - type: textarea
    id: logs
    attributes:
      label: Relevant logs
      render: text
    validations:
      required: false
EOF

write_if_missing ".github/ISSUE_TEMPLATE/feature_request.yml" <<'EOF'
name: Feature request
description: Propose a capability or improvement.
title: "[Feature]: "
labels: ["enhancement", "triage"]
body:
  - type: textarea
    id: problem
    attributes:
      label: Problem or user need
      description: What task is currently difficult or unsupported?
    validations:
      required: true
  - type: textarea
    id: proposal
    attributes:
      label: Proposed solution
    validations:
      required: true
  - type: textarea
    id: alternatives
    attributes:
      label: Alternatives considered
    validations:
      required: false
  - type: textarea
    id: impact
    attributes:
      label: Scientific, compatibility, and maintenance implications
    validations:
      required: false
EOF

write_if_missing ".github/ISSUE_TEMPLATE/research_proposal.yml" <<'EOF'
name: Research proposal
description: Propose an algorithm, model, or computational genomics investigation.
title: "[Research]: "
labels: ["research", "needs-discussion"]
body:
  - type: textarea
    id: question
    attributes:
      label: Research question
    validations:
      required: true
  - type: textarea
    id: background
    attributes:
      label: Biological and computational background
    validations:
      required: true
  - type: textarea
    id: related_work
    attributes:
      label: Related work and citations
      description: Include DOI, PMID, arXiv, software release, or authoritative URLs.
    validations:
      required: true
  - type: textarea
    id: hypothesis
    attributes:
      label: Hypothesis and proposed method
    validations:
      required: true
  - type: textarea
    id: evaluation
    attributes:
      label: Dataset, baselines, metrics, and leakage controls
    validations:
      required: true
  - type: textarea
    id: risks
    attributes:
      label: Limitations, risks, and expected failure modes
    validations:
      required: false
EOF

write_if_missing ".github/ISSUE_TEMPLATE/config.yml" <<'EOF'
blank_issues_enabled: true
EOF

write_if_missing ".github/PULL_REQUEST_TEMPLATE.md" <<'EOF'
## Summary

Describe the change and the problem it solves.

## Change type

- [ ] Documentation or learning notes
- [ ] Bug fix
- [ ] New algorithm or model
- [ ] Workflow or integration
- [ ] Performance improvement
- [ ] Tests or infrastructure

## Scientific and technical context

- Related issue:
- Related paper / DOI / software reference:
- Assumptions or design decisions:

## Validation

- [ ] Unit tests added or updated
- [ ] Integration/workflow tests added or updated, where applicable
- [ ] Lint and formatting checks pass
- [ ] Benchmark methodology and baseline documented, where applicable
- [ ] Reproduction instructions provided

Commands and results:

## Data and reproducibility

- [ ] No private, controlled-access, or unlicensed data is included
- [ ] Data accessions, checksums, and reference versions are recorded where relevant
- [ ] Random seeds and software versions are recorded where relevant
- [ ] No credentials or secrets are included

## Limitations and compatibility

Describe known limitations, expected failure modes, and migration needs.
EOF

write_if_missing ".github/CODEOWNERS" <<'EOF'
# Replace with the actual GitHub username or team before relying on code ownership.
# * @YOUR_GITHUB_USERNAME
EOF

write_if_missing ".github/dependabot.yml" <<'EOF'
version: 2
updates:
  - package-ecosystem: github-actions
    directory: "/"
    schedule:
      interval: weekly
EOF

write_if_missing ".github/workflows/ci.yml" <<'EOF'
name: Python CI

on:
  push:
    branches: [main]
  pull_request:
  workflow_dispatch:

permissions:
  contents: read

concurrency:
  group: ci-${{ github.workflow }}-${{ github.ref }}
  cancel-in-progress: true

jobs:
  quality:
    name: Tests and code quality
    runs-on: ubuntu-latest
    steps:
      - name: Check out repository
        uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1

      - name: Install uv and Python
        uses: astral-sh/setup-uv@36300bab3f61b84e19f32b6bd26b7897f3c7e951 # v10.4.2
        with:
          python-version: "3.12"
          enable-cache: true

      - name: Run unit tests
        env:
          PYTHONPATH: src
        run: uv run --with pytest pytest -q

      - name: Run Ruff lint
        run: uv run --with ruff ruff check src tests

      - name: Check Ruff formatting
        run: uv run --with ruff ruff format --check src tests

      - name: Compile Python source
        run: python -m compileall -q src tests
EOF

write_if_missing "docs/README.md" <<'EOF'
# Documentation map

- `PROJECT_CHARTER.md` — purpose, scope, and principles.
- `ROADMAP.md` — staged learning and implementation plan.
- `architecture/` — system boundaries and architectural decisions.
- `research/` — research methods, paper reviews, and experiment records.
- `DATA_MANAGEMENT.md` — data protection, provenance, and storage rules.
- `REPRODUCIBILITY.md` — run manifests and reproducible experiments.
- `REFERENCES.md` — authoritative technical documentation and standards.
- `decisions/` — Architecture Decision Records (ADRs).
EOF

write_if_missing "docs/PROJECT_CHARTER.md" <<'EOF'
# NGSForge project charter

## Mission

Build deep understanding of next-generation sequencing and computational genomics by
learning, implementing, testing, benchmarking, and improving algorithms within a
reproducible research-software platform.

## Learning objectives

- Understand sequencing technologies, molecular biology, read data, and error models.
- Master genomic file formats and standard analysis workflows.
- Understand sequence algorithms, graph algorithms, probability, statistics, and
  optimization.
- Develop rigorous classical ML and deep-learning practice for scientific data.
- Learn vectorization, memory-aware computing, profiling, CPU/GPU execution, and
  distributed systems when workload requirements justify them.
- Build reusable command-line, configuration-driven, and Nextflow-based workflows.
- Reproduce published results and formulate testable research hypotheses.

## Engineering principles

1. Use established formats and mature tools where they provide reliable infrastructure.
2. Implement algorithms independently when the learning or research question requires it.
3. Measure before optimizing; profile before adding distributed infrastructure.
4. Keep scientific logic separate from workflow orchestration and user interfaces.
5. Make every reported result traceable to data, versions, parameters, and code.
6. Prefer small, validated milestones over speculative framework accumulation.

## Out of scope for the initial stage

- Reimplementing mature file-format libraries or workflow engines without a research need.
- Supporting every sequencing technology in the first working pipeline.
- Deploying Spark, Ray, GPUs, cloud, or Kubernetes before there is a measured workload.
- Claiming clinical validity or production readiness without the corresponding validation.

## Definition of done

A milestone is complete when its goal, assumptions, implementation, tests, documentation,
validation evidence, limitations, and next steps are recorded.
EOF

write_if_missing "docs/ROADMAP.md" <<'EOF'
# NGSForge roadmap

This is a learning roadmap, not a fixed delivery promise. Reorder only when a concrete
technical dependency or research question justifies it.

## Stage 0 — Repository and scientific working practices

- [ ] Inspect and understand the existing uv project and `pyproject.toml`.
- [ ] Establish Git, documentation, citation, data, and experiment conventions.
- [ ] Confirm Python package layout and basic CI.

## Stage 1 — Sequencing and file-format foundations

- [ ] Sequencing technologies: Illumina, ONT, PacBio HiFi.
- [ ] FASTA and FASTQ records, Phred scores, read structure, adapters.
- [ ] Implement a streaming FASTQ parser and focused tests.
- [ ] Build a small quality/composition report and compare with FastQC.

## Stage 2 — Sequence processing and statistics

- [ ] Reverse complement, GC content, base counts, read-length distributions.
- [ ] K-mer counting and complexity measures.
- [ ] Error probability, quality calibration, coverage and depth.
- [ ] Synthetic read generation and controlled error injection.

## Stage 3 — Alignment algorithms

- [ ] Exact and approximate string matching.
- [ ] Dynamic programming alignment.
- [ ] K-mer indexing, minimizers, seed-and-extend, chaining.
- [ ] Compare against appropriate tools such as BWA-MEM2 and minimap2.

## Stage 4 — Variant analysis and assembly

- [ ] Read pileups and genotype likelihoods.
- [ ] SNV/indel candidate calling and VCF validation.
- [ ] De Bruijn graphs and assembly concepts.
- [ ] Reproduce a selected method and benchmark on appropriate truth sets.

## Stage 5 — Scientific Python and performance

- [ ] NumPy arrays, broadcasting, vectorization, SciPy.
- [ ] Profiling, memory layout, cache behavior, and algorithmic complexity.
- [ ] Polars, DuckDB, Arrow, and Parquet for analytical workloads.
- [ ] Numba or other acceleration only after profiling.

## Stage 6 — Statistical learning and ML

- [ ] Data splitting, leakage prevention, metrics, calibration, uncertainty.
- [ ] Classical ML with scikit-learn and gradient-boosted trees.
- [ ] PyTorch tensors, autograd, training loops, CNNs, attention, and transformers.
- [ ] MLflow experiment tracking and model/data provenance.

## Stage 7 — Workflow and pipeline engineering

- [ ] Nextflow DSL2 and reusable process/module design.
- [ ] Containers with Docker and Apptainer.
- [ ] Configuration schema, TOML user configuration, generated Nextflow params.
- [ ] Sample-sheet validation, CLI, and eventually Textual TUI.

## Stage 8 — Distributed computing

- [ ] Measure a real parallel workload first.
- [ ] Ray tasks/actors/data/tune for suitable distributed Python workloads.
- [ ] Spark SQL/DataFrames and Glow for cohort-scale genomic analytics.
- [ ] SLURM/HPC resource scheduling and distributed ML only when needed.

## Stage 9 — Research and original methods

- [ ] Select a narrow limitation in an existing method.
- [ ] Review related work and reproduce the strongest relevant baseline.
- [ ] Formalize a testable hypothesis and implement a minimal change.
- [ ] Perform ablations, stress tests, and independent evaluation.
- [ ] Document limitations and prepare a reproducible research report.
EOF

write_if_missing "docs/architecture/OVERVIEW.md" <<'EOF'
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
EOF

write_if_missing "docs/research/CITATION_POLICY.md" <<'EOF'
# Research citation and attribution policy

## What must be cited

Cite the source of biological claims, algorithms, statistical methods, software behavior,
benchmark datasets, reference assemblies, annotations, and externally derived figures.

## Papers

- Prefer the published version of record; include DOI where available.
- Record title, authors, venue, year, DOI/PMID/arXiv identifier, and access date when
  using a changing web resource.
- Cite the original method paper as well as the software release when both matter.
- Store BibTeX entries in `papers/references.bib` and use stable citation keys.

## Software

Record software name, version or commit, source URL, license, and its recommended citation.
Use `CITATION.cff` when the repository provides it. Do not cite only a homepage when a
specific release or methods paper is relevant.

## Datasets and reference resources

Record repository, accession, sample/build, release, retrieval date, checksum, license or
access conditions, and exact genomic regions used. For controlled-access datasets,
record a safe identifier only; never store credentials or restricted metadata in Git.

## Claims and figures

Place citations near the claims they support. Identify adapted/reproduced figures and
respect source licenses and permission requirements. Do not remove attribution from
third-party diagrams or code.

## Reproducibility

Citations do not replace recording exact software versions, parameters, input checksums,
reference builds, random seeds, and evaluation splits.
EOF

write_if_missing "docs/research/EXPERIMENT_LIFECYCLE.md" <<'EOF'
# Experiment lifecycle

1. State the scientific or engineering question.
2. Review prior work and record references.
3. Define the hypothesis, assumptions, and expected failure modes.
4. Select datasets, truth sets, reference versions, and exclusion rules.
5. Define baselines, metrics, and train/validation/test boundaries before running.
6. Freeze the configuration and record code/data versions and random seeds.
7. Run the experiment and preserve logs and machine-readable results.
8. Perform ablations, sensitivity tests, and error analysis.
9. Report uncertainty, limitations, and negative results.
10. Archive the experiment record and decide whether code belongs in the stable package.
EOF

write_if_missing "docs/research/PAPER_READING_TEMPLATE.md" <<'EOF'
# Paper review: [TITLE]

- Authors:
- Year / venue:
- DOI / PMID / arXiv:
- Software and release:
- Date read:

## 1. Biological motivation

## 2. Computational problem and formal objective

## 3. Prior work and gap claimed by the authors

## 4. Method overview

## 5. Mathematical formulation and assumptions

## 6. Data structures and algorithmic complexity

## 7. Datasets, baselines, and evaluation design

## 8. Main results

## 9. Ablations and error analysis

## 10. Limitations and possible confounders

## 11. Reproduction plan and implementation notes

## 12. Potential research questions

## References
EOF

write_if_missing "docs/research/EXPERIMENT_TEMPLATE.md" <<'EOF'
# Experiment [ID]: [TITLE]

- Status: planned / running / completed / failed / abandoned
- Owner:
- Date:
- Code commit:
- Environment / container:

## Question

## Hypothesis

## Biological and computational background

## Dataset and provenance

- Source / accession:
- Reference build and release:
- Checksums:
- Permissions / licence:
- Inclusion and exclusion rules:

## Methods

- Proposed method:
- Baselines:
- Parameters:
- Random seeds:
- Train/validation/test split and leakage controls:

## Metrics

## Results

## Error analysis and ablations

## Limitations and failure modes

## Reproduction instructions

## Conclusion and next experiment
EOF

write_if_missing "docs/research/ALGORITHM_PROPOSAL_TEMPLATE.md" <<'EOF'
# Algorithm proposal: [NAME]

## Problem statement

Define the input, output, objective, constraints, and the cases the method is intended to solve.

## Motivation and related work

Cite the strongest relevant methods and explain the precise limitation being addressed.

## Formal model

State variables, assumptions, objective function, and probabilistic or mathematical formulation.

## Proposed method

Describe the algorithm step by step and provide pseudocode.

## Complexity analysis

Estimate time and space complexity; identify data movement and parallelization constraints.

## Correctness and validation

Define invariants, edge cases, test oracles, and synthetic examples.

## Evaluation plan

Datasets, baselines, truth sets, metrics, ablations, robustness tests, and leakage controls.

## Risks and limitations

## Novelty assessment

Record literature search terms, search date, adjacent methods, and why the contribution may be distinct.
EOF

write_if_missing "docs/REPRODUCIBILITY.md" <<'EOF'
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
EOF

write_if_missing "docs/DATA_MANAGEMENT.md" <<'EOF'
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
EOF

write_if_missing "docs/REFERENCES.md" <<'EOF'
# Technical references and standards

These links are starting points. For research claims, cite the exact paper, release,
standard, or data record used—not merely this index. Verify versions when adopting a
specific feature.

## Python packaging and project management

- uv project guide: https://docs.astral.sh/uv/guides/projects/
- uv project creation: https://docs.astral.sh/uv/concepts/projects/init/
- Python Packaging User Guide — `pyproject.toml`: https://packaging.python.org/en/latest/guides/writing-pyproject-toml/
- Python Packaging User Guide — src vs flat layout: https://packaging.python.org/en/latest/discussions/src-layout-vs-flat-layout/

## Genomic formats and data

- GA4GH HTS specifications: https://samtools.github.io/hts-specs/
- NCBI Sequence Read Archive: https://www.ncbi.nlm.nih.gov/sra
- NCBI SRA documentation: https://www.ncbi.nlm.nih.gov/sra/docs/
- Biopython documentation: https://biopython.org/docs/latest/
- HTSlib documentation: https://www.htslib.org/doc/

## Workflow engineering

- Nextflow documentation: https://www.nextflow.io/docs/latest/
- nf-core documentation: https://nf-co.re/docs
- nf-core component specifications: https://nf-co.re/docs/specifications/components/overview
- nf-core pipeline linting: https://nf-co.re/docs/specifications/pipelines/requirements/linting

## Machine learning and computation

- NumPy documentation: https://numpy.org/doc/stable/
- SciPy documentation: https://docs.scipy.org/doc/scipy/
- PyTorch documentation: https://pytorch.org/docs/stable/
- Ray documentation: https://docs.ray.io/
- Apache Spark documentation: https://spark.apache.org/docs/latest/
- Apache Arrow documentation: https://arrow.apache.org/docs/
- MLflow documentation: https://mlflow.org/docs/latest/

## Research software and GitHub

- Citation File Format: https://citation-file-format.github.io/
- GitHub repository community profile: https://docs.github.com/en/communities/setting-up-your-project-for-healthy-contributions
- GitHub Actions documentation: https://docs.github.com/en/actions
- Keep a Changelog: https://keepachangelog.com/en/1.1.0/
- Semantic Versioning: https://semver.org/spec/v2.0.0.html

## Citation practice

When a feature is actually used, record the exact documentation page or specification
version and access date in the relevant research or architecture note.
EOF

write_if_missing "docs/decisions/ADR_TEMPLATE.md" <<'EOF'
# ADR-[NNN]: [Short title]

- Status: proposed / accepted / superseded / deprecated
- Date:
- Decision owners:

## Context

What problem or constraint requires a decision?

## Decision drivers

## Considered options

## Decision

## Consequences

### Positive

### Negative / trade-offs

### Follow-up work

## References
EOF

write_if_missing "docs/templates/README.md" <<'EOF'
# Documentation templates

- Research paper review: `docs/research/PAPER_READING_TEMPLATE.md`
- Experiment record: `docs/research/EXPERIMENT_TEMPLATE.md`
- Algorithm proposal: `docs/research/ALGORITHM_PROPOSAL_TEMPLATE.md`
- Architecture decision: `docs/decisions/ADR_TEMPLATE.md`
EOF

write_if_missing "data/README.md" <<'EOF'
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
EOF

write_if_missing "data/test/README.md" <<'EOF'
# Test data

Only small synthetic fixtures or public test assets whose terms permit redistribution
should be stored here. Never use real personal or controlled-access genomic data in tests.

Each fixture should have a provenance note and an expected result where practical.
EOF

write_if_missing "config/README.md" <<'EOF'
# Configuration

The intended user-facing configuration is TOML. A future configuration engine will
parse TOML into validated typed models, resolve defaults, verify input paths and sample
sheets, then generate Nextflow-compatible JSON parameters and execution settings.

Do not treat this directory as implemented configuration support yet. Add settings only
when their meaning, defaults, allowed values, compatibility, and validation rules are
specified. Keep sample-level metadata in a separate sample sheet.
EOF

write_if_missing "config/examples/illumina_wgs.example.toml" <<'EOF'
# Illustrative configuration only; fields are not yet wired to an executable workflow.
schema_version = 1

[project]
name = "example-illumina-wgs"
analysis = "whole_genome_sequencing"

[input]
samplesheet = "examples/samplesheets/illumina_paired_end.example.csv"
sequencing_platform = "illumina"
read_layout = "paired_end"

[reference]
name = "GRCh38"
fasta = "/path/to/reference.fa"

[modules]
quality_control = true
preprocessing = true
alignment = true
variant_calling = true
assembly = false
reporting = true

[execution]
profile = "local"
max_cpus = 8
max_memory = "16.GB"
resume = true

[output]
directory = "results/example-illumina-wgs"
EOF

write_if_missing "examples/samplesheets/illumina_paired_end.example.csv" <<'EOF'
sample,fastq_1,fastq_2
sample_001,data/raw/sample_001_R1.fastq.gz,data/raw/sample_001_R2.fastq.gz
EOF

write_if_missing "schemas/README.md" <<'EOF'
# Schemas

This directory will contain versioned JSON Schemas for the NGSForge TOML configuration
(after TOML parsing), sample sheets, and run manifests. Schema changes must be reviewed
for backwards compatibility and documented with migration notes.
EOF

write_if_missing "workflows/README.md" <<'EOF'
# Workflows

Nextflow DSL2 is the intended workflow orchestrator. Keep workflow orchestration separate
from reusable Python algorithms. Use modular processes, explicit inputs/outputs, pinned
tool/container versions, and test profiles. Follow relevant nf-core component conventions
where they improve interoperability.

No production pipeline is scaffolded yet; define one narrow, testable workflow before
adding additional pipeline families.
EOF

write_if_missing "workflows/nextflow/README.md" <<'EOF'
# Nextflow workflow area

Planned contents: a DSL2 entry workflow, profiles, reusable modules, subworkflows, and
small workflow tests. Do not add placeholder processes that look operational but do not
perform validated work.
EOF

write_if_missing "experiments/README.md" <<'EOF'
# Experiments

Each experiment should have a unique ID, a question, a hypothesis, a frozen configuration,
data provenance, baselines, metrics, results, and limitations. Use the experiment template
in `docs/research/EXPERIMENT_TEMPLATE.md`.

Exploratory notebooks belong in `notebooks/`; reusable implementations belong in
`src/ngsforge/` only after they have tests and a defined interface.
EOF

write_if_missing "notebooks/README.md" <<'EOF'
# Notebooks

Notebooks are for exploration, derivations, visualization, and learning notes. Keep
reusable functions in `src/ngsforge/`. Restart and run notebooks from a clean environment
before relying on their results. Record dataset provenance and avoid embedding private data.
EOF

write_if_missing "papers/README.md" <<'EOF'
# Papers and literature

- `reading_lists/`: prioritized reading queues.
- `reviews/`: structured paper analyses.
- `reproductions/`: implementation and reproduction records.
- `notes/`: concept notes linked to citations.
- `references.bib`: BibTeX database.

Use stable citation keys and follow `docs/research/CITATION_POLICY.md`.
EOF

write_if_missing "papers/references.bib" <<'EOF'
% Add verified BibTeX entries here.
% Prefer DOI, PMID, arXiv, publisher, or official software citation metadata.
% Never fabricate bibliographic fields. See docs/research/CITATION_POLICY.md.
EOF

write_if_missing "benchmarks/README.md" <<'EOF'
# Benchmarks

A benchmark definition must state the task, dataset, truth set, reference build, evaluated
regions, baseline versions, parameters, metrics, hardware, and execution environment.

Separate accuracy benchmarks from performance benchmarks. Report precision/recall and
relevant task-specific metrics; for systems work, report runtime, memory, throughput, and
scaling. Do not compare tools on mismatched inputs or inconsistent evaluation regions.
EOF

write_if_missing "results/README.md" <<'EOF'
# Results

Generated results are excluded from Git by default. Keep reproducible scripts, configurations,
metadata, and small figures under version control only when appropriate. Store large outputs
in an approved external artifact store and record their identifiers/checksums.
EOF

write_if_missing "artifacts/README.md" <<'EOF'
# Artifacts

Large model checkpoints, embeddings, and generated artifacts are excluded from Git by default.
Record model architecture, training data provenance, software versions, configuration,
random seeds, checksums, and evaluation results. Never publish models trained on restricted
data without checking the applicable terms and disclosure risk.
EOF

write_if_missing "containers/README.md" <<'EOF'
# Containers

Use pinned container images for reproducible workflow execution. Record image tags and
prefer immutable digests for published runs. Docker is useful for local development;
Apptainer is often suitable for shared HPC environments. Do not bake credentials or
restricted datasets into images.
EOF

write_if_missing "deploy/README.md" <<'EOF'
# Deployment profiles

Deployment examples should document scheduler, executor, CPU/memory/time limits, storage,
container runtime, data locality assumptions, and security boundaries. Start with local
execution; add SLURM or cloud profiles only after a workflow has been validated locally.
EOF

write_if_missing "examples/README.md" <<'EOF'
# Examples

Examples should be small, safe, synthetic or explicitly redistributable, and runnable from
a clean environment. Mark unimplemented configuration examples as illustrative.
EOF

write_if_missing "scripts/README.md" <<'EOF'
# Scripts

Place repository maintenance and reproducible helper scripts here. Prefer tested Python
modules for reusable functionality; keep shell scripts short, documented, and safe by default.
EOF

write_if_missing "src/ngsforge/README.md" <<'EOF'
# Python package

This package will contain reusable NGSForge interfaces and implementations. Keep experimental
prototypes in `experiments/` until they have clear contracts, tests, documentation, and a
reason to become part of the stable package.
EOF

write_if_missing "docs/PROJECT_STATUS.md" <<'EOF'
# Project status

**Current stage:** repository bootstrap and foundational learning.

No NGS analysis pipeline, custom algorithm suite, ML model, distributed execution layer,
configuration engine, or TUI should be considered implemented merely because its directory
exists. Update this document as verified capabilities are added.
EOF

append_gitignore_block

# Add a .gitkeep only to empty directories beneath the newly established repository tree.
# Existing files are never removed or modified by this operation.
find \
  "$ROOT/src/ngsforge" "$ROOT/config" "$ROOT/schemas" "$ROOT/workflows" \
  "$ROOT/data" "$ROOT/notebooks" "$ROOT/experiments" "$ROOT/papers" \
  "$ROOT/benchmarks" "$ROOT/tests" "$ROOT/scripts" "$ROOT/docs" \
  "$ROOT/templates" "$ROOT/examples" "$ROOT/containers" "$ROOT/deploy" \
  "$ROOT/results" "$ROOT/artifacts" \
  -type d -empty -exec sh -c 'touch "$1/.gitkeep"' _ {} \;

printf '\nScaffold complete.\n'
printf 'Files created: %s\n' "$CREATED_FILES"
printf 'Files preserved/skipped: %s\n' "$SKIPPED_FILES"
printf '\nExisting files preserved: pyproject.toml, README.md, main.py, uv.lock, and any other pre-existing files.\n'
printf '\nNext commands (run from the project root):\n'
printf '  tree -a -L 4\n'
printf '  uv run --with pytest pytest -q\n'
printf '  uv run --with ruff ruff check src tests\n'
printf '\nReview README.template.md and merge it into README.md when ready.\n'
printf 'Complete the author placeholders in CITATION.cff and choose a license before public release.\n\n'
