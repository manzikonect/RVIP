# User Workflows

## First Valuation Journey

```text
Citizen or bank submits request
  -> citizen authority and consent are recorded
  -> request becomes ready for assignment
  -> valuer or firm is assigned
  -> valuer accepts and declares conflicts
  -> UPI is resolved with mock connectors
  -> property observations are captured with provenance
  -> inspection is scheduled and submitted
  -> valuation case captures methods, assumptions, inputs and conclusions
  -> draft report is submitted for review
  -> reviewer approves or returns it
  -> final report is signed or issued
  -> authorised citizen and bank recipients receive access
  -> IRPV may sample or audit
```

## Status Control

Valuation request transitions are controlled. APIs must reject arbitrary status jumps and write `valuation_request_status_history`.

## Amendments

Issued reports cannot be overwritten. Corrections create a new report version or `report_amendments` record.
