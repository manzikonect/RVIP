# Database Schema

The physical schema is defined in [schema.prisma](packages/database/prisma/schema.prisma) and companion SQL under `packages/database/sql`. Diagrams below are bounded-context ER views, not exhaustive column listings.

## System-Level ERD

```mermaid
erDiagram
  USERS ||--o{ ORGANISATION_MEMBERSHIPS : has
  ORGANISATIONS ||--o{ ORGANISATION_MEMBERSHIPS : contains
  ORGANISATION_MEMBERSHIPS ||--o{ MEMBERSHIP_ROLES : grants
  ROLES ||--o{ ROLE_PERMISSIONS : includes
  PERMISSIONS ||--o{ ROLE_PERMISSIONS : defines
  PROPERTIES ||--o{ VALUATION_REQUESTS : requested_for
  VALUATION_REQUESTS ||--o{ CONSENTS : requires
  VALUATION_REQUESTS ||--o{ REQUEST_ASSIGNMENTS : assigns
  VALUATION_REQUESTS ||--o{ INSPECTIONS : inspected_by
  VALUATION_REQUESTS ||--|| VALUATION_CASES : becomes
  VALUATION_CASES ||--o{ REPORTS : produces
  DOCUMENTS ||--o{ DOCUMENT_LINKS : attaches
  AUDIT_EVENTS }o--|| USERS : actor
```

## Identity and Access

```mermaid
erDiagram
  USERS ||--|| USER_CREDENTIALS : owns
  USERS ||--o{ USER_SESSIONS : opens
  USERS ||--o{ PASSWORD_RESET_TOKENS : requests
  USERS ||--o{ EMAIL_VERIFICATION_TOKENS : verifies
  USERS ||--o{ USER_SECURITY_EVENTS : records
  USERS ||--o{ LOGIN_ATTEMPTS : attempts
  USERS ||--o{ ORGANISATION_MEMBERSHIPS : joins
  ORGANISATION_MEMBERSHIPS ||--o{ MEMBERSHIP_ROLES : has
  ROLES ||--o{ MEMBERSHIP_ROLES : assigned
  ROLES ||--o{ ROLE_PERMISSIONS : grants
  PERMISSIONS ||--o{ ROLE_PERMISSIONS : granted
```

Purpose: authentication, session revocation, token hashing and database-managed authorisation. Security scope: user and organisation. Retention: sessions and tokens expire; security events are retained for audit policy.

## Organisations and Profiles

```mermaid
erDiagram
  ORGANISATIONS ||--o{ ORGANISATION_BRANCHES : has
  ORGANISATIONS ||--o{ ORGANISATION_INVITATIONS : sends
  USERS ||--|| CITIZEN_PROFILES : has
  USERS ||--|| BANK_USER_PROFILES : has
  USERS ||--|| VALUER_PROFILES : has
  USERS ||--|| GOVERNMENT_USER_PROFILES : has
  USERS ||--|| PLATFORM_ADMIN_PROFILES : has
  ORGANISATIONS ||--|| BANK_INSTITUTIONS : represents
  ORGANISATIONS ||--|| VALUATION_FIRMS : represents
  ORGANISATIONS ||--|| GOVERNMENT_INSTITUTIONS : represents
```

Purpose: keep category-specific fields out of `users`. Unique constraints: organisation type/name, profile user id, branch name within organisation. Classification: profile and institution data is confidential/internal.

## Property Intelligence

```mermaid
erDiagram
  PROPERTIES ||--o{ PROPERTY_IDENTIFIERS : has
  PROPERTIES ||--o{ PARCEL_GEOMETRIES : has
  PROPERTIES ||--o{ PROPERTY_ADDRESSES : has
  PROPERTIES ||--o{ PROPERTY_OBSERVATIONS : observed
  DATA_SOURCES ||--o{ SOURCE_CONNECTORS : provides
  SOURCE_CONNECTORS ||--o{ CONNECTOR_RUNS : executes
  CONNECTOR_RUNS ||--o{ CONNECTOR_RUN_ITEMS : includes
  CONNECTOR_RUNS ||--o{ PROPERTY_OBSERVATIONS : creates
  PROPERTY_OBSERVATIONS ||--o{ OBSERVATION_EVIDENCE : supports
  DATA_CONFLICTS ||--o{ CONFLICT_OBSERVATIONS : groups
  DATA_CONFLICTS ||--o{ CONFLICT_RESOLUTIONS : resolved_by
```

Purpose: UPI resolution, source evidence, immutable observations and conflict handling. Unique constraints: identifier scheme/value, source name, connector name per source. Classification: public to restricted by observation.

## GIS

```mermaid
erDiagram
  PARCEL_GEOMETRIES }o--|| PROPERTIES : locates
  ADMINISTRATIVE_AREAS ||--o{ PROPERTY_ADDRESSES : contextualises
  PLANNING_ZONES ||--o{ PROPERTIES : intersects
  ROAD_SEGMENTS ||--o{ PROPERTIES : nearby
  ENVIRONMENTAL_LAYERS ||--o{ PROPERTIES : intersects
  FLOOD_RISK_LAYERS ||--o{ PROPERTIES : intersects
  POINTS_OF_INTEREST ||--o{ PROPERTIES : nearby
```

Geometry columns are added by SQL. GIST indexes support intersections, point-in-polygon and nearby searches. EPSG:4326 is default; projected calculations remain a pending production decision.

## Valuation Requests and Consent

```mermaid
erDiagram
  VALUATION_PURPOSES ||--o{ VALUATION_REQUESTS : classifies
  VALUATION_REQUESTS ||--o{ VALUATION_REQUEST_PARTIES : includes
  VALUATION_REQUESTS ||--o{ VALUATION_REQUEST_STATUS_HISTORY : tracks
  VALUATION_REQUESTS ||--o{ REQUEST_PROPERTY_LINKS : links
  VALUATION_REQUESTS ||--o{ REQUEST_BANK_LINKS : links
  VALUATION_REQUESTS ||--o{ REQUEST_ASSIGNMENTS : assigns
  REQUEST_ASSIGNMENTS ||--o{ ASSIGNMENT_RESPONSES : receives
  REQUEST_ASSIGNMENTS ||--o{ CONFLICT_OF_INTEREST_DECLARATIONS : requires
  VALUATION_REQUESTS ||--o{ CONSENTS : authorises
  CONSENTS ||--o{ CONSENT_PARTIES : names
  CONSENTS ||--o{ CONSENT_SCOPES : scopes
  CONSENTS ||--o{ CONSENT_EVENTS : records
```

Purpose: controlled lifecycle and legal authority. Security scope: creator, parties, consent recipients and assigned organisations. Retention: revocation preserves historical consent evidence.

## Inspections

```mermaid
erDiagram
  INSPECTIONS ||--o{ INSPECTION_ASSIGNMENTS : has
  INSPECTIONS ||--o{ INSPECTION_APPOINTMENTS : schedules
  INSPECTIONS ||--o{ INSPECTION_RESPONSES : records
  INSPECTIONS ||--o{ INSPECTION_OBSERVATIONS : records
  INSPECTIONS ||--o{ INSPECTION_LOCATIONS : captures
  INSPECTIONS ||--o{ INSPECTION_PHOTOS : includes
  INSPECTIONS ||--o{ INSPECTION_DOCUMENTS : includes
  INSPECTIONS ||--o{ INSPECTION_STATUS_HISTORY : tracks
```

Purpose: inspection evidence with separate capture and upload timestamps for later offline sync. Classification: confidential case evidence.

## Valuation Analysis

```mermaid
erDiagram
  VALUATION_CASES ||--o{ CASE_VALUATION_METHODS : uses
  VALUATION_METHODS ||--o{ CASE_VALUATION_METHODS : selected
  VALUATION_CASES ||--o{ VALUATION_ASSUMPTIONS : states
  VALUATION_CASES ||--o{ VALUATION_LIMITATIONS : states
  VALUATION_CASES ||--o{ VALUATION_INPUTS : uses
  VALUATION_CASES ||--o{ VALUATION_CALCULATIONS : calculates
  VALUATION_CALCULATIONS ||--o{ CALCULATION_VERSIONS : versions
  VALUATION_CASES ||--o{ COMPARABLE_PROPERTIES : compares
  COMPARABLE_PROPERTIES ||--o{ COMPARABLE_ADJUSTMENTS : adjusts
  VALUATION_CASES ||--o{ VALUATION_CONCLUSIONS : concludes
  VALUATION_CASES ||--o{ REVIEW_ASSIGNMENTS : reviews
```

Purpose: support professional work without automated valuation decisions. Security scope: assigned valuer, reviewer and authorised oversight.

## Reports

```mermaid
erDiagram
  VALUATION_CASES ||--o{ REPORTS : produces
  REPORTS ||--o{ REPORT_VERSIONS : versions
  REPORT_VERSIONS ||--o{ REPORT_SECTIONS : contains
  REPORT_VERSIONS ||--o{ REPORT_DOCUMENTS : renders
  REPORT_VERSIONS ||--o{ REPORT_SIGNATURES : signed_by
  REPORTS ||--o{ REPORT_RECIPIENTS : sent_to
  REPORTS ||--o{ REPORT_ACCESS_GRANTS : authorises
  REPORTS ||--o{ REPORT_VERIFICATION_TOKENS : verifies
  REPORTS ||--o{ REPORT_STATUS_HISTORY : tracks
  REPORTS ||--o{ REPORT_AMENDMENTS : amended_by
```

Purpose: immutable report issuance. Unique constraints: version number per report, token hash. Signed/issued content is never overwritten.

## Bank Workflow

```mermaid
erDiagram
  LOAN_APPLICATIONS ||--o{ LOAN_PROPERTY_COLLATERAL : secures
  LOAN_APPLICATIONS ||--o{ BANK_VALUATION_REQUESTS : requests
  BANK_VALUATION_REQUESTS }o--|| VALUATION_REQUESTS : references
  BANK_REPORT_REVIEWS }o--|| REPORTS : reviews
  BANK_REPORT_ACCEPTANCES }o--|| REPORTS : accepts
  REVALUATION_REQUESTS }o--|| VALUATION_REQUESTS : repeats
  BANK_CASE_REFERENCES }o--|| ORGANISATIONS : scoped
```

Purpose: distinguish valuation conclusion, bank collateral assessment and bank credit decision.

## IRPV Oversight

```mermaid
erDiagram
  PROFESSIONAL_STANDARDS ||--o{ REPORT_TEMPLATES : informs
  FEE_SCHEDULES ||--o{ VALUATION_REQUESTS : prices
  QUALITY_ASSURANCE_REVIEWS }o--|| REPORTS : samples
  PROFESSIONAL_COMPLAINTS ||--o{ COMPLAINT_EVENTS : tracks
  PROFESSIONAL_COMPLAINTS ||--o{ DISCIPLINARY_REFERENCES : may_reference
  PROFESSIONAL_AUDIT_CASES }o--|| PROFESSIONAL_VALUERS : audits
```

Purpose: standards, templates, complaints, QA and audit. RVIP records authorised source decisions but does not assume suspension authority.

## Integrations

```mermaid
erDiagram
  INTEGRATION_PARTNERS ||--o{ INTEGRATIONS : owns
  INTEGRATIONS ||--o{ INTEGRATION_ENDPOINTS : exposes
  INTEGRATIONS ||--o{ INTEGRATION_PERMISSIONS : allows
  INTEGRATIONS ||--o{ INTEGRATION_CREDENTIALS_METADATA : references
  INTEGRATIONS ||--o{ SYNCHRONISATION_JOBS : runs
  SYNCHRONISATION_JOBS ||--o{ SYNCHRONISATION_EVENTS : logs
  DATA_SOURCES ||--o{ SOURCE_DATASET_VERSIONS : versions
  INTEGRATIONS ||--o{ INTEGRATION_INCIDENTS : reports
```

Purpose: mock-first connector architecture with secret references only.

## Documents

```mermaid
erDiagram
  DOCUMENTS ||--o{ DOCUMENT_VERSIONS : versions
  STORAGE_OBJECTS ||--o{ DOCUMENT_VERSIONS : stores
  DOCUMENTS ||--o{ DOCUMENT_LINKS : attaches
  DOCUMENTS ||--o{ UPLOAD_SESSIONS : uploads
  DOCUMENT_VERSIONS ||--o{ MALWARE_SCAN_RESULTS : scans
  DOCUMENTS ||--o{ DOCUMENT_ACCESS_EVENTS : audits
```

Purpose: private R2 object metadata, document versions, malware scan results and access audit. No public restricted-document URLs.

## Notifications

```mermaid
erDiagram
  NOTIFICATIONS ||--o{ NOTIFICATION_DELIVERIES : delivers
  USERS ||--o{ NOTIFICATION_PREFERENCES : configures
  CASE_THREADS ||--o{ CASE_MESSAGES : contains
  CLARIFICATION_REQUESTS ||--o{ CLARIFICATION_RESPONSES : answered_by
  SUPPORT_REQUESTS }o--|| USERS : opened_by
```

Purpose: participant-scoped messages, clarifications, support and delivery metadata.

## Audit and Compliance

```mermaid
erDiagram
  USERS ||--o{ AUDIT_EVENTS : acts
  USERS ||--o{ DATA_ACCESS_EVENTS : subject
  REPORTS ||--o{ REPORT_ACCESS_EVENTS : accessed
  USERS ||--o{ PERMISSION_CHANGE_EVENTS : changes
  RETENTION_POLICIES ||--o{ RETENTION_ACTIONS : executes
  SECURITY_INCIDENTS }o--|| AUDIT_EVENTS : related
```

Purpose: append-only compliance trail with actor, acting organisation, action, entity, request id, IP/user-agent metadata where appropriate, timestamp and safe state deltas.

## Major Entity Notes

| Entity group | Important fields | Security scope | Retention |
|---|---|---|---|
| Users and profiles | email, category, status, profile fields | user and support policy | account lifecycle |
| Organisations | type, registration ref, status | organisation | institutional lifecycle |
| Roles and permissions | permission key, role portal | organisation/platform | current plus change events |
| Properties | identifiers, observations, geometry metadata | request, consent, legal access | long-lived evidence |
| Requests | status, purpose, parties, assignments | case participants | case retention |
| Consent | giver, recipient, scope, dates, revocation | consent parties | preserve historical proof |
| Inspection | responses, GPS, photos, capture/upload time | assigned case | case evidence |
| Valuation case | methods, inputs, calculations, conclusions | valuer/reviewer/oversight | professional record |
| Reports | versions, signatures, recipients, grants | report recipients | immutable issued record |
| Documents | owner, object key, hash, classification | owner/case/grant | retention category |
| Integrations | endpoint, permissions, secret references | provider/admin | operational retention |
| Audit | actor, action, entity, safe metadata | authorised auditors | append-only |
