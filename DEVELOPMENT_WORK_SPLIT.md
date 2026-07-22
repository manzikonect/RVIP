# Development Work Split

## Developer 1: Foundation, Authentication and Public Platform

Owns monorepo foundation, authentication, sessions, password reset, email verification, organisation memberships, invitations, roles, permissions, route protection, shared layouts, shared navigation, shared UI, public pages, public valuer verification, public report verification, profile and security settings, platform-admin foundation, audit middleware and notification foundation.

Required utilities:

```text
getCurrentSession()
requireAuthenticatedUser()
requireOrganisation()
requirePermission()
recordAuditEvent()
```

## Developer 2: Citizen and Bank Portals

Owns citizen profile, dashboard, property authority claims, valuation requests, request documents, consent, bank selection, loan reference, tracking, citizen report access, clarifications, complaints, bank dashboard, branches, bank users, bank valuation requests, report review, acceptance and revaluation requests.

Developer 2 owns the request business workflow, not professional valuation calculations.

## Developer 3: Valuer, IRPV and Government

Owns valuer profile, professional verification, firm affiliation, assignment inbox, assignment response, conflict declarations, UPI resolution, property intelligence, source connectors, observations, conflicts, GIS, maps, inspections, comparables, valuation case workspace, draft report workflow, review, IRPV registry, quality assurance and mock government connectors.

## Shared Rules

- Database changes require team review.
- API contracts must be agreed before portal implementation.
- Developers must not duplicate shared authentication or permission logic.
- Shared components belong in shared packages.
- Feature branches must remain small and reviewable.
- Applied migrations must not be edited.
- Pull requests must include tests and documentation updates.
- Ownership does not remove peer review.

## CODEOWNERS Recommendation

```text
/packages/database/ @developer-1 @developer-3
/apps/*/auth/ @developer-1
/apps/*/citizen/ @developer-2
/apps/*/bank/ @developer-2
/apps/*/valuer/ @developer-3
/apps/*/government/ @developer-3
/API_CONTRACTS.md @developer-1 @developer-2 @developer-3
```
