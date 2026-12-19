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
