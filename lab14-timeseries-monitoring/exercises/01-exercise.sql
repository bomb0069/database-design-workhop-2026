-- ============================================================
-- Lab 14: Time Series Monitoring System - Exercises
-- ============================================================
-- ทำแบบฝึกหัดเหล่านี้เพื่อเรียนรู้การ query time-series data
-- เชื่อมต่อ: psql -h localhost -U workshop -d workshop
-- ============================================================


-- ============================================================
-- Exercise 1: Request Rate
-- จำนวน requests ต่อนาทีของแต่ละ service (ย้อนหลัง 1 ชั่วโมง)
-- ============================================================
-- ใช้ time_bucket() เพื่อจัดกลุ่มข้อมูลเป็นช่วงนาที
-- JOIN กับ services เพื่อแสดงชื่อ service

SELECT
    time_bucket('1 minute', hr.time) AS minute,
    s.name AS service_name,
    COUNT(*) AS request_count
FROM http_requests hr
JOIN services s ON s.id = hr.service_id
WHERE hr.time > NOW() - INTERVAL '1 hour'
GROUP BY minute, s.name
ORDER BY minute DESC, s.name;


-- ============================================================
-- Exercise 2: Response Time Statistics
-- ค่าเฉลี่ย, P95, P99 response time รายชั่วโมง
-- ============================================================
-- P95 = 95th percentile (95% ของ requests เร็วกว่าค่านี้)
-- P99 = 99th percentile (ค่าที่ช้าที่สุด 1% จะเกินค่านี้)

SELECT
    time_bucket('1 hour', hr.time) AS hour,
    s.name AS service_name,
    ROUND(AVG(hr.response_time_ms)::numeric, 2) AS avg_response_ms,
    ROUND(percentile_cont(0.95) WITHIN GROUP (ORDER BY hr.response_time_ms)::numeric, 2) AS p95_response_ms,
    ROUND(percentile_cont(0.99) WITHIN GROUP (ORDER BY hr.response_time_ms)::numeric, 2) AS p99_response_ms,
    COUNT(*) AS total_requests
FROM http_requests hr
JOIN services s ON s.id = hr.service_id
WHERE hr.time > NOW() - INTERVAL '24 hours'
GROUP BY hour, s.name
ORDER BY hour DESC, s.name;


-- ============================================================
-- Exercise 3: Error Rate
-- สัดส่วน error (5xx) ต่อ total requests รายชั่วโมง
-- ============================================================
-- Error rate = (จำนวน 5xx / total requests) * 100
-- ค่าที่ดี: < 1%, ต้องดูแล: 1-5%, วิกฤต: > 5%

SELECT
    time_bucket('1 hour', hr.time) AS hour,
    s.name AS service_name,
    COUNT(*) AS total_requests,
    SUM(CASE WHEN hr.status_code >= 500 THEN 1 ELSE 0 END) AS error_count,
    ROUND(
        (SUM(CASE WHEN hr.status_code >= 500 THEN 1 ELSE 0 END)::numeric / COUNT(*)) * 100,
        2
    ) AS error_rate_percent
FROM http_requests hr
JOIN services s ON s.id = hr.service_id
WHERE hr.time > NOW() - INTERVAL '24 hours'
GROUP BY hour, s.name
ORDER BY hour DESC, error_rate_percent DESC;


-- ============================================================
-- Exercise 4: Top Slowest Endpoints
-- Endpoints ที่ช้าที่สุด (เรียงตาม avg response time)
-- ============================================================
-- ดูว่า endpoint ไหนทำให้ระบบช้า เพื่อปรับปรุง performance

SELECT
    s.name AS service_name,
    hr.endpoint,
    hr.method,
    COUNT(*) AS request_count,
    ROUND(AVG(hr.response_time_ms)::numeric, 2) AS avg_response_ms,
    ROUND(MAX(hr.response_time_ms)::numeric, 2) AS max_response_ms,
    ROUND(percentile_cont(0.95) WITHIN GROUP (ORDER BY hr.response_time_ms)::numeric, 2) AS p95_response_ms
FROM http_requests hr
JOIN services s ON s.id = hr.service_id
WHERE hr.time > NOW() - INTERVAL '24 hours'
GROUP BY s.name, hr.endpoint, hr.method
ORDER BY avg_response_ms DESC
LIMIT 20;


-- ============================================================
-- Exercise 5: System Metrics Trend
-- CPU/Memory trend ของแต่ละ service
-- ============================================================
-- ดู trend เพื่อ capacity planning
-- ถ้า memory เพิ่มขึ้นเรื่อยๆ อาจมี memory leak

SELECT
    time_bucket('1 hour', sm.time) AS hour,
    s.name AS service_name,
    ROUND(AVG(sm.cpu_percent)::numeric, 1) AS avg_cpu_percent,
    ROUND(MAX(sm.cpu_percent)::numeric, 1) AS max_cpu_percent,
    ROUND(AVG(sm.memory_used_mb)::numeric, 0) AS avg_memory_mb,
    ROUND(MAX(sm.memory_used_mb)::numeric, 0) AS max_memory_mb,
    ROUND(AVG(sm.memory_used_mb / sm.memory_total_mb * 100)::numeric, 1) AS memory_usage_percent
FROM system_metrics sm
JOIN services s ON s.id = sm.service_id
WHERE sm.time > NOW() - INTERVAL '24 hours'
GROUP BY hour, s.name
ORDER BY hour DESC, s.name;


-- ============================================================
-- Exercise 6: Alerts
-- หาช่วงเวลาที่ CPU > 70% หรือ response time > 1000ms
-- ============================================================
-- จำลองระบบ alerting: หาช่วงที่มีปัญหา

-- 6a: CPU Alerts - ช่วงที่ CPU สูงเกิน 70%
SELECT
    sm.time,
    s.name AS service_name,
    ROUND(sm.cpu_percent::numeric, 1) AS cpu_percent,
    'HIGH CPU' AS alert_type
FROM system_metrics sm
JOIN services s ON s.id = sm.service_id
WHERE sm.cpu_percent > 70
  AND sm.time > NOW() - INTERVAL '24 hours'
ORDER BY sm.cpu_percent DESC
LIMIT 20;

-- 6b: Slow Response Alerts - requests ที่ช้ากว่า 1000ms
SELECT
    hr.time,
    s.name AS service_name,
    hr.endpoint,
    ROUND(hr.response_time_ms::numeric, 0) AS response_time_ms,
    hr.status_code,
    'SLOW RESPONSE' AS alert_type
FROM http_requests hr
JOIN services s ON s.id = hr.service_id
WHERE hr.response_time_ms > 1000
  AND hr.time > NOW() - INTERVAL '24 hours'
ORDER BY hr.response_time_ms DESC
LIMIT 20;

-- 6c: รวม alerts ทั้งสองประเภท เรียงตามเวลา
(
    SELECT
        sm.time,
        s.name AS service_name,
        'HIGH CPU: ' || ROUND(sm.cpu_percent::numeric, 1) || '%' AS alert_detail
    FROM system_metrics sm
    JOIN services s ON s.id = sm.service_id
    WHERE sm.cpu_percent > 70
      AND sm.time > NOW() - INTERVAL '6 hours'
)
UNION ALL
(
    SELECT
        hr.time,
        s.name AS service_name,
        'SLOW RESPONSE: ' || ROUND(hr.response_time_ms::numeric, 0) || 'ms on ' || hr.endpoint AS alert_detail
    FROM http_requests hr
    JOIN services s ON s.id = hr.service_id
    WHERE hr.response_time_ms > 1000
      AND hr.time > NOW() - INTERVAL '6 hours'
)
ORDER BY time DESC
LIMIT 30;


-- ============================================================
-- Exercise 7: Continuous Aggregate vs Raw Query
-- เปรียบเทียบ performance ระหว่างข้อมูลจาก continuous aggregate
-- กับ raw query
-- ============================================================
-- ใช้ EXPLAIN ANALYZE เพื่อดู execution time

-- 7a: Query จาก Continuous Aggregate (เร็ว!)
EXPLAIN ANALYZE
SELECT
    hour,
    s.name,
    request_count,
    ROUND(avg_response_time::numeric, 2) AS avg_response_ms,
    ROUND(p95_response_time::numeric, 2) AS p95_response_ms,
    error_count
FROM hourly_request_stats hrs
JOIN services s ON s.id = hrs.service_id
WHERE hour > NOW() - INTERVAL '24 hours'
ORDER BY hour DESC, s.name;

-- 7b: Raw Query แบบเดียวกัน (ช้ากว่า เพราะต้องคำนวณใหม่ทุกครั้ง)
EXPLAIN ANALYZE
SELECT
    time_bucket('1 hour', hr.time) AS hour,
    s.name,
    COUNT(*) AS request_count,
    ROUND(AVG(hr.response_time_ms)::numeric, 2) AS avg_response_ms,
    ROUND(percentile_cont(0.95) WITHIN GROUP (ORDER BY hr.response_time_ms)::numeric, 2) AS p95_response_ms,
    SUM(CASE WHEN hr.status_code >= 500 THEN 1 ELSE 0 END) AS error_count
FROM http_requests hr
JOIN services s ON s.id = hr.service_id
WHERE hr.time > NOW() - INTERVAL '24 hours'
GROUP BY time_bucket('1 hour', hr.time), s.name
ORDER BY hour DESC, s.name;

-- สังเกต: Continuous Aggregate จะเร็วกว่ามาก
-- เพราะข้อมูลถูกคำนวณไว้ล่วงหน้าแล้ว


-- ============================================================
-- Exercise 8: Retention Policies & Compression
-- ดู retention policies และทดสอบ compression
-- ============================================================

-- 8a: ดู retention policies ที่ตั้งไว้
SELECT
    ht.hypertable_name,
    j.schedule_interval,
    config
FROM timescaledb_information.jobs j
JOIN timescaledb_information.hypertables ht
    ON j.hypertable_name = ht.hypertable_name
WHERE j.proc_name = 'policy_retention';

-- 8b: ดูขนาดของ hypertables
SELECT
    hypertable_name,
    pg_size_pretty(hypertable_size(format('%I.%I', hypertable_schema, hypertable_name)::regclass)) AS total_size,
    pg_size_pretty(pg_total_relation_size(format('%I.%I', hypertable_schema, hypertable_name)::regclass)) AS table_size,
    num_chunks
FROM timescaledb_information.hypertables;

-- 8c: ดู chunks ของ http_requests
SELECT
    chunk_name,
    range_start,
    range_end,
    pg_size_pretty(
        pg_total_relation_size(format('%I.%I', chunk_schema, chunk_name)::regclass)
    ) AS chunk_size,
    is_compressed
FROM timescaledb_information.chunks
WHERE hypertable_name = 'http_requests'
ORDER BY range_start DESC;

-- 8d: เปิด compression สำหรับ http_requests
-- (ตั้งค่า compression policy)
ALTER TABLE http_requests SET (
    timescaledb.compress,
    timescaledb.compress_segmentby = 'service_id',
    timescaledb.compress_orderby = 'time DESC'
);

-- เพิ่ม compression policy: compress chunks ที่เก่ากว่า 1 วัน
SELECT add_compression_policy('http_requests', INTERVAL '1 day');

-- 8e: ดูขนาดหลัง compress (รอสักครู่แล้วรันอีกครั้ง)
-- หรือ compress แบบ manual:
-- SELECT compress_chunk(c.chunk_name::regclass)
-- FROM timescaledb_information.chunks c
-- WHERE c.hypertable_name = 'http_requests'
--   AND NOT c.is_compressed
--   AND c.range_end < NOW() - INTERVAL '1 day';


-- ============================================================
-- Exercise 9: Dashboard Queries (Grafana-ready)
-- Queries ที่เหมาะสำหรับสร้าง Grafana panels
-- ============================================================
-- Grafana ต้องการ column "time" สำหรับ time series panels

-- 9a: Request Rate per Service (Time Series Panel)
-- ใช้ $__timeFilter(time) ใน Grafana จริง
SELECT
    time_bucket('1 minute', time) AS time,
    s.name AS metric,
    COUNT(*) AS value
FROM http_requests hr
JOIN services s ON s.id = hr.service_id
WHERE time > NOW() - INTERVAL '3 hours'
GROUP BY 1, 2
ORDER BY 1;

-- 9b: Average Response Time per Service (Time Series Panel)
SELECT
    time_bucket('5 minutes', time) AS time,
    s.name AS metric,
    ROUND(AVG(response_time_ms)::numeric, 2) AS value
FROM http_requests hr
JOIN services s ON s.id = hr.service_id
WHERE time > NOW() - INTERVAL '3 hours'
GROUP BY 1, 2
ORDER BY 1;

-- 9c: Error Rate per Service (Time Series Panel)
SELECT
    time_bucket('5 minutes', time) AS time,
    s.name AS metric,
    ROUND(
        (SUM(CASE WHEN status_code >= 500 THEN 1 ELSE 0 END)::numeric / COUNT(*)) * 100,
        2
    ) AS value
FROM http_requests hr
JOIN services s ON s.id = hr.service_id
WHERE time > NOW() - INTERVAL '3 hours'
GROUP BY 1, 2
ORDER BY 1;

-- 9d: CPU Usage per Service (Time Series Panel)
SELECT
    time_bucket('5 minutes', time) AS time,
    s.name AS metric,
    ROUND(AVG(cpu_percent)::numeric, 1) AS value
FROM system_metrics sm
JOIN services s ON s.id = sm.service_id
WHERE time > NOW() - INTERVAL '3 hours'
GROUP BY 1, 2
ORDER BY 1;

-- 9e: Memory Usage per Service (Time Series Panel)
SELECT
    time_bucket('5 minutes', time) AS time,
    s.name AS metric,
    ROUND(AVG(memory_used_mb)::numeric, 0) AS value
FROM system_metrics sm
JOIN services s ON s.id = sm.service_id
WHERE time > NOW() - INTERVAL '3 hours'
GROUP BY 1, 2
ORDER BY 1;

-- 9f: Error Count by Level (Bar Chart / Stat Panel)
SELECT
    error_level,
    COUNT(*) AS count
FROM error_logs
WHERE time > NOW() - INTERVAL '24 hours'
GROUP BY error_level
ORDER BY count DESC;

-- 9g: Top Error Messages (Table Panel)
SELECT
    s.name AS service_name,
    error_level,
    error_message,
    COUNT(*) AS occurrences,
    MAX(time) AS last_seen
FROM error_logs el
JOIN services s ON s.id = el.service_id
WHERE time > NOW() - INTERVAL '24 hours'
GROUP BY s.name, error_level, error_message
ORDER BY occurrences DESC
LIMIT 15;


-- ============================================================
-- Exercise 10: Create New Continuous Aggregate
-- สร้าง daily error summary
-- ============================================================
-- สร้าง continuous aggregate ใหม่เพื่อสรุป errors รายวัน

CREATE MATERIALIZED VIEW daily_error_summary
WITH (timescaledb.continuous) AS
SELECT
    time_bucket('1 day', time) AS day,
    service_id,
    error_level,
    COUNT(*) AS error_count
FROM error_logs
GROUP BY day, service_id, error_level
WITH NO DATA;

-- เพิ่ม refresh policy
SELECT add_continuous_aggregate_policy('daily_error_summary',
    start_offset => INTERVAL '3 days',
    end_offset => INTERVAL '1 hour',
    schedule_interval => INTERVAL '1 day');

-- Refresh ข้อมูล
CALL refresh_continuous_aggregate('daily_error_summary', NULL, NULL);

-- ทดสอบ query
SELECT
    day,
    s.name AS service_name,
    error_level,
    error_count
FROM daily_error_summary des
JOIN services s ON s.id = des.service_id
ORDER BY day DESC, s.name, error_level;
