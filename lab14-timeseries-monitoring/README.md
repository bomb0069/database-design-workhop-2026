# Lab 14: Time Series Monitoring System

ระบบ Monitoring สำหรับติดตาม performance ของ microservices โดยใช้ TimescaleDB (Time Series Database) และ Grafana (Visualization)

## สิ่งที่จะได้เรียนรู้

- การออกแบบ schema สำหรับ time-series data
- การใช้ TimescaleDB extension บน PostgreSQL
- Hypertables: ตารางที่ partition ตามเวลาอัตโนมัติ
- Continuous Aggregates: คำนวณสถิติล่วงหน้า
- Retention Policies: ลบข้อมูลเก่าอัตโนมัติ
- Compression: บีบอัดข้อมูลเพื่อประหยัดพื้นที่
- การสร้าง Grafana Dashboard สำหรับ monitoring

## สถาปัตยกรรมระบบ (Architecture)

```
┌──────────────┐     ┌──────────────┐     ┌──────────────┐     ┌──────────────┐
│ api-gateway  │     │ user-service │     │order-service │     │payment-svc   │
│   Service    │     │   Service    │     │   Service    │     │   Service    │
└──────┬───────┘     └──────┬───────┘     └──────┬───────┘     └──────┬───────┘
       │                    │                    │                    │
       └────────────────────┴────────────────────┴────────────────────┘
                                    │
                            Metrics Collection
                                    │
                            ┌───────▼───────┐
                            │  TimescaleDB  │
                            │   (Storage)   │
                            │               │
                            │ ┌───────────┐ │
                            │ │Hypertables│ │
                            │ └───────────┘ │
                            │ ┌───────────┐ │
                            │ │Continuous │ │
                            │ │Aggregates │ │
                            │ └───────────┘ │
                            └───────┬───────┘
                                    │
                            ┌───────▼───────┐
                            │    Grafana    │
                            │ (Dashboard)  │
                            └───────────────┘
```

## Key Concepts

### Hypertable

Hypertable คือตารางพิเศษของ TimescaleDB ที่แบ่งข้อมูลออกเป็น chunks ตามช่วงเวลาอัตโนมัติ ทำให้:
- **Insert** เร็วขึ้น: เขียนแค่ chunk ล่าสุด
- **Query** เร็วขึ้น: อ่านแค่ chunks ที่อยู่ในช่วงเวลาที่ต้องการ
- **Delete** เร็วขึ้น: drop ทั้ง chunk แทนการ delete ทีละ row

```sql
-- สร้าง hypertable จากตารางปกติ
CREATE TABLE http_requests (
    time TIMESTAMPTZ NOT NULL,
    ...
);
SELECT create_hypertable('http_requests', 'time');
```

### Metrics ที่สำคัญ

| Metric | คำอธิบาย | ค่าที่ดี |
|--------|----------|---------|
| **Request Rate** | จำนวน requests ต่อวินาที/นาที | ขึ้นอยู่กับระบบ |
| **Response Time** | เวลาที่ใช้ในการตอบกลับ | < 200ms |
| **P95 Response Time** | 95th percentile ของ response time | < 500ms |
| **P99 Response Time** | 99th percentile ของ response time | < 1000ms |
| **Error Rate** | สัดส่วน 5xx errors ต่อ requests ทั้งหมด | < 1% |
| **CPU Usage** | การใช้ CPU ของ service | < 70% |
| **Memory Usage** | การใช้ Memory ของ service | < 80% |

### Continuous Aggregates

Continuous Aggregates คือ materialized views ที่ TimescaleDB จะ refresh ให้อัตโนมัติตาม schedule:

```sql
-- สร้าง continuous aggregate
CREATE MATERIALIZED VIEW hourly_request_stats
WITH (timescaledb.continuous) AS
SELECT
    time_bucket('1 hour', time) AS hour,
    service_id,
    COUNT(*) AS request_count,
    AVG(response_time_ms) AS avg_response_time
FROM http_requests
GROUP BY hour, service_id
WITH NO DATA;

-- ตั้ง refresh policy
SELECT add_continuous_aggregate_policy('hourly_request_stats',
    start_offset => INTERVAL '3 hours',
    end_offset   => INTERVAL '1 hour',
    schedule_interval => INTERVAL '1 hour');
```

ข้อดีคือ query จาก continuous aggregate เร็วกว่า raw query มาก เพราะข้อมูลถูกคำนวณไว้ล่วงหน้า

### Retention Policies

กำหนดให้ลบข้อมูลเก่าอัตโนมัติ เพื่อไม่ให้ database โตเกินไป:

```sql
-- ลบ http_requests ที่เก่ากว่า 30 วัน
SELECT add_retention_policy('http_requests', INTERVAL '30 days');

-- ลบ error_logs ที่เก่ากว่า 90 วัน (errors ควรเก็บนานกว่า)
SELECT add_retention_policy('error_logs', INTERVAL '90 days');
```

### Compression

บีบอัดข้อมูลเก่าเพื่อประหยัดพื้นที่ (ลดได้ 90%+):

```sql
ALTER TABLE http_requests SET (
    timescaledb.compress,
    timescaledb.compress_segmentby = 'service_id',
    timescaledb.compress_orderby = 'time DESC'
);

SELECT add_compression_policy('http_requests', INTERVAL '1 day');
```

## เริ่มต้นใช้งาน (Getting Started)

### 1. เริ่ม Services

```bash
docker compose up -d
```

รอสักครู่ให้ TimescaleDB สร้าง schema และ seed data (อาจใช้เวลา 1-2 นาที)

### 2. ตรวจสอบว่าข้อมูลพร้อมใช้งาน

```bash
docker compose exec timescaledb psql -U workshop -d workshop -c "
SELECT
    'http_requests' AS table_name, COUNT(*) AS row_count FROM http_requests
UNION ALL
SELECT
    'system_metrics', COUNT(*) FROM system_metrics
UNION ALL
SELECT
    'error_logs', COUNT(*) FROM error_logs;
"
```

ควรเห็น http_requests ~50,000+ rows, system_metrics ~15,000+ rows

### 3. เชื่อมต่อ Database

```bash
docker compose exec timescaledb psql -U workshop -d workshop
```

### 4. ทำแบบฝึกหัด

เปิดไฟล์ `exercises/01-exercise.sql` แล้วรัน query ทีละข้อ

## Grafana Dashboard

### เข้าใช้งาน Grafana

1. เปิดเบราว์เซอร์ไปที่ http://localhost:3000
2. Login: username = `admin`, password = `admin`
3. TimescaleDB datasource ถูกตั้งค่าไว้ให้แล้วอัตโนมัติ

### สร้าง Dashboard

#### Step 1: สร้าง Dashboard ใหม่

1. คลิกเมนู **Dashboards** (ไอคอนสี่เหลี่ยม) ที่แถบด้านซ้าย
2. คลิก **New** > **New Dashboard**
3. คลิก **Add visualization**

#### Step 2: Panel - Request Rate

1. เลือก Data source: **TimescaleDB**
2. เปลี่ยนเป็น **Code** mode (มุมขวาบนของ query editor)
3. ใส่ query:

```sql
SELECT
    time_bucket('1 minute', time) AS time,
    s.name AS metric,
    COUNT(*) AS value
FROM http_requests hr
JOIN services s ON s.id = hr.service_id
WHERE $__timeFilter(time)
GROUP BY 1, 2
ORDER BY 1
```

4. ตั้งชื่อ Panel: **Request Rate per Service**
5. เลือก Panel type: **Time series**
6. คลิก **Apply**

#### Step 3: Panel - Response Time

1. คลิก **Add panel** > **Add visualization**
2. ใส่ query:

```sql
SELECT
    time_bucket('5 minutes', time) AS time,
    s.name AS metric,
    ROUND(AVG(response_time_ms)::numeric, 2) AS value
FROM http_requests hr
JOIN services s ON s.id = hr.service_id
WHERE $__timeFilter(time)
GROUP BY 1, 2
ORDER BY 1
```

3. ตั้งชื่อ: **Avg Response Time (ms)**
4. คลิก **Apply**

#### Step 4: Panel - Error Rate

1. เพิ่ม panel ใหม่ ใส่ query:

```sql
SELECT
    time_bucket('5 minutes', time) AS time,
    s.name AS metric,
    ROUND(
        (SUM(CASE WHEN status_code >= 500 THEN 1 ELSE 0 END)::numeric / COUNT(*)) * 100,
        2
    ) AS value
FROM http_requests hr
JOIN services s ON s.id = hr.service_id
WHERE $__timeFilter(time)
GROUP BY 1, 2
ORDER BY 1
```

2. ตั้งชื่อ: **Error Rate (%)**
3. คลิก **Apply**

#### Step 5: Panel - CPU Usage

1. เพิ่ม panel ใหม่ ใส่ query:

```sql
SELECT
    time_bucket('5 minutes', time) AS time,
    s.name AS metric,
    ROUND(AVG(cpu_percent)::numeric, 1) AS value
FROM system_metrics sm
JOIN services s ON s.id = sm.service_id
WHERE $__timeFilter(time)
GROUP BY 1, 2
ORDER BY 1
```

2. ตั้งชื่อ: **CPU Usage (%)**
3. คลิก **Apply**

#### Step 6: Panel - Memory Usage

1. เพิ่ม panel ใหม่ ใส่ query:

```sql
SELECT
    time_bucket('5 minutes', time) AS time,
    s.name AS metric,
    ROUND(AVG(memory_used_mb)::numeric, 0) AS value
FROM system_metrics sm
JOIN services s ON s.id = sm.service_id
WHERE $__timeFilter(time)
GROUP BY 1, 2
ORDER BY 1
```

2. ตั้งชื่อ: **Memory Usage (MB)**
3. คลิก **Apply**

#### Step 7: Panel - Error Summary (Table)

1. เพิ่ม panel ใหม่ เลือก Panel type: **Table**
2. ใส่ query:

```sql
SELECT
    s.name AS service,
    error_level AS level,
    error_message AS message,
    COUNT(*) AS occurrences,
    MAX(time) AS last_seen
FROM error_logs el
JOIN services s ON s.id = el.service_id
WHERE $__timeFilter(time)
GROUP BY s.name, error_level, error_message
ORDER BY occurrences DESC
LIMIT 15
```

3. ตั้งชื่อ: **Top Error Messages**
4. คลิก **Apply**

#### Step 8: บันทึก Dashboard

1. คลิกไอคอน **Save** (ด้านบนขวา)
2. ตั้งชื่อ: **Service Monitoring Dashboard**
3. คลิก **Save**

## แบบฝึกหัด (Exercises)

| # | หัวข้อ | คำอธิบาย |
|---|--------|----------|
| 1 | Request Rate | จำนวน requests ต่อนาทีของแต่ละ service |
| 2 | Response Time | ค่าเฉลี่ย, P95, P99 response time รายชั่วโมง |
| 3 | Error Rate | สัดส่วน error (5xx) ต่อ total requests |
| 4 | Top Slowest Endpoints | Endpoints ที่ช้าที่สุด |
| 5 | System Metrics Trend | CPU/Memory trend ของแต่ละ service |
| 6 | Alerts | หาช่วงที่ CPU > 70% หรือ response time > 1000ms |
| 7 | Continuous Aggregate vs Raw | เปรียบเทียบ performance |
| 8 | Retention & Compression | ดู retention policies, ทดสอบ compression |
| 9 | Dashboard Queries | เขียน queries สำหรับ Grafana panels |
| 10 | New Continuous Aggregate | สร้าง daily error summary |

## หยุด Services

```bash
docker compose down
```

ลบข้อมูลทั้งหมด (volumes):

```bash
docker compose down -v
```
