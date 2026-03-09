-- Enable TimescaleDB extension
CREATE EXTENSION IF NOT EXISTS timescaledb;

-- Sensor locations
CREATE TABLE sensors (
    id SERIAL PRIMARY KEY,
    sensor_name VARCHAR(50) NOT NULL,
    sensor_type VARCHAR(30) NOT NULL,
    location VARCHAR(100) NOT NULL,
    unit VARCHAR(20) NOT NULL,
    is_active BOOLEAN DEFAULT true
);

-- Sensor readings (time-series data)
CREATE TABLE sensor_readings (
    time TIMESTAMPTZ NOT NULL,
    sensor_id INTEGER NOT NULL REFERENCES sensors(id),
    value DOUBLE PRECISION NOT NULL,
    quality VARCHAR(10) DEFAULT 'good' CHECK (quality IN ('good', 'suspect', 'bad'))
);

-- Convert to hypertable (TimescaleDB's core concept)
SELECT create_hypertable('sensor_readings', 'time');

-- Create index for common queries
CREATE INDEX idx_sensor_readings_sensor_time ON sensor_readings (sensor_id, time DESC);
