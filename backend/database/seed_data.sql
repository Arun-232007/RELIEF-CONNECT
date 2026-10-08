-- Sample data so demo day doesn't start with an empty database.
-- Easiest path: register these users through /api/auth/register once
-- the API is running (so passwords hash correctly), then run just the
-- shelter/hospital inserts below directly.

INSERT INTO shelters (name, latitude, longitude, capacity, contact_number) VALUES
('Government High School Relief Camp', 13.0827, 80.2707, 200, '9840000001'),
('Community Hall Shelter', 13.0674, 80.2376, 150, '9840000002');

INSERT INTO hospitals (name, latitude, longitude, capacity, contact_number) VALUES
('Government General Hospital', 13.0798, 80.2609, 500, '9840000003');
