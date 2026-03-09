-- ============================================================
-- Lab 14: Time Series Monitoring System - Schema
-- ============================================================
-- สร้าง schema สำหรับระบบ monitoring ที่เก็บ metrics ต่างๆ
-- ใช้ TimescaleDB extension เพื่อจัดการ time-series data
-- ============================================================

-- Enable TimescaleDB extension
CREATE EXTENSION IF NOT EXISTS timescaledb;

-- ============================================================
-- 1. Services Table - บริการที่ถูก monitor
-- ============================================================
CREATE TABLE services (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,
    service_type VARCHAR(30) NOT NULL,
    description TEXT
);

-- ============================================================
-- 2. HTTP Request Metrics - ข้อมูล HTTP requests
-- ============================================================
-- เก็บข้อมูลทุก request ที่เข้ามาในระบบ
-- ใช้ hypertable เพื่อ partition ตาม time อัตโนมัติ
CREATE TABLE http_requests (
    time TIMESTAMPTZ NOT NULL,
    service_id INTEGER NOT NULL REFERENCES services(id),
    method VARCHAR(10) NOT NULL,
    endpoint VARCHAR(200) NOT NULL,
    status_code INTEGER NOT NULL,
    response_time_ms DOUBLE PRECISION NOT NULL,
    request_size_bytes INTEGER,
    response_size_bytes INTEGER
);
SELECT create_hypertable('http_requests', 'time');

-- ============================================================
-- 3. System Metrics - CPU, Memory, Disk, Network
-- ============================================================
-- เก็บ resource usage ของแต่ละ service
CREATE TABLE system_metrics (
    time TIMESTAMPTZ NOT NULL,
    service_id INTEGER NOT NULL REFERENCES services(id),
    cpu_percent DOUBLE PRECISION,
    memory_used_mb DOUBLE PRECISION,
    memory_total_mb DOUBLE PRECISION,
    disk_used_percent DOUBLE PRECISION,
    network_in_bytes BIGINT,
    network_out_bytes BIGINT
);
SELECT create_hypertable('system_metrics', 'time');

-- ============================================================
-- 4. Error Logs - บันทึก errors
-- ============================================================
-- เก็บ error ที่เกิดขึ้นในระบบ แบ่งตาม level
CREATE TABLE error_logs (
    time TIMESTAMPTZ NOT NULL,
    service_id INTEGER NOT NULL REFERENCES services(id),
    error_level VARCHAR(10) NOT NULL CHECK (error_level IN ('WARNING', 'ERROR', 'CRITICAL')),
    error_message TEXT NOT NULL,
    stack_trace TEXT,
    user_id VARCHAR(50)
);
SELECT create_hypertable('error_logs', 'time');

-- ============================================================
-- 5. Continuous Aggregates - สรุปข้อมูลอัตโนมัติ
-- ============================================================
-- TimescaleDB จะคำนวณ aggregate ให้อัตโนมัติตาม schedule
-- ช่วยให้ query เร็วขึ้นมากเมื่อดูข้อมูลระดับชั่วโมง/วัน

-- สรุป HTTP request statistics รายชั่วโมง
CREATE MATERIALIZED VIEW hourly_request_stats
WITH (timescaledb.continuous) AS
SELECT
    time_bucket('1 hour', time) AS hour,
    service_id,
    method,
    COUNT(*) AS request_count,
    AVG(response_time_ms) AS avg_response_time,
    percentile_cont(0.95) WITHIN GROUP (ORDER BY response_time_ms) AS p95_response_time,
    percentile_cont(0.99) WITHIN GROUP (ORDER BY response_time_ms) AS p99_response_time,
    SUM(CASE WHEN status_code >= 500 THEN 1 ELSE 0 END) AS error_count
FROM http_requests
GROUP BY hour, service_id, method
WITH NO DATA;

-- สรุป System metrics รายชั่วโมง
CREATE MATERIALIZED VIEW hourly_system_stats
WITH (timescaledb.continuous) AS
SELECT
    time_bucket('1 hour', time) AS hour,
    service_id,
    AVG(cpu_percent) AS avg_cpu,
    MAX(cpu_percent) AS max_cpu,
    AVG(memory_used_mb) AS avg_memory,
    MAX(memory_used_mb) AS max_memory
FROM system_metrics
GROUP BY hour, service_id
WITH NO DATA;

-- ============================================================
-- 6. Retention Policies - ลบข้อมูลเก่าอัตโนมัติ
-- ============================================================
-- http_requests: เก็บ 30 วัน (ข้อมูลเยอะ ไม่ต้องเก็บนาน)
-- system_metrics: เก็บ 30 วัน
-- error_logs: เก็บ 90 วัน (errors ควรเก็บนานกว่า)
SELECT add_retention_policy('http_requests', INTERVAL '30 days');
SELECT add_retention_policy('system_metrics', INTERVAL '30 days');
SELECT add_retention_policy('error_logs', INTERVAL '90 days');

-- ============================================================
-- 7. Continuous Aggregate Refresh Policies
-- ============================================================
-- กำหนดให้ refresh aggregate ทุก 1 ชั่วโมง
-- start_offset: ย้อนหลังไป 3 ชั่วโมง (เผื่อข้อมูลมาช้า)
-- end_offset: ไม่รวม 1 ชั่วโมงล่าสุด (ข้อมูลอาจยังไม่ครบ)
SELECT add_continuous_aggregate_policy('hourly_request_stats',
    start_offset => INTERVAL '3 hours',
    end_offset => INTERVAL '1 hour',
    schedule_interval => INTERVAL '1 hour');

SELECT add_continuous_aggregate_policy('hourly_system_stats',
    start_offset => INTERVAL '3 hours',
    end_offset => INTERVAL '1 hour',
    schedule_interval => INTERVAL '1 hour');
