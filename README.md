# Rwanda Valuation Intelligence Platform (RVIP)

RVIP is a planned national valuation workflow and property-intelligence platform for Rwanda. It will coordinate valuation requests, consent, professional assignments, property intelligence retrieval, inspections, report review, authorised report access and professional oversight.

## Problem

Valuation work depends on fragmented request channels, inconsistent property evidence, manual institutional checks and limited provenance. RVIP will provide a controlled digital workflow without replacing official land systems, IRPV authority, bank lending decisions or professional valuation judgement.

## Portals

- Citizen Portal
- Bank Portal
- Valuer Portal
- Government and IRPV Portal
- Restricted internal Platform Administration

## Approved Stack

TypeScript, pnpm monorepo, Next.js App Router, Cloudflare Workers, Hono, PostgreSQL, PostGIS, Prisma ORM, Cloudflare Hyperdrive, Cloudflare R2, Zod and OpenAPI. Cloudflare D1 is not the primary database.

## Repository Structure

```text
packages/database/        PostgreSQL, Prisma, PostGIS SQL and seed data
apps/                     Future Next.js and Cloudflare Worker apps
*.md                      Authoritative project documentation
docker-compose.yml        Local PostGIS development service
```

## Local Development

Prerequisites: Node.js 22+, pnpm 9+, Docker Desktop with Compose.

```bash
pnpm install
copy .env.example .env
docker compose up -d postgres
pnpm --filter @rvip/database prisma validate
pnpm --filter @rvip/database prisma format
pnpm --filter @rvip/database prisma generate
pnpm --filter @rvip/database seed
```

Project commands:

```bash
pnpm lint
pnpm typecheck
pnpm test
pnpm build
```

## Documentation Index

- [Project Blueprint](PROJECT_BLUEPRINT.md)
- [Database Architecture](DATABASE_ARCHITECTURE.md)
- [Database Schema](DATABASE_SCHEMA.md)
- [Role Permission Matrix](ROLE_PERMISSION_MATRIX.md)
- [Portal Requirements](PORTAL_REQUIREMENTS.md)
- [User Workflows](USER_WORKFLOWS.md)
- [API Contracts](API_CONTRACTS.md)
- [Security and Privacy](SECURITY_AND_PRIVACY.md)
- [Data Provenance](DATA_PROVENANCE.md)
- [Integration Architecture](INTEGRATION_ARCHITECTURE.md)
- [Development Work Split](DEVELOPMENT_WORK_SPLIT.md)
- [Implementation Roadmap](IMPLEMENTATION_ROADMAP.md)
- [Decisions Pending](DECISIONS_PENDING.md)
- [Phase 1 Acceptance Criteria](PHASE_1_ACCEPTANCE_CRITERIA.md)

## Current Phase

Phase 0 foundation: schema, documentation, permissions, API contracts and team ownership. Full portal implementation is intentionally deferred.

## Known Limitations

Institutional agreements, official UPI rules, consent wording, production hosting, live LAIS access, digital signatures, payments and data-retention periods are pending decisions.
