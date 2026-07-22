# Database Architecture

## Principles

- PostgreSQL is the system of record; PostGIS provides spatial capability.
- Core business facts are relational, not buried in JSON.
- UUID primary keys, UTC timestamps, explicit constraints and indexes are required.
- Sensitive tokens are stored as hashes.
- Audit events are append-only from the application perspective.
- Organisation scoping is required for institutional records.
- Signed and issued reports are immutable; changes create versions or amendments.

## Prisma and SQL Boundary

Prisma owns supported relational tables in `packages/database/prisma/schema.prisma`. Versioned SQL under `packages/database/sql` owns PostGIS columns, GIST indexes, advanced constraints and future RLS policies.

## PostGIS Strategy

Default SRID is EPSG:4326 for parcel, boundary, road, POI, inspection and comparable location interoperability. Distance queries should cast point data to `geography`; area calculations that need precision must use an approved projected CRS before production.

Spatial operations planned:

- Point-in-polygon: property centroid within administrative or planning boundary.
- Intersection: parcel with flood, environment and zoning layers.
- Nearby search: comparable properties and POIs near a parcel centroid.
- Distance: road access and comparable proximity.

## Tenancy

Citizens normally act individually. Institutional data is scoped by `organisation_id` or explicit access-grant tables. Users may belong to multiple organisations only when `organisation_memberships.allow_multi_org` and policy allow it.

## Migrations

Once a migration has been applied to a shared environment, it must not be edited. Create a new migration for changes.
