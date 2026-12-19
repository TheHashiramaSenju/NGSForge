# Configuration

The intended user-facing configuration is TOML. A future configuration engine will
parse TOML into validated typed models, resolve defaults, verify input paths and sample
sheets, then generate Nextflow-compatible JSON parameters and execution settings.

Do not treat this directory as implemented configuration support yet. Add settings only
when their meaning, defaults, allowed values, compatibility, and validation rules are
specified. Keep sample-level metadata in a separate sample sheet.
