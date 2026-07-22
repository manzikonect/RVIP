# RVIP Database Package

This package owns the RVIP relational schema, seed data and versioned SQL needed for PostgreSQL and PostGIS.

## Scope

- Prisma models cover application-owned relational data.
- SQL files under `sql/postgis` add spatial columns, PostGIS extensions and GIST indexes.
- SQL files under `sql/constraints`, `sql/indexes` and `sql/policies` document database-level rules that Prisma does not express fully.
- Files in R2 are represented only as private storage metadata and object keys.

## Local Commands

```bash
pnpm install
pnpm --filter @rvip/database prisma validate
pnpm --filter @rvip/database prisma format
pnpm --filter @rvip/database prisma generate
pnpm --filter @rvip/database seed
```

Start PostGIS with:

```bash
docker compose up -d postgres
```

## PostGIS Strategy

RVIP stores authoritative geometry in EPSG:4326 by default for interoperability with LAIS and public GIS sources. Distance-sensitive queries should cast to `geography` or use approved projected CRS choices documented in `DATABASE_ARCHITECTURE.md`.

Prisma does not own the geometry column definitions. Apply `sql/postgis/002_spatial_structures.sql` after the Prisma migration creates the base tables.
