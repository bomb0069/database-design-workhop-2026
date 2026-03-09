-- =============================================================================
-- Lab 06: Indexing & Performance - แบบฝึกหัด (Exercises)
-- =============================================================================
-- คำแนะนำ: รัน query ทีละข้อใน pgAdmin Query Tool
-- สังเกตผลลัพธ์ของ EXPLAIN ANALYZE เพื่อเปรียบเทียบประสิทธิภาพก่อนและหลังสร้าง Index
-- =============================================================================


-- =============================================================================
-- แบบฝึกหัดที่ 0: ตรวจสอบจำนวนข้อมูล
-- เริ่มจากดูว่าเรามีข้อมูลกี่แถวในแต่ละตาราง
-- =============================================================================

SELECT 'products' AS table_name, COUNT(*) AS row_count FROM products
UNION ALL
SELECT 'orders', COUNT(*) FROM orders;


-- =============================================================================
-- แบบฝึกหัดที่ 1: EXPLAIN ANALYZE - ค้นหาแบบไม่มี Index
-- =============================================================================
-- โจทย์: รัน EXPLAIN ANALYZE เพื่อดู query plan ของการค้นหาสินค้าตาม category
--        สังเกตว่า PostgreSQL ใช้ "Seq Scan" (Sequential Scan) ซึ่งอ่านทุกแถว
--        และดูเวลาที่ใช้ (Execution Time)
-- =============================================================================

-- รัน query นี้แล้วสังเกตผลลัพธ์:
EXPLAIN ANALYZE
SELECT * FROM products WHERE category = 'Electronics';

-- คำถาม:
-- 1. PostgreSQL ใช้วิธีไหนในการค้นหา? (Seq Scan หรือ Index Scan?)
-- 2. Execution Time เป็นเท่าไร?
-- 3. มีกี่ rows ที่ถูกส่งกลับ?


-- =============================================================================
-- แบบฝึกหัดที่ 2: สร้าง B-tree Index บน category
-- =============================================================================
-- โจทย์: สร้าง Index ประเภท B-tree บนคอลัมน์ category ของตาราง products
-- Hint: ใช้ CREATE INDEX ... ON ... (column)
-- =============================================================================

-- เขียนคำตอบด้านล่าง:



-- =============================================================================
-- แบบฝึกหัดที่ 3: EXPLAIN ANALYZE - ค้นหาแบบมี Index
-- =============================================================================
-- โจทย์: รัน EXPLAIN ANALYZE เดิมอีกครั้ง แล้วเปรียบเทียบกับแบบฝึกหัดที่ 1
--        สังเกตว่าตอนนี้ PostgreSQL ใช้ "Index Scan" หรือ "Bitmap Index Scan"
--        และเวลาลดลงอย่างมาก!
-- =============================================================================

EXPLAIN ANALYZE
SELECT * FROM products WHERE category = 'Electronics';

-- คำถาม:
-- 1. วิธีค้นหาเปลี่ยนจาก Seq Scan เป็นอะไร?
-- 2. Execution Time ลดลงกี่เท่า?
-- 3. ทำไม Index ถึงช่วยให้เร็วขึ้น?


-- =============================================================================
-- แบบฝึกหัดที่ 4: สร้าง Composite Index (ดัชนีหลายคอลัมน์)
-- =============================================================================
-- โจทย์: สร้าง Composite Index บนตาราง orders สำหรับคอลัมน์ order_date และ status
--        Composite Index ช่วยเมื่อ query ใช้หลายคอลัมน์ในเงื่อนไข WHERE
-- Hint: CREATE INDEX ... ON orders(order_date, status)
-- =============================================================================

-- ก่อนสร้าง Index - ลองรันดูก่อน:
EXPLAIN ANALYZE
SELECT * FROM orders
WHERE order_date > CURRENT_TIMESTAMP - interval '30 days'
  AND status = 'pending';

-- เขียน CREATE INDEX ด้านล่าง:



-- หลังสร้าง Index - รันอีกครั้งเปรียบเทียบ:
EXPLAIN ANALYZE
SELECT * FROM orders
WHERE order_date > CURRENT_TIMESTAMP - interval '30 days'
  AND status = 'pending';

-- คำถาม:
-- 1. Composite Index ช่วยในกรณีนี้อย่างไร?
-- 2. ถ้า query ใช้แค่ status อย่างเดียว (ไม่มี order_date) Index นี้จะช่วยไหม? ทำไม?


-- =============================================================================
-- แบบฝึกหัดที่ 5: EXPLAIN ANALYZE กับ Composite Index
-- =============================================================================
-- โจทย์: ทดสอบว่า Composite Index ช่วยเมื่อ query ใช้แค่คอลัมน์แรก (order_date)
--        เทียบกับเมื่อใช้แค่คอลัมน์ที่สอง (status)
-- =============================================================================

-- 5.1 ค้นหาด้วย order_date อย่างเดียว (คอลัมน์แรกของ Composite Index):
EXPLAIN ANALYZE
SELECT * FROM orders
WHERE order_date > CURRENT_TIMESTAMP - interval '7 days';

-- 5.2 ค้นหาด้วย status อย่างเดียว (คอลัมน์ที่สองของ Composite Index):
EXPLAIN ANALYZE
SELECT * FROM orders
WHERE status = 'cancelled';

-- คำถาม:
-- 1. Query 5.1 ใช้ Index ไหม?
-- 2. Query 5.2 ใช้ Index ไหม? ทำไม?
-- 3. ลำดับคอลัมน์ใน Composite Index สำคัญอย่างไร?


-- =============================================================================
-- แบบฝึกหัดที่ 6: สร้าง GIN Index สำหรับ Array
-- =============================================================================
-- โจทย์: สร้าง GIN (Generalized Inverted Index) บนคอลัมน์ tags
--        GIN Index เหมาะกับข้อมูลประเภท array, jsonb, full-text search
-- Hint: CREATE INDEX ... ON products USING GIN(tags)
-- =============================================================================

-- ก่อนสร้าง GIN Index:
EXPLAIN ANALYZE
SELECT * FROM products WHERE tags @> ARRAY['sale'];

-- เขียน CREATE INDEX ด้านล่าง:



-- หลังสร้าง GIN Index:
EXPLAIN ANALYZE
SELECT * FROM products WHERE tags @> ARRAY['sale'];

-- คำถาม:
-- 1. GIN Index ต่างจาก B-tree Index อย่างไร?
-- 2. เมื่อไรควรใช้ GIN แทน B-tree?


-- =============================================================================
-- แบบฝึกหัดที่ 7: ค้นหาด้วย GIN Index
-- =============================================================================
-- โจทย์: ค้นหาสินค้าที่มี tag 'sale' และ 'featured' พร้อมกัน
-- Hint: ใช้ @> operator สำหรับ array contains
-- =============================================================================

-- เขียนคำตอบด้านล่าง:



-- =============================================================================
-- แบบฝึกหัดที่ 8: เปรียบเทียบประสิทธิภาพ - ก่อน/หลัง Index
-- =============================================================================
-- โจทย์: สร้าง Index บน customer_email ของตาราง orders
--        แล้วเปรียบเทียบประสิทธิภาพการค้นหา
-- =============================================================================

-- 8.1 ก่อนสร้าง Index - ค้นหาคำสั่งซื้อของลูกค้า:
EXPLAIN ANALYZE
SELECT * FROM orders WHERE customer_email = 'customer42@example.com';

-- 8.2 สร้าง Index:

-- เขียน CREATE INDEX ด้านล่าง:



-- 8.3 หลังสร้าง Index - ค้นหาอีกครั้ง:
EXPLAIN ANALYZE
SELECT * FROM orders WHERE customer_email = 'customer42@example.com';

-- 8.4 ค้นหาด้วย LIKE (pattern matching):
EXPLAIN ANALYZE
SELECT * FROM orders WHERE customer_email LIKE 'customer1%';

-- คำถาม:
-- 1. B-tree Index ช่วยกับ LIKE ... '%' ตอนท้ายไหม?
-- 2. ถ้าเป็น LIKE '%customer%' (wildcard ข้างหน้า) Index จะช่วยไหม? ทำไม?


-- =============================================================================
-- แบบฝึกหัดที่ 9: ตรวจสอบขนาดของ Index
-- =============================================================================
-- โจทย์: ดูขนาดของ Index ที่สร้างขึ้น
--        Index ใช้พื้นที่เก็บข้อมูลเพิ่มเติม - นี่คือ trade-off ที่ต้องคำนึงถึง
-- =============================================================================

-- 9.1 ดูขนาดของ Index แต่ละตัว:
SELECT
    indexname,
    pg_size_pretty(pg_relation_size(indexname::regclass)) AS index_size
FROM pg_indexes
WHERE schemaname = 'public'
ORDER BY pg_relation_size(indexname::regclass) DESC;

-- 9.2 ดูขนาดตารางเทียบกับ Index:
SELECT
    pg_size_pretty(pg_relation_size('products')) AS products_table_size,
    pg_size_pretty(pg_indexes_size('products')) AS products_indexes_size,
    pg_size_pretty(pg_relation_size('orders')) AS orders_table_size,
    pg_size_pretty(pg_indexes_size('orders')) AS orders_indexes_size;

-- คำถาม:
-- 1. Index ใดมีขนาดใหญ่ที่สุด?
-- 2. ขนาด Index รวมเทียบกับขนาดตารางเป็นอย่างไร?


-- =============================================================================
-- แบบฝึกหัดที่ 10: แสดงรายการ Index ทั้งหมด
-- =============================================================================
-- โจทย์: ดู Index ทั้งหมดในฐานข้อมูล
-- =============================================================================

-- 10.1 ดู Index ทั้งหมดในตาราง products:
SELECT
    indexname,
    indexdef
FROM pg_indexes
WHERE tablename = 'products'
ORDER BY indexname;

-- 10.2 ดู Index ทั้งหมดในตาราง orders:
SELECT
    indexname,
    indexdef
FROM pg_indexes
WHERE tablename = 'orders'
ORDER BY indexname;

-- 10.3 ดูสถิติการใช้งาน Index:
SELECT
    schemaname,
    relname AS table_name,
    indexrelname AS index_name,
    idx_scan AS times_index_used,
    idx_tup_read AS tuples_read,
    idx_tup_fetch AS tuples_fetched
FROM pg_stat_user_indexes
WHERE schemaname = 'public'
ORDER BY idx_scan DESC;


-- =============================================================================
-- แบบฝึกหัดที่ 11: ลบ Index และดูการเปลี่ยนแปลง
-- =============================================================================
-- โจทย์: ลบ Index บน category แล้วรัน EXPLAIN ANALYZE อีกครั้ง
--        เพื่อยืนยันว่า performance กลับไปเป็นเหมือนเดิม (Seq Scan)
-- =============================================================================

-- 11.1 ลบ Index:
DROP INDEX idx_products_category;

-- 11.2 รัน EXPLAIN ANALYZE อีกครั้ง:
EXPLAIN ANALYZE
SELECT * FROM products WHERE category = 'Electronics';

-- คำถาม:
-- 1. Query plan กลับไปเป็น Seq Scan ไหม?
-- 2. Execution Time เพิ่มขึ้นเท่าไร?
-- 3. จากการทดลองทั้งหมด เมื่อไรควรสร้าง Index และเมื่อไรไม่ควร?


-- =============================================================================
-- แบบฝึกหัดเสริม: ทดสอบผลกระทบของ Index ต่อ INSERT Performance
-- =============================================================================
-- โจทย์: เปรียบเทียบความเร็วในการ INSERT ข้อมูลก่อนและหลังมี Index
--        เพื่อเข้าใจ trade-off ระหว่าง read performance vs write performance
-- =============================================================================

-- สร้าง Index กลับมา:
CREATE INDEX idx_products_category ON products(category);
CREATE INDEX idx_products_brand ON products(brand);
CREATE INDEX idx_products_price ON products(price);

-- INSERT ข้อมูลเพิ่ม 10,000 แถว (ตอนมี Index):
EXPLAIN ANALYZE
INSERT INTO products (name, description, price, category, brand, sku, tags, is_active)
SELECT
    'Bulk Product ' || i,
    'Bulk inserted product ' || i,
    (random() * 9990 + 10)::DECIMAL(10,2),
    (ARRAY['Electronics', 'Clothing', 'Food', 'Books', 'Sports',
           'Home', 'Beauty', 'Toys', 'Garden', 'Auto'])[floor(random() * 10 + 1)::int],
    (ARRAY['AlphaGear', 'BetaTech', 'CraftCo', 'DeltaPro', 'EcoLife'])[floor(random() * 5 + 1)::int],
    'BULK-' || LPAD(i::text, 6, '0'),
    ARRAY['bulk'],
    true
FROM generate_series(1, 10000) AS i;

-- คำถาม:
-- 1. Execution Time ของ INSERT เป็นเท่าไร?
-- 2. ลองลบ Index ทั้งหมดแล้ว INSERT อีกครั้ง เวลาต่างกันไหม?
-- 3. ในระบบจริง ถ้าต้อง bulk insert ข้อมูลจำนวนมาก ควรทำอย่างไรกับ Index?
