-- Lab 03: Seed Data
-- ข้อมูลตัวอย่างสำหรับทดสอบ many-to-many relationship

-- ============================================================
-- Products (10 รายการ)
-- ============================================================
INSERT INTO products (name, description, price) VALUES
    ('iPhone 15 Pro', 'สมาร์ทโฟน Apple รุ่นล่าสุด', 42900.00),
    ('Samsung Galaxy S24', 'สมาร์ทโฟน Samsung รุ่นเรือธง', 35900.00),
    ('MacBook Air M3', 'โน้ตบุ๊ค Apple ชิป M3', 44900.00),
    ('iPad Pro 12.9"', 'แท็บเล็ต Apple จอใหญ่', 39900.00),
    ('AirPods Pro 2', 'หูฟังไร้สาย Apple', 8990.00),
    ('Sony WH-1000XM5', 'หูฟังครอบหู Sony ตัดเสียงรบกวน', 11990.00),
    ('Nintendo Switch OLED', 'เครื่องเล่นเกมพกพา', 12990.00),
    ('Kindle Paperwhite', 'เครื่องอ่าน e-book', 5490.00),
    ('Logitech MX Master 3S', 'เมาส์ไร้สายระดับพรีเมียม', 3490.00),
    ('Samsung Galaxy Watch 6', 'นาฬิกาอัจฉริยะ Samsung', 9990.00);

-- ============================================================
-- Tags (8 รายการ)
-- ============================================================
INSERT INTO tags (name) VALUES
    ('smartphone'),
    ('apple'),
    ('samsung'),
    ('audio'),
    ('portable'),
    ('premium'),
    ('gaming'),
    ('accessory');

-- ============================================================
-- Product-Tags associations (18 รายการ)
-- ============================================================
INSERT INTO product_tags (product_id, tag_id) VALUES
    -- iPhone 15 Pro: smartphone, apple, premium
    (1, 1), (1, 2), (1, 6),
    -- Samsung Galaxy S24: smartphone, samsung, premium
    (2, 1), (2, 3), (2, 6),
    -- MacBook Air M3: apple, premium, portable
    (3, 2), (3, 6), (3, 5),
    -- iPad Pro: apple, premium, portable
    (4, 2), (4, 6), (4, 5),
    -- AirPods Pro 2: apple, audio, accessory
    (5, 2), (5, 4), (5, 8),
    -- Sony WH-1000XM5: audio, premium
    (6, 4), (6, 6),
    -- Nintendo Switch OLED: gaming, portable
    (7, 7), (7, 5),
    -- Kindle Paperwhite: portable
    (8, 5),
    -- Logitech MX Master 3S: accessory, premium
    (9, 8), (9, 6),
    -- Samsung Galaxy Watch 6: samsung, accessory, portable
    (10, 3), (10, 8), (10, 5);

-- ============================================================
-- Customers (5 รายการ)
-- ============================================================
INSERT INTO customers (name, email) VALUES
    ('สมชาย ใจดี', 'somchai@email.com'),
    ('สมหญิง รักเรียน', 'somying@email.com'),
    ('ประยุทธ์ มั่นคง', 'prayuth@email.com'),
    ('มานี รักดี', 'manee@email.com'),
    ('วิชัย สุขสันต์', 'wichai@email.com');

-- ============================================================
-- Orders (8 รายการ)
-- ============================================================
INSERT INTO orders (customer_id, status) VALUES
    (1, 'delivered'),
    (1, 'shipped'),
    (2, 'confirmed'),
    (2, 'delivered'),
    (3, 'pending'),
    (3, 'cancelled'),
    (4, 'shipped'),
    (5, 'confirmed');

-- ============================================================
-- Order Items (22 รายการ)
-- ============================================================
INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
    -- Order 1 (สมชาย - delivered): iPhone + AirPods + เคส
    (1, 1, 1, 42900.00),
    (1, 5, 1, 8990.00),
    (1, 9, 1, 3490.00),

    -- Order 2 (สมชาย - shipped): MacBook Air
    (2, 3, 1, 44900.00),

    -- Order 3 (สมหญิง - confirmed): Samsung Galaxy S24 + Galaxy Watch
    (3, 2, 1, 35900.00),
    (3, 10, 1, 9990.00),

    -- Order 4 (สมหญิง - delivered): iPad Pro + AirPods + Kindle
    (4, 4, 1, 39900.00),
    (4, 5, 1, 8990.00),
    (4, 8, 2, 5490.00),

    -- Order 5 (ประยุทธ์ - pending): iPhone + Sony หูฟัง + Logitech Mouse
    (5, 1, 1, 42900.00),
    (5, 6, 2, 11990.00),
    (5, 9, 1, 3490.00),

    -- Order 6 (ประยุทธ์ - cancelled): Nintendo Switch
    (6, 7, 1, 12990.00),

    -- Order 7 (มานี - shipped): MacBook + iPad + AirPods
    (7, 3, 1, 44900.00),
    (7, 4, 1, 39900.00),
    (7, 5, 2, 8990.00),

    -- Order 8 (วิชัย - confirmed): Samsung Galaxy S24 + Sony หูฟัง + Nintendo Switch + Kindle
    (8, 2, 1, 35900.00),
    (8, 6, 1, 11990.00),
    (8, 7, 1, 12990.00),
    (8, 8, 1, 5490.00),
    (8, 9, 2, 3490.00),
    (8, 10, 1, 9990.00);
