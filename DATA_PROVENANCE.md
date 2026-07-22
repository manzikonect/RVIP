# Data Provenance

Property intelligence is recorded as immutable observations. A new source value creates a new `property_observations` row and never silently overwrites previous evidence.

Each observation records property, field path, typed value, unit, source, source record reference, effective date, observed date, retrieved date, confidence score, verification status, classification, raw payload hash, connector run and creation timestamp.

Conflicts are represented by `data_conflicts`, `conflict_observations` and `conflict_resolutions`. Resolutions preserve the conflicting observations and record who resolved the issue, why and which source was preferred.

UPI resolution is configurable through `property_identifiers` with scheme, raw value and normalized value. RVIP must not hard-code a permanent UPI format until official rules are approved.
