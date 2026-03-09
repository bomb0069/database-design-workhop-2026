# Lab 13: Introduction to Time Series Database (TimescaleDB)

## Time Series Data คืออะไร? (What is Time Series Data?)

**Time Series Data** คือข้อมูลที่ถูกบันทึกตามลำดับเวลา (data recorded sequentially over time) โดยแต่ละ data point จะมี **timestamp** กำกับเสมอ

ลักษณะสำคัญของ Time Series Data:

- **Append-only**: ข้อมูลจะถูกเขียนเพิ่ม (INSERT) เป็นหลัก แทบไม่มีการ UPDATE หรือ DELETE
- **Time-ordered**: ข้อมูลเรียงตามเวลาเสมอ
- **High volume**: ปริมาณข้อมูลมหาศาล (ล้านถึงพันล้าน rows)
- **Recent data is more valuable**: ข้อมูลล่าสุดมักถูก query บ่อยกว่าข้อมูลเก่า

## Use Cases ที่พบบ่อย

| Use Case | ตัวอย่าง |
|---|---|
| **IoT / Sensor Monitoring** | อุณหภูมิ, ความชื้น, แรงดันไฟฟ้า |
| **Infrastructure Monitoring** | CPU usage, memory, network traffic |
| **Financial Data** | ราคาหุ้น, อัตราแลกเปลี่ยน, crypto prices |
| **Application Logs** | Request logs, error rates, response times |
| **Business Metrics** | ยอดขายรายชั่วโมง, จำนวนผู้ใช้ online |

## ทำไมต้อง TimescaleDB? (Why TimescaleDB?)

**TimescaleDB** คือ PostgreSQL extension ที่ออกแบบมาเพื่อจัดการ time-series data โดยเฉพาะ

### PostgreSQL ปกติ vs TimescaleDB

| Feature | PostgreSQL ปกติ | TimescaleDB |
|---|---|---|
| INSERT performance (high volume) | ช้าลงเมื่อข้อมูลเยอะ | คงที่ (consistent) |
| Query ข้อมูลช่วงเวลา | ต้อง scan ทั้ง table | scan เฉพาะ chunk ที่เกี่ยวข้อง |
| `time_bucket()` function | ไม่มี (ต้องใช้ `date_trunc`) | มี built-in รองรับ interval ยืดหยุ่น |
| `first()` / `last()` | ไม่มี | มี built-in |
| Continuous Aggregates | ไม่มี | มี (auto-refresh materialized views) |
| Data Retention Policy | ต้องเขียนเอง | มี built-in (`drop_chunks`) |
| Compression | ไม่มี native | มี columnar compression (ประหยัด 90%+) |
| SQL Compatibility | 100% | 100% (เป็น extension ของ PostgreSQL) |

### ข้อดีหลักของ TimescaleDB

1. **ใช้ SQL เดิมได้เลย** -- ไม่ต้องเรียนภาษาใหม่
2. **Hypertable** แบ่งข้อมูลอัตโนมัติ -- ไม่ต้อง partition เอง
3. **Performance ดีขึ้น 10-100x** สำหรับ time-series queries
4. **ใช้ร่วมกับ tools ของ PostgreSQL ได้ทั้งหมด** (pg_dump, psql, ORMs, Grafana)

## Key Concepts

### 1. Hypertable

Hypertable คือ table พิเศษของ TimescaleDB ที่ดูเหมือน table ธรรมดา แต่ภายในถูกแบ่งเป็น **chunks** ตามช่วงเวลาอัตโนมัติ

```
sensor_readings (hypertable)
├── chunk_1: 2026-03-01 to 2026-03-02
├── chunk_2: 2026-03-02 to 2026-03-03
├── chunk_3: 2026-03-03 to 2026-03-04
└── ...
```

สร้าง hypertable ด้วย:

```sql
SELECT create_hypertable('sensor_readings', 'time');
```

### 2. Chunks

Chunk คือ partition ย่อยของ hypertable โดย TimescaleDB จะ:

- สร้าง chunk ใหม่อัตโนมัติเมื่อข้อมูลอยู่นอกช่วงเวลาของ chunk ที่มีอยู่
- Query เฉพาะ chunk ที่ตรงกับ WHERE clause (chunk exclusion)
- สามารถ compress หรือ drop chunk เก่าได้

### 3. `time_bucket()` Function

`time_bucket()` คือ function สำคัญที่สุดของ TimescaleDB ใช้สำหรับ aggregate ข้อมูลตามช่วงเวลา:

```sql
-- ค่าเฉลี่ยรายชั่วโมง
SELECT time_bucket('1 hour', time) AS hour,
       sensor_id,
       AVG(value) AS avg_value
FROM sensor_readings
GROUP BY hour, sensor_id
ORDER BY hour DESC;

-- ค่าเฉลี่ยราย 15 นาที
SELECT time_bucket('15 minutes', time) AS period,
       sensor_id,
       AVG(value) AS avg_value
FROM sensor_readings
GROUP BY period, sensor_id;
```

## ปริมาณข้อมูลใน Lab นี้ (Data Volume)

Lab นี้สร้างข้อมูลจำลองจาก 8 sensors, ทุก 5 นาที, เป็นเวลา 7 วัน:

```
1 sensor:  7 days x 24 hours x 12 readings/hour = 2,016 rows
8 sensors: 2,016 x 8 = ~16,000+ rows
```

ในระบบจริง ข้อมูลอาจมีขนาด:

```
1,000 sensors x 1 reading/sec x 1 day = 86,400,000 rows/day
1,000 sensors x 1 reading/sec x 1 year = 31,536,000,000 rows/year
```

นี่คือเหตุผลที่ time-series data ต้องการ database ที่ออกแบบมาเฉพาะ!

## เริ่มต้นใช้งาน (Getting Started)

### 1. เปิด Services

```bash
docker compose up -d
```

### 2. เชื่อมต่อ TimescaleDB

```bash
docker exec -it lab13-timescaledb psql -U workshop -d workshop
```

### 3. ตรวจสอบข้อมูล

```sql
-- ดู sensors ทั้งหมด
SELECT * FROM sensors;

-- นับจำนวน readings
SELECT COUNT(*) FROM sensor_readings;

-- ดูข้อมูลล่าสุด
SELECT * FROM sensor_readings ORDER BY time DESC LIMIT 10;
```

### 4. ทำแบบฝึกหัด

เปิดไฟล์ `exercises/01-exercise.sql` และลองเขียน query ตาม hints ที่ให้ไว้

## การเชื่อมต่อ Grafana

Grafana เป็นเครื่องมือ visualization ที่นิยมใช้คู่กับ time-series database

### ขั้นตอนการตั้งค่า

1. เปิด Grafana ที่ http://localhost:3000
2. Login ด้วย username: `admin`, password: `admin`
3. ไปที่ **Connections** > **Data Sources** > **Add data source**
4. เลือก **PostgreSQL**
5. ตั้งค่าดังนี้:

| Setting | Value |
|---|---|
| Host URL | `timescaledb:5432` |
| Database name | `workshop` |
| Username | `workshop` |
| Password | `workshop` |
| TLS/SSL Mode | `disable` |

6. กด **Save & Test** -- ควรขึ้น "Database Connection OK"
7. ไปที่ **Dashboards** > **New** > **New Dashboard** > **Add visualization**
8. เลือก data source ที่เพิ่งสร้าง แล้วเขียน query เช่น:

```sql
SELECT
  time AS "time",
  value
FROM sensor_readings
WHERE sensor_id = 1
  AND $__timeFilter(time)
ORDER BY time
```

## ปิด Services (Cleanup)

```bash
docker compose down

# ลบข้อมูลทั้งหมด (delete all data)
docker compose down -v
```
