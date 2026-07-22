# Decisions Pending

| Decision needed | Why it matters | Responsible stakeholder | Development impact | Prototype assumption | Resolve before |
|---|---|---|---|---|---|
| Official RVIP operating institution | Defines accountability | Government sponsor | Org model and admin authority | Mock RVIP operator | Phase 1 |
| Formal IRPV relationship | Defines oversight powers | IRPV and sponsor | QA, registry, audit permissions | IRPV can verify and sample | Phase 1 |
| National Land Authority relationship | Controls LAIS access | NLA and sponsor | UPI and parcel connector | Mock LAIS read-only | Phase 1 |
| LAIS specifications | Prevents wrong integration | NLA technical team | Connector contracts | Mock endpoints | Phase 2 |
| Official UPI rules | Enables validation | NLA | UPI normalisation | Configurable identifier scheme | Phase 1 |
| Identity verification method | Protects citizen authority | Sponsor and ID provider | Onboarding workflow | Email plus manual review | Phase 1 |
| Property-authority verification | Avoids unauthorised requests | NLA, banks, sponsor | Consent and request gating | Claim plus evidence upload | Phase 1 |
| Consent wording | Legal validity | Legal/data protection | Consent screens and records | Placeholder text forbidden in production | Phase 1 |
| DPIA | Privacy compliance | Data protection officer | Data minimisation and retention | Restricted classifications | Phase 1 |
| Valuation standards | Professional compliance | IRPV | Report template and review | Draft standard records | Phase 1 |
| Report template | Consistent outputs | IRPV | Report sections | Versioned template placeholder | Phase 2 |
| Required review levels | Controls issuance | IRPV | Workflow gates | Senior valuer review | Phase 1 |
| Digital-signature authority | Enables signed reports | IRPV and legal | Signature provider integration | Signature metadata only | Phase 2 |
| Report validity period | Bank and public reliance | IRPV and banks | Expiry and verification | Configurable field later | Phase 2 |
| Revaluation rules | Controls amendments | IRPV and banks | Revaluation workflow | Manual request | Phase 2 |
| Fee model | Payment and invoices | Sponsor, banks, IRPV | Fee tables and quotes | Planning schema only | Phase 2 |
| Institution onboarding authority | Prevents fake orgs | Sponsor | Verification workflow | Platform-admin approval | Phase 1 |
| Complaint process | Oversight workflow | IRPV and sponsor | Complaint statuses | Open/review/closed | Phase 2 |
| Retention periods | Legal deletion rules | Legal/data protection | Retention policies | No automatic purge | Phase 2 |
| Data-sharing agreements | Controls access | All providers | Integration access | Mock data only | Phase 2 |
| Hosting jurisdiction | Compliance | Sponsor | Cloudflare/Postgres choice | Not production deployed | Phase 1 |
| Disaster recovery | Operational resilience | Sponsor and ops | Backup design | Deferred architecture | Phase 4 |
| Production PostgreSQL provider | Production connectivity | Technical sponsor | Hyperdrive setup | Local PostGIS only | Phase 1 |
| Email/SMS providers | Notifications | Ops and procurement | Delivery adapters | Notification metadata only | Phase 2 |
