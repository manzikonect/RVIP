# Migrations

The initial Prisma migration should be generated from `prisma/schema.prisma` once dependencies are installed:

```bash
pnpm --filter @rvip/database prisma migrate dev --name initial_foundation
```

After that migration is created and applied in a shared environment, do not edit it. Add follow-up migrations for every schema change.
