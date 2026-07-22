# Role Permission Matrix

Permissions are database-managed capabilities assigned through:

```text
User -> Organisation membership -> Role assignment -> Role -> Role permissions -> Permission
```

Citizens normally operate without organisation membership. Multi-organisation membership requires explicit approval on the membership record and policy review.

| Portal | Internal role | Key permissions |
|---|---|---|
| Citizen | Citizen | `citizen.profile.manage`, `valuation_request.create`, `valuation_request.view_own`, `valuation_request.submit`, `valuation_request.cancel`, `valuation_request.track`, `valuation_request.link_bank`, `consent.create`, `consent.revoke`, `consent.view`, `document.upload`, `document.view_own`, `document.delete_draft`, `property.resolve`, `property.view_authorised` |
| Bank | Bank Administrator | `bank.organisation.manage`, `bank.branch.manage`, `bank.user.manage`, `bank.request.view`, `audit.view_organisation` |
| Bank | Loan Officer | `bank.request.create`, `bank.request.view`, `valuation_request.link_bank`, `document.view_authorised`, `consent.view`, `valuation_request.track` |
| Bank | Credit Analyst | `bank.request.view`, `bank.report.review`, `document.view_authorised`, `property.view_authorised` |
| Bank | Risk Reviewer | `bank.report.review`, `bank.report.accept`, `bank.revaluation.request`, `audit.view_organisation` |
| Bank | Bank Auditor | `bank.request.view`, `audit.view_organisation`, `document.view_authorised` |
| Valuer | Firm Administrator | `valuer.profile.manage`, `valuer.assignment.view`, `review.case.view`, `audit.view_organisation` |
| Valuer | Professional Valuer | `valuer.assignment.view`, `valuer.assignment.accept`, `valuer.assignment.decline`, `valuer.conflict.declare`, `property.resolve`, `property.view_authorised`, `property.observation.view`, `valuer.inspection.create`, `valuer.inspection.submit`, `valuer.observation.create`, `valuer.comparable.manage`, `valuer.calculation.manage`, `valuer.report.create`, `valuer.report.submit` |
| Valuer | Senior Valuer | Professional Valuer permissions plus `review.report.review`, `review.report.approve`, `review.report.return`, `valuer.report.sign`, `valuer.report.amend` |
| Valuer | Professional Reviewer | `review.case.view`, `review.report.review`, `review.report.approve`, `review.report.return` |
| Valuer | Field Inspector | `valuer.assignment.view`, `valuer.inspection.create`, `valuer.inspection.submit`, `document.upload` |
| Valuer | Trainee Valuer | `valuer.assignment.view`, `property.observation.view`, `valuer.comparable.manage` under supervision |
| IRPV | Registry Officer | `irpv.valuer.verify`, `irpv.firm.verify`, `irpv.standard.manage`, `irpv.template.manage` |
| IRPV | QA Officer | `irpv.quality_review`, `irpv.complaint.review`, `irpv.audit.view`, `review.case.view` |
| Government | Data Officer | `government.source.manage`, `government.dataset.view`, `property.resolve`, `property.observation.view` |
| Government | Connector Admin | `government.connector.manage`, `government.source.manage`, `government.analytics.view` |
| Platform Admin | Restricted Support Admin | `platform.organisation.manage`, `platform.user.support`, `platform.integration.manage`, `platform.security.manage`, `platform.settings.manage`, `audit.view_platform` |

Least privilege rule: permissions are granted only for the organisation and case scope established by membership, party records, consent, report grants or legal oversight.
