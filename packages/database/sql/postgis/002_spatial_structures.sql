-- PostGIS structures kept outside Prisma because Prisma does not fully model geometry.
ALTER TABLE parcel_geometries
  ADD COLUMN IF NOT EXISTS geometry geometry(MultiPolygon, 4326),
  ADD COLUMN IF NOT EXISTS centroid geography(Point, 4326) GENERATED ALWAYS AS (ST_Centroid(geometry)::geography) STORED;

ALTER TABLE administrative_areas ADD COLUMN IF NOT EXISTS boundary geometry(MultiPolygon, 4326);
ALTER TABLE planning_zones ADD COLUMN IF NOT EXISTS boundary geometry(MultiPolygon, 4326);
ALTER TABLE road_segments ADD COLUMN IF NOT EXISTS path geometry(LineString, 4326);
ALTER TABLE environmental_layers ADD COLUMN IF NOT EXISTS geometry geometry(MultiPolygon, 4326);
ALTER TABLE flood_risk_layers ADD COLUMN IF NOT EXISTS geometry geometry(MultiPolygon, 4326);
ALTER TABLE comparable_properties ADD COLUMN IF NOT EXISTS location geography(Point, 4326);
ALTER TABLE inspection_locations ADD COLUMN IF NOT EXISTS location geography(Point, 4326);
ALTER TABLE points_of_interest ADD COLUMN IF NOT EXISTS location geography(Point, 4326);

CREATE INDEX IF NOT EXISTS parcel_geometries_geometry_gist ON parcel_geometries USING GIST (geometry);
CREATE INDEX IF NOT EXISTS parcel_geometries_centroid_gist ON parcel_geometries USING GIST (centroid);
CREATE INDEX IF NOT EXISTS administrative_areas_boundary_gist ON administrative_areas USING GIST (boundary);
CREATE INDEX IF NOT EXISTS planning_zones_boundary_gist ON planning_zones USING GIST (boundary);
CREATE INDEX IF NOT EXISTS road_segments_path_gist ON road_segments USING GIST (path);
CREATE INDEX IF NOT EXISTS environmental_layers_geometry_gist ON environmental_layers USING GIST (geometry);
CREATE INDEX IF NOT EXISTS flood_risk_layers_geometry_gist ON flood_risk_layers USING GIST (geometry);
CREATE INDEX IF NOT EXISTS comparable_properties_location_gist ON comparable_properties USING GIST (location);
CREATE INDEX IF NOT EXISTS inspection_locations_location_gist ON inspection_locations USING GIST (location);
CREATE INDEX IF NOT EXISTS points_of_interest_location_gist ON points_of_interest USING GIST (location);
