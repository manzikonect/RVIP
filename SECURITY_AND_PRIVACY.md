# Security and Privacy

## Security Model

Access uses authenticated sessions, organisation membership, role assignment and database-managed permissions. Route handlers must call shared guards such as `requireAuthenticatedUser()`, `requireOrganisation()` and `requirePermission()`.

## Sensitive Data

- Passwords are never stored directly.
- Password reset, email verification and report verification tokens are stored as hashes.
- Integration secrets are stored only as secret references.
- Restricted documents are stored privately in Cloudflare R2; PostgreSQL stores metadata and object keys only.
- Audit records must not include passwords, raw tokens, raw secrets or unnecessary personal data.

## Privacy

Data access must be purpose-limited and consent-aware. Consent revocation stops future access but does not erase historical evidence that consent existed. Citizen data is visible only to authorised parties in a specific request, active grant or legally approved oversight process.

## Administration Limits

Platform administrators may support accounts, configure permissions and monitor integrations. They must not modify professional valuation conclusions or official government land records.
