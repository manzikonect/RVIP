# API Contracts

All JSON responses use:

```json
{ "data": {}, "meta": { "requestId": "uuid" } }
```

Errors use:

```json
{ "error": { "code": "VALIDATION_ERROR", "message": "A safe user-facing message", "details": [] }, "meta": { "requestId": "uuid" } }
```

List endpoints use `page`, `pageSize` and return pagination metadata. Mutating endpoints require `Idempotency-Key` unless explicitly marked otherwise. Every authorised mutation creates an `audit_events` record.

| Group | Method | Path | Permission | Body/params | Response | Scope and audit |
|---|---|---|---|---|---|---|
| Authentication | POST | `/auth/register` | Public | email, password, category | user, verification required | Audit `auth.register` |
| Authentication | POST | `/auth/login` | Public | email, password | session | Audit/login attempt |
| Authentication | POST | `/auth/logout` | Authenticated | session id | revoked | Audit `auth.logout` |
| Authentication | POST | `/auth/password-reset` | Public | email | accepted | Token hash only |
| Public verification | GET | `/public/valuers/{registrationRef}` | Public | path | public valuer status | Public-safe fields |
| Public verification | GET | `/public/reports/{token}` | Public | path | verification result | No sensitive report content |
| Citizens | GET | `/citizen/profile` | `citizen.profile.manage` | none | profile | Own user only |
| Citizens | PATCH | `/citizen/profile` | `citizen.profile.manage` | profile patch | profile | Audit `citizen.profile.update` |
| Banks | GET | `/banks/me/requests` | `bank.request.view` | filters | requests | Organisation scoped |
| Banks | POST | `/banks/me/requests` | `bank.request.create` | customer, property, loan refs | request | Audit `bank.request.create` |
| Banks | POST | `/banks/me/reports/{reportId}/accept` | `bank.report.accept` | acceptance notes | acceptance | Organisation scoped |
| Valuers | GET | `/valuers/me/assignments` | `valuer.assignment.view` | filters | assignments | Firm/user scoped |
| Valuers | POST | `/assignments/{id}/accept` | `valuer.assignment.accept` | conflict declaration | assignment | Audit and status history |
| Valuers | POST | `/assignments/{id}/decline` | `valuer.assignment.decline` | reason | assignment | Audit |
| Government/IRPV | POST | `/irpv/valuers/{id}/verify` | `irpv.valuer.verify` | decision, evidence | verification | IRPV scoped |
| Government/IRPV | POST | `/irpv/firms/{id}/verify` | `irpv.firm.verify` | decision, evidence | verification | IRPV scoped |
| Government/IRPV | GET | `/government/datasets` | `government.dataset.view` | filters | datasets | Provider scoped |
| Properties | GET | `/properties/{id}` | `property.view_authorised` | path | property profile | Consent/grant scoped |
| UPI resolution | POST | `/upi/resolve` | `property.resolve` | scheme, value, requestId | property, observations | Uses mock connectors in Phase 1 |
| Valuation requests | POST | `/valuation-requests` | `valuation_request.create` | purpose, property, parties | request | Own or org scoped |
| Valuation requests | POST | `/valuation-requests/{id}/submit` | `valuation_request.submit` | none | request | Controlled transition |
| Valuation requests | GET | `/valuation-requests/{id}` | `valuation_request.track` | path | request details | Party/grant scoped |
| Assignments | POST | `/valuation-requests/{id}/assignments` | `valuation_request.assign` | valuer/firm | assignment | Bank/platform policy |
| Consent | POST | `/consents` | `consent.create` | recipient, purpose, scopes | consent | Giver scoped |
| Consent | POST | `/consents/{id}/revoke` | `consent.revoke` | reason | consent | Keeps history |
| Inspections | POST | `/inspections` | `valuer.inspection.create` | request, appointment | inspection | Assigned case only |
| Inspections | POST | `/inspections/{id}/submit` | `valuer.inspection.submit` | checklist, locations | inspection | Captured/uploaded timestamps |
| Valuation cases | PATCH | `/valuation-cases/{id}` | `valuer.calculation.manage` | methods, inputs | case | Assigned valuer only |
| Reports | POST | `/reports` | `valuer.report.create` | caseId, sections | draft report | Assigned case only |
| Reports | POST | `/reports/{id}/submit` | `valuer.report.submit` | versionId | report | Immutable version |
| Reports | POST | `/reports/{id}/sign` | `valuer.report.sign` | signature ref | signed report | No raw private key |
| Clarifications | POST | `/clarifications` | `bank.report.review` | question | clarification | Case participants |
| Complaints | POST | `/complaints` | Authenticated | summary, subject | complaint | Complainant scoped |
| Documents | POST | `/documents/upload-sessions` | `document.upload` | metadata | upload session | Private R2 key only |
| Documents | GET | `/documents/{id}` | `document.view_authorised` | path | metadata/download grant | Access event |
| Notifications | GET | `/notifications` | Authenticated | filters | notifications | Recipient scoped |
| Audit | GET | `/audit/organisation` | `audit.view_organisation` | filters | events | Organisation scoped |
| Administration | POST | `/admin/organisations/{id}/approve` | `platform.organisation.manage` | decision | organisation | Platform audit |

Common error codes: `VALIDATION_ERROR`, `AUTHENTICATION_REQUIRED`, `PERMISSION_DENIED`, `NOT_FOUND`, `CONFLICT`, `INVALID_STATUS_TRANSITION`, `CONSENT_REQUIRED`, `IDEMPOTENCY_CONFLICT`, `RATE_LIMITED`, `INTERNAL_ERROR`.
