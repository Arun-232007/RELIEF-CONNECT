-- Reference schema (SQLAlchemy models auto-create these on first run,
-- but keep this file for anyone who wants to inspect/set up the DB
-- manually, or hand to a teammate without running Python).
--
-- Kept in sync with all 15 models in app/models/ and with the Alembic
-- migration app/migrations/versions/0001_initial_schema.py.

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR NOT NULL,
    phone_number VARCHAR UNIQUE NOT NULL,
    email VARCHAR UNIQUE,
    password_hash VARCHAR NOT NULL,
    role VARCHAR NOT NULL,
    preferred_language VARCHAR DEFAULT 'en',
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS volunteer_profiles (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL UNIQUE,
    skills VARCHAR[] DEFAULT '{}',
    resources VARCHAR[] DEFAULT '{}',
    current_latitude VARCHAR,
    current_longitude VARCHAR
);

CREATE TABLE IF NOT EXISTS ngo_profiles (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL UNIQUE,
    organization_name VARCHAR NOT NULL,
    registration_number VARCHAR
);

CREATE TABLE IF NOT EXISTS relief_requests (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    reported_by UUID REFERENCES users(id),
    category VARCHAR NOT NULL,
    description TEXT,
    latitude FLOAT,
    longitude FLOAT,
    pincode VARCHAR,
    photo_url VARCHAR,
    status VARCHAR DEFAULT 'pending',
    urgency VARCHAR DEFAULT 'medium',
    source VARCHAR DEFAULT 'app',
    is_duplicate_of UUID REFERENCES relief_requests(id),
    created_at TIMESTAMPTZ DEFAULT now(),
    synced_at TIMESTAMPTZ
);

CREATE TABLE IF NOT EXISTS request_photos (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    request_id UUID NOT NULL REFERENCES relief_requests(id),
    photo_url VARCHAR NOT NULL,
    uploaded_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS assignments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    request_id UUID REFERENCES relief_requests(id),
    volunteer_id UUID REFERENCES users(id),
    status VARCHAR DEFAULT 'accepted',
    accepted_at TIMESTAMPTZ DEFAULT now(),
    completed_at TIMESTAMPTZ
);

CREATE TABLE IF NOT EXISTS locations (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR NOT NULL,
    latitude FLOAT NOT NULL,
    longitude FLOAT NOT NULL
);

CREATE TABLE IF NOT EXISTS alerts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title VARCHAR NOT NULL,
    message TEXT NOT NULL,
    severity VARCHAR DEFAULT 'info',
    zone VARCHAR,
    published_by UUID NOT NULL REFERENCES users(id),
    created_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS shelters (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR NOT NULL,
    latitude FLOAT NOT NULL,
    longitude FLOAT NOT NULL,
    capacity INTEGER,
    contact_number VARCHAR
);

CREATE TABLE IF NOT EXISTS hospitals (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR NOT NULL,
    latitude FLOAT NOT NULL,
    longitude FLOAT NOT NULL,
    capacity INTEGER,
    contact_number VARCHAR
);

CREATE TABLE IF NOT EXISTS relief_centres (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR NOT NULL,
    latitude FLOAT NOT NULL,
    longitude FLOAT NOT NULL,
    capacity INTEGER,
    contact_number VARCHAR
);

CREATE TABLE IF NOT EXISTS blocked_roads (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    road_name VARCHAR NOT NULL,
    reason TEXT,
    geojson_path TEXT
);

CREATE TABLE IF NOT EXISTS affected_zones (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    zone_name VARCHAR NOT NULL,
    severity VARCHAR DEFAULT 'medium',
    geojson_path TEXT
);

CREATE TABLE IF NOT EXISTS notifications (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id),
    title VARCHAR NOT NULL,
    body TEXT NOT NULL,
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS sync_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    device_id VARCHAR NOT NULL,
    records_synced INTEGER DEFAULT 0,
    synced_at TIMESTAMPTZ DEFAULT now()
);
