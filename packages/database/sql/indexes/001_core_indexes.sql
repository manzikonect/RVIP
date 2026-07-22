CREATE INDEX IF NOT EXISTS audit_events_entity_idx ON audit_events(entity_type, entity_id);
CREATE INDEX IF NOT EXISTS audit_events_actor_idx ON audit_events(actor_user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS valuation_requests_status_idx ON valuation_requests(status, created_at DESC);
CREATE INDEX IF NOT EXISTS property_observations_property_field_idx ON property_observations(property_id, field_path, observed_at DESC);
CREATE INDEX IF NOT EXISTS documents_owner_idx ON documents(owner_user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS data_access_events_subject_idx ON data_access_events(subject_user_id, created_at DESC);
