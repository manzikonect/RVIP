# Integration Architecture

## Approach

Phase 1 uses mock connectors first: LAIS Mock, Planning Mock, Roads Mock and Environment Mock. Live integrations require institutional approval, endpoint specifications, data-sharing agreements, security review and production secret management.

## Connector Records

`integration_partners`, `integrations`, `integration_endpoints`, `integration_permissions`, `integration_credentials_metadata`, `synchronisation_jobs`, `synchronisation_events`, `source_dataset_versions` and `integration_incidents` describe connector capability and run history.

## LAIS Boundary

RVIP validates and retrieves property intelligence from authorised sources but does not replace LAIS. Ownership, land rights, title status and parcel-boundary changes remain in authorised government land systems.

## Secrets

Normal database records store secret references only. Runtime secrets belong in the approved Cloudflare or provider secret store.
