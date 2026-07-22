-- Controlled valuation-request status transitions for application enforcement.
INSERT INTO valuation_request_status_transitions (id, from_status, to_status, required_permission)
VALUES
  (gen_random_uuid(), 'DRAFT', 'SUBMITTED', 'valuation_request.submit'),
  (gen_random_uuid(), 'SUBMITTED', 'AWAITING_CONSENT', 'valuation_request.submit'),
  (gen_random_uuid(), 'AWAITING_CONSENT', 'READY_FOR_ASSIGNMENT', 'consent.view'),
  (gen_random_uuid(), 'READY_FOR_ASSIGNMENT', 'VALUER_ASSIGNED', 'valuation_request.assign'),
  (gen_random_uuid(), 'VALUER_ASSIGNED', 'ACCEPTED_BY_VALUER', 'valuer.assignment.accept'),
  (gen_random_uuid(), 'ACCEPTED_BY_VALUER', 'INSPECTION_SCHEDULED', 'valuer.inspection.create'),
  (gen_random_uuid(), 'INSPECTION_SCHEDULED', 'VALUATION_IN_PROGRESS', 'valuer.inspection.submit'),
  (gen_random_uuid(), 'VALUATION_IN_PROGRESS', 'UNDER_REVIEW', 'valuer.report.submit'),
  (gen_random_uuid(), 'UNDER_REVIEW', 'COMPLETED', 'review.report.approve'),
  (gen_random_uuid(), 'UNDER_REVIEW', 'CLARIFICATION_REQUESTED', 'review.report.return'),
  (gen_random_uuid(), 'COMPLETED', 'AMENDED', 'valuer.report.amend')
ON CONFLICT (from_status, to_status) DO NOTHING;
