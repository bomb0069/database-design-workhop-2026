-- Insert sensors
INSERT INTO sensors (sensor_name, sensor_type, location, unit) VALUES
('temp_office_1', 'temperature', 'สำนักงาน ชั้น 1', '°C'),
('temp_office_2', 'temperature', 'สำนักงาน ชั้น 2', '°C'),
('temp_server_room', 'temperature', 'ห้อง Server', '°C'),
('humidity_office_1', 'humidity', 'สำนักงาน ชั้น 1', '%'),
('humidity_server_room', 'humidity', 'ห้อง Server', '%'),
('power_main', 'power', 'มิเตอร์หลัก', 'kW'),
('power_server', 'power', 'ห้อง Server', 'kW'),
('co2_office_1', 'co2', 'สำนักงาน ชั้น 1', 'ppm');

-- Generate time-series data for the last 7 days, every 5 minutes
-- Temperature sensors (normal range 22-28°C, server room 18-24°C)
INSERT INTO sensor_readings (time, sensor_id, value)
SELECT
    time_bucket,
    1,
    25 + 3 * sin(EXTRACT(HOUR FROM time_bucket)::float * pi() / 12) + (random() - 0.5) * 2
FROM generate_series(
    NOW() - INTERVAL '7 days',
    NOW(),
    INTERVAL '5 minutes'
) AS time_bucket;

INSERT INTO sensor_readings (time, sensor_id, value)
SELECT
    time_bucket,
    2,
    24 + 3 * sin(EXTRACT(HOUR FROM time_bucket)::float * pi() / 12) + (random() - 0.5) * 2
FROM generate_series(
    NOW() - INTERVAL '7 days',
    NOW(),
    INTERVAL '5 minutes'
) AS time_bucket;

INSERT INTO sensor_readings (time, sensor_id, value)
SELECT
    time_bucket,
    3,
    21 + 2 * sin(EXTRACT(HOUR FROM time_bucket)::float * pi() / 24) + (random() - 0.5) * 1.5
FROM generate_series(
    NOW() - INTERVAL '7 days',
    NOW(),
    INTERVAL '5 minutes'
) AS time_bucket;

-- Humidity sensors (40-70%)
INSERT INTO sensor_readings (time, sensor_id, value)
SELECT
    time_bucket,
    4,
    55 + 10 * sin(EXTRACT(HOUR FROM time_bucket)::float * pi() / 12) + (random() - 0.5) * 5
FROM generate_series(
    NOW() - INTERVAL '7 days',
    NOW(),
    INTERVAL '5 minutes'
) AS time_bucket;

INSERT INTO sensor_readings (time, sensor_id, value)
SELECT
    time_bucket,
    5,
    45 + 5 * sin(EXTRACT(HOUR FROM time_bucket)::float * pi() / 24) + (random() - 0.5) * 3
FROM generate_series(
    NOW() - INTERVAL '7 days',
    NOW(),
    INTERVAL '5 minutes'
) AS time_bucket;

-- Power sensors (variable load)
INSERT INTO sensor_readings (time, sensor_id, value)
SELECT
    time_bucket,
    6,
    CASE
        WHEN EXTRACT(HOUR FROM time_bucket) BETWEEN 8 AND 18 THEN 150 + (random() * 50)
        ELSE 50 + (random() * 20)
    END
FROM generate_series(
    NOW() - INTERVAL '7 days',
    NOW(),
    INTERVAL '5 minutes'
) AS time_bucket;

INSERT INTO sensor_readings (time, sensor_id, value)
SELECT
    time_bucket,
    7,
    80 + (random() * 20)
FROM generate_series(
    NOW() - INTERVAL '7 days',
    NOW(),
    INTERVAL '5 minutes'
) AS time_bucket;

-- CO2 sensor (higher during work hours)
INSERT INTO sensor_readings (time, sensor_id, value)
SELECT
    time_bucket,
    8,
    CASE
        WHEN EXTRACT(HOUR FROM time_bucket) BETWEEN 9 AND 17 THEN 600 + (random() * 200)
        ELSE 400 + (random() * 50)
    END
FROM generate_series(
    NOW() - INTERVAL '7 days',
    NOW(),
    INTERVAL '5 minutes'
) AS time_bucket;
