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
