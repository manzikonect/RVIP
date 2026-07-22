# Project Blueprint

## Vision

RVIP will become the trusted workflow and intelligence layer for property valuation requests in Rwanda, joining citizens, banks, valuation professionals, IRPV and government data providers around one auditable process.

## Strategic Objectives

- Reduce duplicated manual request handling.
- Preserve professional valuation independence.
- Capture consent, provenance and evidence for every case.
- Provide banks and citizens with authorised report access.
- Help IRPV verify professional compliance.
- Integrate official data sources without replacing them.

## Scope

RVIP will manage account access, organisations, permissions, requests, consent, assignments, UPI resolution, property observations, inspections, valuation-case records, report versions, reviews, documents, notifications, complaints, audit and integration metadata.

## Non-Goals

RVIP will not replace LAIS, change titles, alter parcel boundaries, make bank credit decisions, store payment credentials, store public restricted-document URLs or automate final valuation conclusions in this phase.

## Users

The external portals are Citizen, Bank, Valuer and Government/IRPV. Internal Platform Administration is restricted to operational support, configuration, monitoring and audit access.

## Central Lifecycle

```text
Citizen or bank creates valuation request
  -> Citizen provides consent
  -> Approved valuer or valuation firm is assigned
  -> Valuer accepts and declares conflicts of interest
  -> UPI is validated
  -> Property intelligence is retrieved
  -> Inspection is conducted
  -> Valuation analysis is completed
  -> Draft report is submitted
  -> Professional review is completed
  -> Final report is issued
  -> Citizen and bank receive authorised access
  -> IRPV may verify professional compliance
```

## Phase 1 Scope

Phase 1 delivers one complete valuation journey using mock connectors and human-entered valuation evidence. It excludes live institutional integrations, payment-provider integration, offline inspection sync and automated valuation algorithms.

## Future Scope

Future phases add richer comparables, report signatures, PDF generation, live government GIS layers, payment integration, offline inspection capture, analytics and approved automated assistance.

## Dependencies

RVIP depends on formal mandates from the operating institution, IRPV, National Land Authority, data providers, banks, identity providers, hosting providers and communications providers.

## Success Indicators

Successful rollout should show lower request turnaround time, fewer unauthorised report transfers, clearer provenance, reviewable professional decisions, higher bank confidence and audit-ready oversight.
