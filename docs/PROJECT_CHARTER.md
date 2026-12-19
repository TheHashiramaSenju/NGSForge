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
