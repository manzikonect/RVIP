ALTER TABLE property_observations
  ADD CONSTRAINT property_observations_confidence_range CHECK (confidence_score IS NULL OR (confidence_score >= 0 AND confidence_score <= 1));

ALTER TABLE valuation_requests
  ADD CONSTRAINT valuation_requests_submitted_after_created CHECK (submitted_at IS NULL OR submitted_at >= created_at);

ALTER TABLE report_versions
  ADD CONSTRAINT report_versions_positive_version CHECK (version_number > 0);

ALTER TABLE consents
  ADD CONSTRAINT consents_expiry_after_start CHECK (expires_at IS NULL OR expires_at > starts_at);
