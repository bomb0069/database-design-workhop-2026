-- ============================================================
-- Lab 17: Choosing the Right Database
-- Exercise 1: PostgreSQL - Transactional Data
-- ============================================================
-- PostgreSQL ใช้สำหรับข้อมูลที่ต้องการ:
--   - ACID compliance (ความถูกต้องของธุรกรรม)
--   - Relationships (ความสัมพันธ์ระหว่างตาราง)
--   - Financial accuracy (ความแม่นยำทางการเงิน)
--   - Complex queries (คำสั่งซับซ้อน)
-- ============================================================

-- เชื่อมต่อ: psql -h localhost -U workshop -d workshop

-- =====================================================
-- Exercise 1.1: ดูคำสั่งซื้อของผู้ใช้แต่ละคน พร้อมยอดรวม
-- User orders with running totals
-- =====================================================

-- TODO: เขียน query แสดง username, จำนวนคำสั่งซื้อ, ยอดรวมทั้งหมด
-- เรียงจากยอดรวมมากไปน้อย

SELECT
    u.username,
    u.email,
    COUNT(o.id) AS total_orders,
    SUM(o.total_amount) AS total_spent,
    ROUND(AVG(o.total_amount), 2) AS avg_order_value
FROM users u
LEFT JOIN orders o ON u.id = o.user_id
GROUP BY u.id, u.username, u.email
ORDER BY total_spent DESC;


-- =====================================================
-- Exercise 1.2: รายงานรายได้รายเดือน
-- Monthly revenue report
-- =====================================================

-- TODO: เขียน query แสดงรายได้รายเดือน (เฉพาะ completed orders)
-- แสดง: เดือน, จำนวน orders, รายได้รวม

SELECT
    TO_CHAR(o.created_at, 'YYYY-MM') AS month,
    COUNT(o.id) AS order_count,
    SUM(o.total_amount) AS revenue,
    ROUND(AVG(o.total_amount), 2) AS avg_order_value
FROM orders o
WHERE o.status = 'completed'
GROUP BY TO_CHAR(o.created_at, 'YYYY-MM')
ORDER BY month;


-- =====================================================
-- Exercise 1.3: ตรวจสอบการชำระเงิน (Payment Reconciliation)
-- Find orders with payment mismatches
-- =====================================================

-- TODO: เขียน query หา orders ที่ยอดสั่งซื้อไม่ตรงกับยอดชำระ
-- หรือ orders ที่ยังไม่มี payment

SELECT
    o.id AS order_id,
    o.total_amount AS order_total,
    COALESCE(p.amount, 0) AS paid_amount,
    o.total_amount - COALESCE(p.amount, 0) AS difference,
    o.status AS order_status,
    COALESCE(p.status, 'NO PAYMENT') AS payment_status
FROM orders o
LEFT JOIN payments p ON o.id = p.order_id
WHERE p.id IS NULL
   OR o.total_amount != p.amount
   OR p.status != 'completed'
ORDER BY difference DESC;


-- =====================================================
-- Exercise 1.4: ติดตามสถานะคำสั่งซื้อ
-- Order status tracking / pipeline
-- =====================================================

-- TODO: เขียน query แสดงจำนวน orders ในแต่ละสถานะ
-- พร้อมเปอร์เซ็นต์

SELECT
    status,
    COUNT(*) AS order_count,
    SUM(total_amount) AS total_value,
    ROUND(
        100.0 * COUNT(*) / SUM(COUNT(*)) OVER (),
        1
    ) AS percentage
FROM orders
GROUP BY status
ORDER BY order_count DESC;


-- =====================================================
-- Exercise 1.5: สินค้าขายดี (จาก order_items)
-- Top selling products (by quantity and revenue)
-- =====================================================

-- TODO: เขียน query หาสินค้าที่ขายได้มากที่สุด
-- นับจาก order_items (เฉพาะ orders ที่ไม่ถูก cancelled)

SELECT
    oi.mongo_product_id,
    oi.product_name,
    SUM(oi.quantity) AS total_quantity,
    SUM(oi.quantity * oi.unit_price) AS total_revenue,
    COUNT(DISTINCT oi.order_id) AS order_count
FROM order_items oi
JOIN orders o ON oi.order_id = o.id
WHERE o.status != 'cancelled'
GROUP BY oi.mongo_product_id, oi.product_name
ORDER BY total_revenue DESC;


-- =====================================================
-- คำถามชวนคิด (Think About It)
-- =====================================================
-- ทำไมข้อมูลเหล่านี้ถึงอยู่ใน PostgreSQL?
--
-- 1. ACID Compliance:
--    - เมื่อลูกค้าสั่งซื้อ ต้องมั่นใจว่า order + payment
--      ถูกบันทึกพร้อมกัน (Atomicity)
--    - ยอดเงินต้องถูกต้องเสมอ (Consistency)
--    - หลายคนสั่งพร้อมกันต้องไม่ขัดแย้ง (Isolation)
--    - ข้อมูลต้องไม่หายแม้ระบบล่ม (Durability)
--
-- 2. Referential Integrity:
--    - order ต้องมี user (FOREIGN KEY)
--    - order_item ต้องมี order
--    - payment ต้องมี order
--    - ลบ order -> ลบ order_items ตามไปด้วย (CASCADE)
--
-- 3. Complex Queries:
--    - JOIN หลายตาราง, GROUP BY, aggregate functions
--    - Window functions, subqueries
--    - รายงานทางการเงินที่ซับซ้อน
--
-- 4. Data Integrity:
--    - CHECK constraints (quantity > 0)
--    - UNIQUE constraints (username, email)
--    - NOT NULL constraints
--    - DECIMAL type สำหรับเงิน (ไม่ใช่ float)
