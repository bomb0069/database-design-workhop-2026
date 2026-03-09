-- ============================================================
-- Lab 13: Introduction to Time Series Database (TimescaleDB)
-- แบบฝึกหัด (Exercises)
-- ============================================================

-- 1. ดูข้อมูลล่าสุดของแต่ละ sensor
-- (Latest reading for each sensor)
-- SELECT DISTINCT ON (sensor_id) ...


-- 2. time_bucket: ค่าเฉลี่ยอุณหภูมิรายชั่วโมง (TimescaleDB function)
-- (Hourly average temperature)
-- SELECT time_bucket('1 hour', time) AS hour, AVG(value) ...


-- 3. time_bucket: ค่าเฉลี่ยรายวัน
-- (Daily average)
-- SELECT time_bucket('1 day', time) AS day, ...


-- 4. หาค่า min, max, avg ของแต่ละ sensor ใน 24 ชั่วโมงล่าสุด
-- (Find min, max, avg for each sensor in the last 24 hours)


-- 5. Downsampling: สรุปข้อมูลรายชั่วโมง (first, last, min, max, avg)
-- (Hourly summary with first, last, min, max, avg)
-- SELECT time_bucket('1 hour', time) AS hour,
--   first(value, time), last(value, time), min(value), max(value), avg(value)


-- 6. หาช่วงเวลาที่อุณหภูมิห้อง server สูงผิดปกติ (> 25°C)
-- (Find time periods where server room temperature is abnormally high)


-- 7. เปรียบเทียบการใช้ไฟฟ้า weekday vs weekend
-- (Compare power usage: weekday vs weekend)


-- 8. Moving average (window function): ค่าเฉลี่ยเคลื่อนที่ 1 ชั่วโมง
-- (1-hour moving average using window functions)


-- 9. ดูขนาดของ hypertable
-- (Check hypertable size)
-- SELECT hypertable_size('sensor_readings');
-- SELECT * FROM chunks_detailed_size('sensor_readings');


-- 10. สร้าง continuous aggregate (materialized view อัตโนมัติ)
-- (Create a continuous aggregate - automatic materialized view)
-- CREATE MATERIALIZED VIEW hourly_avg
-- WITH (timescaledb.continuous) AS
-- SELECT time_bucket('1 hour', time) AS hour, sensor_id, AVG(value) as avg_value
-- FROM sensor_readings
-- GROUP BY hour, sensor_id;
