-- =============================================================================
-- Lab 05: แบบฝึกหัด Advanced Queries
-- =============================================================================
-- คำแนะนำ: ให้เขียน SQL query ตามโจทย์แต่ละข้อ
-- ลองเขียนเองก่อนดูคำตอบ แล้วรันใน pgAdmin เพื่อตรวจสอบผลลัพธ์
--
-- หัวข้อที่ครอบคลุม:
--   - Subqueries (Scalar, Column, Table, Correlated)
--   - Common Table Expressions (CTEs)
--   - Aggregate Functions + GROUP BY + HAVING
--   - Window Functions (ROW_NUMBER, RANK, DENSE_RANK, LAG, LEAD, SUM OVER)
-- =============================================================================


-- =============================================================================
-- แบบฝึกหัดที่ 1: Subquery - สินค้าที่มีราคาสูงกว่าค่าเฉลี่ย
-- (Products with price above average)
-- =============================================================================
-- โจทย์: หาสินค้าทั้งหมดที่มีราคาสูงกว่าราคาเฉลี่ยของสินค้าทุกชิ้น
--        แสดง name, price และราคาเฉลี่ย
--
-- Hint: ใช้ Scalar Subquery ใน WHERE clause
--       SELECT ... FROM products WHERE price > (SELECT AVG(price) FROM ...)
-- =============================================================================

-- เขียนคำตอบด้านล่าง:



-- =============================================================================
-- แบบฝึกหัดที่ 2: Subquery in WHERE - ลูกค้าที่เคยซื้อสินค้าใน category ที่กำหนด
-- (Customers who purchased products from a specific category)
-- =============================================================================
-- โจทย์: หา customers ที่เคยสั่งซื้อสินค้าในหมวด 'อิเล็กทรอนิกส์'
--        แสดง name, email, city
--
-- Hint: ใช้ Subquery แบบ IN
--       SELECT ... FROM customers
--       WHERE id IN (
--           SELECT customer_id FROM orders
--           WHERE id IN (
--               SELECT order_id FROM order_items
--               WHERE product_id IN (
--                   SELECT id FROM products WHERE category_id = ...
--               )
--           )
--       )
--
-- หรือจะใช้ JOIN แทนก็ได้ ลองเขียนทั้ง 2 แบบเปรียบเทียบกัน!
-- =============================================================================

-- เขียนคำตอบด้านล่าง (แบบ Subquery):



-- เขียนคำตอบด้านล่าง (แบบ JOIN):



-- =============================================================================
-- แบบฝึกหัดที่ 3: Correlated Subquery - สินค้าที่แพงที่สุดในแต่ละ category
-- (Most expensive product in each category)
-- =============================================================================
-- โจทย์: หาสินค้าที่มีราคาสูงที่สุดในแต่ละ category
--        แสดง category name, product name, price
--
-- Hint: ใช้ Correlated Subquery ใน WHERE
--       SELECT ... FROM products p
--       WHERE p.price = (
--           SELECT MAX(price) FROM products
--           WHERE category_id = p.category_id
--       )
--
-- Correlated Subquery คือ subquery ที่อ้างอิงกลับไปยัง outer query
-- จะทำงานซ้ำสำหรับแต่ละแถวของ outer query
-- =============================================================================

-- เขียนคำตอบด้านล่าง:



-- =============================================================================
-- แบบฝึกหัดที่ 4: CTE - สรุปยอดขายรายเดือน
-- (Monthly sales summary using CTE)
-- =============================================================================
-- โจทย์: สร้าง CTE สำหรับสรุปยอดขายรายเดือน
--        แสดง ปี, เดือน, จำนวน orders, ยอดขายรวม
--        เรียงตามปีและเดือน
--
-- Hint: ใช้ WITH clause สร้าง CTE
--       WITH monthly_sales AS (
--           SELECT
--               EXTRACT(YEAR FROM o.order_date) AS year,
--               EXTRACT(MONTH FROM o.order_date) AS month,
--               ...
--           FROM orders o
--           JOIN order_items oi ON ...
--           GROUP BY ...
--       )
--       SELECT * FROM monthly_sales ORDER BY ...
--
-- CTE ช่วยให้ query อ่านง่ายขึ้น โดยแยกส่วนย่อยออกมาตั้งชื่อได้
-- =============================================================================

-- เขียนคำตอบด้านล่าง:



-- =============================================================================
-- แบบฝึกหัดที่ 5: Recursive CTE (Optional Advanced)
-- (Recursive CTE for generating series)
-- =============================================================================
-- โจทย์: ใช้ Recursive CTE สร้างรายงานเดือน ม.ค. 2024 - มี.ค. 2025
--        แม้เดือนไหนไม่มียอดขาย ก็ให้แสดงเป็น 0
--
-- Hint: ใช้ Recursive CTE สร้างชุดเดือน แล้ว LEFT JOIN กับยอดขาย
--       WITH RECURSIVE months AS (
--           SELECT DATE '2024-01-01' AS month_start
--           UNION ALL
--           SELECT month_start + INTERVAL '1 month'
--           FROM months
--           WHERE month_start < DATE '2025-03-01'
--       ),
--       monthly_sales AS (
--           ...
--       )
--       SELECT ... FROM months LEFT JOIN monthly_sales ON ...
--
-- Recursive CTE มี 2 ส่วน:
--   1. Base case (anchor member) - จุดเริ่มต้น
--   2. Recursive case - ทำซ้ำจนเงื่อนไขหยุด
-- =============================================================================

-- เขียนคำตอบด้านล่าง:



-- =============================================================================
-- แบบฝึกหัดที่ 6: Aggregate + GROUP BY + HAVING
-- หา customers ที่มียอดสั่งซื้อรวมมากกว่า 10,000 บาท
-- (Customers with total spending above 10,000 Baht)
-- =============================================================================
-- โจทย์: หา customers ที่มียอดสั่งซื้อรวมทั้งหมดมากกว่า 10,000 บาท
--        แสดง customer name, จำนวน orders, ยอดรวม
--        เรียงจากยอดรวมมากไปน้อย
--
-- Hint: ใช้ JOIN ระหว่าง customers, orders, order_items
--       แล้วใช้ GROUP BY + HAVING
--       SELECT c.name, COUNT(DISTINCT o.id), SUM(oi.quantity * oi.unit_price)
--       FROM customers c
--       JOIN orders o ON ...
--       JOIN order_items oi ON ...
--       GROUP BY c.id, c.name
--       HAVING SUM(...) > 10000
--       ORDER BY ...
--
-- HAVING ใช้กรองผลลัพธ์หลัง GROUP BY (ต่างจาก WHERE ที่กรองก่อน GROUP)
-- =============================================================================

-- เขียนคำตอบด้านล่าง:



-- =============================================================================
-- แบบฝึกหัดที่ 7: Window Function ROW_NUMBER
-- จัดอันดับสินค้าขายดีในแต่ละ category
-- (Rank best-selling products within each category)
-- =============================================================================
-- โจทย์: จัดอันดับสินค้าขายดี (ตามจำนวนที่ขายได้) ในแต่ละ category
--        แสดง category, product, total_sold, rank
--        แสดงเฉพาะอันดับ 1-3 ของแต่ละ category
--
-- Hint: ใช้ ROW_NUMBER() OVER (PARTITION BY ... ORDER BY ...)
--       WITH ranked_products AS (
--           SELECT
--               c.name AS category,
--               p.name AS product,
--               SUM(oi.quantity) AS total_sold,
--               ROW_NUMBER() OVER (
--                   PARTITION BY c.id
--                   ORDER BY SUM(oi.quantity) DESC
--               ) AS rank
--           FROM ...
--       )
--       SELECT * FROM ranked_products WHERE rank <= 3
--
-- ROW_NUMBER() ให้เลขลำดับไม่ซ้ำกัน (1, 2, 3, ...)
-- PARTITION BY แบ่งกลุ่มสำหรับการจัดอันดับ
-- =============================================================================

-- เขียนคำตอบด้านล่าง:



-- =============================================================================
-- แบบฝึกหัดที่ 8: Window Function RANK / DENSE_RANK
-- จัดอันดับ customers ตามยอดซื้อ
-- (Rank customers by total spending)
-- =============================================================================
-- โจทย์: จัดอันดับ customers ตามยอดซื้อรวม
--        แสดง customer name, total_spent, rank, dense_rank
--        เปรียบเทียบผลของ RANK() vs DENSE_RANK()
--
-- Hint: SELECT
--           c.name,
--           SUM(oi.quantity * oi.unit_price) AS total_spent,
--           RANK() OVER (ORDER BY SUM(oi.quantity * oi.unit_price) DESC) AS rank,
--           DENSE_RANK() OVER (ORDER BY SUM(oi.quantity * oi.unit_price) DESC) AS dense_rank
--       FROM ...
--       GROUP BY c.id, c.name
--
-- RANK() ข้ามลำดับเมื่อมีค่าเท่ากัน (1, 2, 2, 4)
-- DENSE_RANK() ไม่ข้ามลำดับ (1, 2, 2, 3)
-- =============================================================================

-- เขียนคำตอบด้านล่าง:



-- =============================================================================
-- แบบฝึกหัดที่ 9: Window Function LAG / LEAD
-- เปรียบเทียบยอดขายเดือนนี้กับเดือนก่อน
-- (Compare monthly sales with previous month)
-- =============================================================================
-- โจทย์: แสดงยอดขายรายเดือน พร้อมเปรียบเทียบกับเดือนก่อนหน้า
--        แสดง ปี-เดือน, ยอดขาย, ยอดขายเดือนก่อน, ส่วนต่าง, % เปลี่ยนแปลง
--
-- Hint: ใช้ CTE สรุปยอดรายเดือนก่อน แล้วใช้ LAG()
--       WITH monthly_sales AS (
--           SELECT
--               TO_CHAR(o.order_date, 'YYYY-MM') AS month,
--               SUM(oi.quantity * oi.unit_price) AS total_sales
--           FROM orders o
--           JOIN order_items oi ON ...
--           GROUP BY TO_CHAR(o.order_date, 'YYYY-MM')
--       )
--       SELECT
--           month,
--           total_sales,
--           LAG(total_sales) OVER (ORDER BY month) AS prev_month_sales,
--           total_sales - LAG(total_sales) OVER (ORDER BY month) AS diff,
--           ROUND(
--               (total_sales - LAG(total_sales) OVER (ORDER BY month))
--               / LAG(total_sales) OVER (ORDER BY month) * 100, 2
--           ) AS pct_change
--       FROM monthly_sales
--
-- LAG(value, offset) ดึงค่าจากแถวก่อนหน้า
-- LEAD(value, offset) ดึงค่าจากแถวถัดไป
-- =============================================================================

-- เขียนคำตอบด้านล่าง:



-- =============================================================================
-- แบบฝึกหัดที่ 10: Window Function SUM() OVER - Running Total
-- Running total ของยอดขาย
-- (Cumulative sales running total)
-- =============================================================================
-- โจทย์: แสดง running total (ยอดสะสม) ของยอดขายรายเดือน
--        แสดง ปี-เดือน, ยอดขายเดือนนั้น, ยอดสะสม
--
-- Hint: ใช้ SUM() OVER (ORDER BY ...) เพื่อสร้าง running total
--       WITH monthly_sales AS (
--           SELECT
--               TO_CHAR(o.order_date, 'YYYY-MM') AS month,
--               SUM(oi.quantity * oi.unit_price) AS total_sales
--           FROM orders o
--           JOIN order_items oi ON ...
--           GROUP BY TO_CHAR(o.order_date, 'YYYY-MM')
--       )
--       SELECT
--           month,
--           total_sales,
--           SUM(total_sales) OVER (ORDER BY month) AS running_total
--       FROM monthly_sales
--
-- SUM() OVER (ORDER BY ...) จะรวมค่าสะสมตามลำดับที่กำหนด
-- ถ้าไม่ระบุ ROWS/RANGE จะใช้ RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
-- =============================================================================

-- เขียนคำตอบด้านล่าง:



-- =============================================================================
-- สรุป: เปรียบเทียบ Window Functions
-- =============================================================================
--
-- | Function        | ใช้ทำอะไร                              | ตัวอย่าง                    |
-- |-----------------|----------------------------------------|-----------------------------|
-- | ROW_NUMBER()    | ลำดับไม่ซ้ำ                             | 1, 2, 3, 4, 5               |
-- | RANK()          | ลำดับ ข้ามเมื่อซ้ำ                       | 1, 2, 2, 4, 5               |
-- | DENSE_RANK()    | ลำดับ ไม่ข้ามเมื่อซ้ำ                    | 1, 2, 2, 3, 4               |
-- | LAG(col, n)     | ดูค่าย้อนหลัง n แถว                     | ยอดเดือนก่อน                 |
-- | LEAD(col, n)    | ดูค่าล่วงหน้า n แถว                     | ยอดเดือนถัดไป                |
-- | SUM() OVER      | ยอดรวมสะสม                             | running total               |
-- | AVG() OVER      | ค่าเฉลี่ยเลื่อน                         | moving average              |
-- | COUNT() OVER    | นับสะสม                                | running count               |
--
-- =============================================================================
