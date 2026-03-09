-- ============================================================
-- Lab 14: Time Series Monitoring System - Seed Data
-- ============================================================
-- สร้างข้อมูลจำลองสำหรับระบบ monitoring 3 วันย้อนหลัง
-- ใช้ generate_series + random() สร้างข้อมูลที่สมจริง
-- ============================================================

-- ============================================================
-- 1. Insert Services - บริการที่ถูก monitor
-- ============================================================
INSERT INTO services (name, service_type, description) VALUES
    ('api-gateway',     'gateway',  'API Gateway - จุดเข้าหลักของระบบ รับ requests ทั้งหมดแล้วกระจายไปยัง services'),
    ('user-service',    'backend',  'User Service - จัดการข้อมูลผู้ใช้ การลงทะเบียน และการยืนยันตัวตน'),
    ('order-service',   'backend',  'Order Service - จัดการคำสั่งซื้อ ตะกร้าสินค้า และประวัติการสั่งซื้อ'),
    ('payment-service', 'backend',  'Payment Service - ประมวลผลการชำระเงิน และจัดการ transactions');

-- ============================================================
-- 2. HTTP Request Metrics
-- ============================================================
-- สร้างข้อมูล 3 วัน: peak hours (9-18) ทุก 10 วินาที, off-peak ทุก 30 วินาที
-- ~50,000+ rows

-- Helper: สร้าง endpoints ตาม service
-- api-gateway: /api/users, /api/orders, /api/products, /api/payments
-- user-service: /users, /users/login, /users/register, /users/profile
-- order-service: /orders, /orders/cart, /orders/history, /orders/checkout
-- payment-service: /payments, /payments/process, /payments/refund, /payments/verify

INSERT INTO http_requests (time, service_id, method, endpoint, status_code, response_time_ms, request_size_bytes, response_size_bytes)
SELECT
    ts AS time,
    svc.id AS service_id,
    -- เลือก HTTP method แบบ weighted: GET มากสุด, POST รองลงมา
    (ARRAY['GET','GET','GET','GET','GET','POST','POST','PUT','DELETE'])[floor(random()*9+1)::int] AS method,
    -- เลือก endpoint ตาม service
    CASE svc.id
        WHEN 1 THEN (ARRAY['/api/users','/api/orders','/api/products','/api/payments','/api/health'])[floor(random()*5+1)::int]
        WHEN 2 THEN (ARRAY['/users','/users/login','/users/register','/users/profile','/users/settings'])[floor(random()*5+1)::int]
        WHEN 3 THEN (ARRAY['/orders','/orders/cart','/orders/history','/orders/checkout','/orders/status'])[floor(random()*5+1)::int]
        WHEN 4 THEN (ARRAY['/payments','/payments/process','/payments/refund','/payments/verify','/payments/status'])[floor(random()*5+1)::int]
    END AS endpoint,
    -- Status codes: 85% = 200, 5% = 201, 4% = 400, 3% = 404, 3% = 500
    CASE
        WHEN r < 0.85 THEN 200
        WHEN r < 0.90 THEN 201
        WHEN r < 0.94 THEN 400
        WHEN r < 0.97 THEN 404
        ELSE 500
    END AS status_code,
    -- Response time: ปกติ 50-200ms, peak hours ช้ากว่าเล็กน้อย
    -- บาง request spike ไปถึง 2000ms+
    CASE
        WHEN random() < 0.03 THEN 1500 + random() * 3500  -- 3% spike (1500-5000ms)
        WHEN random() < 0.10 THEN 200 + random() * 500    -- 10% slow (200-700ms)
        WHEN EXTRACT(HOUR FROM ts) BETWEEN 9 AND 18
            THEN 60 + random() * 180                       -- peak: 60-240ms
        ELSE 30 + random() * 120                           -- off-peak: 30-150ms
    END AS response_time_ms,
    -- Request/Response sizes
    (100 + random() * 2000)::int AS request_size_bytes,
    (200 + random() * 10000)::int AS response_size_bytes
FROM
    -- สร้าง time series: peak hours ทุก 10 วินาที, off-peak ทุก 30 วินาที
    (
        -- Peak hours (09:00-18:00): ทุก 10 วินาที
        SELECT ts FROM generate_series(
            NOW() - INTERVAL '3 days',
            NOW(),
            INTERVAL '10 seconds'
        ) AS ts
        WHERE EXTRACT(HOUR FROM ts) BETWEEN 9 AND 18

        UNION ALL

        -- Off-peak hours: ทุก 30 วินาที
        SELECT ts FROM generate_series(
            NOW() - INTERVAL '3 days',
            NOW(),
            INTERVAL '30 seconds'
        ) AS ts
        WHERE EXTRACT(HOUR FROM ts) NOT BETWEEN 9 AND 18
    ) AS time_points,
    -- Cross join กับ services (แต่ละ service จะได้ข้อมูล)
    services svc,
    -- สร้างตัวแปร random สำหรับ status code
    LATERAL (SELECT random() AS r) AS rand_val
-- สุ่มให้ไม่ใช่ทุก service มี request ทุก timestamp (ลด ~40%)
WHERE random() > 0.4;

-- ============================================================
-- 3. System Metrics
-- ============================================================
-- ทุก 1 นาที สำหรับ 3 วัน = ~4,320 rows per service = ~17,280 total

INSERT INTO system_metrics (time, service_id, cpu_percent, memory_used_mb, memory_total_mb, disk_used_percent, network_in_bytes, network_out_bytes)
SELECT
    ts AS time,
    svc.id AS service_id,
    -- CPU: business hours 20-80%, off hours 10-30%
    -- เพิ่ม noise ด้วย random
    CASE
        WHEN EXTRACT(HOUR FROM ts) BETWEEN 9 AND 18 THEN
            LEAST(95, GREATEST(15, 35 + random() * 45 +
                -- Spike pattern: CPU สูงขึ้นช่วง 11-13 (lunch rush) และ 15-17
                CASE
                    WHEN EXTRACT(HOUR FROM ts) BETWEEN 11 AND 13 THEN 15
                    WHEN EXTRACT(HOUR FROM ts) BETWEEN 15 AND 17 THEN 10
                    ELSE 0
                END +
                -- Service-specific patterns
                CASE svc.id
                    WHEN 1 THEN 5   -- gateway ใช้ CPU สูงกว่า
                    WHEN 4 THEN 8   -- payment ใช้ CPU สูงเพราะ encryption
                    ELSE 0
                END
            ))
        ELSE
            LEAST(40, GREATEST(5, 12 + random() * 18))
    END AS cpu_percent,
    -- Memory: ค่อยๆ เพิ่มขึ้นตามเวลา (simulate memory leak เล็กน้อย)
    CASE svc.id
        WHEN 1 THEN 512 + random() * 200 + EXTRACT(EPOCH FROM (ts - (NOW() - INTERVAL '3 days'))) / 3600 * 2
        WHEN 2 THEN 384 + random() * 150 + EXTRACT(EPOCH FROM (ts - (NOW() - INTERVAL '3 days'))) / 3600 * 1.5
        WHEN 3 THEN 448 + random() * 180 + EXTRACT(EPOCH FROM (ts - (NOW() - INTERVAL '3 days'))) / 3600 * 3
        WHEN 4 THEN 640 + random() * 250 + EXTRACT(EPOCH FROM (ts - (NOW() - INTERVAL '3 days'))) / 3600 * 1
    END AS memory_used_mb,
    -- Memory total ตาม service
    CASE svc.id
        WHEN 1 THEN 2048
        WHEN 2 THEN 1024
        WHEN 3 THEN 2048
        WHEN 4 THEN 2048
    END::double precision AS memory_total_mb,
    -- Disk usage: ค่อยๆ เพิ่ม
    45 + random() * 5 + EXTRACT(EPOCH FROM (ts - (NOW() - INTERVAL '3 days'))) / 86400 * 2 AS disk_used_percent,
    -- Network I/O
    CASE
        WHEN EXTRACT(HOUR FROM ts) BETWEEN 9 AND 18 THEN
            (50000 + random() * 500000)::bigint
        ELSE
            (10000 + random() * 100000)::bigint
    END AS network_in_bytes,
    CASE
        WHEN EXTRACT(HOUR FROM ts) BETWEEN 9 AND 18 THEN
            (100000 + random() * 1000000)::bigint
        ELSE
            (20000 + random() * 200000)::bigint
    END AS network_out_bytes
FROM
    generate_series(
        NOW() - INTERVAL '3 days',
        NOW(),
        INTERVAL '1 minute'
    ) AS ts,
    services svc;

-- ============================================================
-- 4. Error Logs
-- ============================================================
-- สร้าง errors กระจายตลอด 3 วัน, มากขึ้นช่วง peak hours
-- ~2,000-3,000 error entries

INSERT INTO error_logs (time, service_id, error_level, error_message, stack_trace, user_id)
SELECT
    ts + (random() * INTERVAL '1 minute') AS time,
    svc.id AS service_id,
    -- Error level distribution: 60% WARNING, 30% ERROR, 10% CRITICAL
    CASE
        WHEN random() < 0.60 THEN 'WARNING'
        WHEN random() < 0.90 THEN 'ERROR'
        ELSE 'CRITICAL'
    END AS error_level,
    -- Error messages ตาม service
    CASE svc.id
        WHEN 1 THEN (ARRAY[
            'Connection timeout to upstream service',
            'Rate limit exceeded for client IP',
            'Invalid authentication token',
            'SSL certificate verification failed',
            'Request payload too large',
            'Circuit breaker opened for downstream service',
            'DNS resolution failed',
            'WebSocket connection dropped'
        ])[floor(random()*8+1)::int]
        WHEN 2 THEN (ARRAY[
            'Failed to validate user credentials',
            'Database connection pool exhausted',
            'Email delivery failed',
            'User session expired unexpectedly',
            'Password hash computation timeout',
            'OAuth provider unreachable',
            'Duplicate registration attempt blocked',
            'Profile image upload failed'
        ])[floor(random()*8+1)::int]
        WHEN 3 THEN (ARRAY[
            'Inventory check failed - service unavailable',
            'Order total calculation mismatch',
            'Failed to reserve stock for order',
            'Cart synchronization conflict',
            'Shipping rate API timeout',
            'Order state transition invalid',
            'Discount code validation error',
            'Insufficient stock for requested quantity'
        ])[floor(random()*8+1)::int]
        WHEN 4 THEN (ARRAY[
            'Payment gateway timeout',
            'Card verification failed',
            'Insufficient funds - transaction declined',
            'Fraud detection flag raised',
            'Refund processing error',
            'Currency conversion API unavailable',
            'Payment reconciliation mismatch',
            'PCI compliance check failed'
        ])[floor(random()*8+1)::int]
    END AS error_message,
    -- Stack trace (มีแค่บาง error)
    CASE WHEN random() < 0.4 THEN
        'at ' ||
        CASE svc.id
            WHEN 1 THEN 'GatewayHandler'
            WHEN 2 THEN 'UserController'
            WHEN 3 THEN 'OrderProcessor'
            WHEN 4 THEN 'PaymentEngine'
        END ||
        '.process(line:' || floor(random()*500+10)::int || ')' ||
        E'\n  at ServiceRouter.handle(line:' || floor(random()*200+10)::int || ')' ||
        E'\n  at RequestPipeline.execute(line:' || floor(random()*300+10)::int || ')'
    ELSE NULL
    END AS stack_trace,
    -- User ID (มีแค่บาง error ที่เกี่ยวกับ user)
    CASE WHEN random() < 0.6 THEN
        'user-' || floor(random()*10000+1)::int
    ELSE NULL
    END AS user_id
FROM
    (
        -- Peak hours: error ทุก 2 นาที
        SELECT ts FROM generate_series(
            NOW() - INTERVAL '3 days',
            NOW(),
            INTERVAL '2 minutes'
        ) AS ts
        WHERE EXTRACT(HOUR FROM ts) BETWEEN 9 AND 18
        AND random() < 0.15  -- ~15% chance per slot

        UNION ALL

        -- Off-peak: error ทุก 5 นาที
        SELECT ts FROM generate_series(
            NOW() - INTERVAL '3 days',
            NOW(),
            INTERVAL '5 minutes'
        ) AS ts
        WHERE EXTRACT(HOUR FROM ts) NOT BETWEEN 9 AND 18
        AND random() < 0.08  -- ~8% chance per slot
    ) AS error_times,
    services svc
WHERE random() < 0.5;  -- ไม่ใช่ทุก service จะมี error ทุก timestamp

-- ============================================================
-- 5. Refresh Continuous Aggregates
-- ============================================================
-- บังคับ refresh เพื่อให้มีข้อมูลใน materialized views

CALL refresh_continuous_aggregate('hourly_request_stats', NULL, NULL);
CALL refresh_continuous_aggregate('hourly_system_stats', NULL, NULL);

-- ============================================================
-- 6. Verify Data Counts
-- ============================================================
DO $$
DECLARE
    http_count BIGINT;
    sys_count BIGINT;
    err_count BIGINT;
BEGIN
    SELECT COUNT(*) INTO http_count FROM http_requests;
    SELECT COUNT(*) INTO sys_count FROM system_metrics;
    SELECT COUNT(*) INTO err_count FROM error_logs;

    RAISE NOTICE '========================================';
    RAISE NOTICE 'Seed Data Summary:';
    RAISE NOTICE '  HTTP Requests : % rows', http_count;
    RAISE NOTICE '  System Metrics: % rows', sys_count;
    RAISE NOTICE '  Error Logs    : % rows', err_count;
    RAISE NOTICE '========================================';
END $$;
