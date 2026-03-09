-- ============================================================
-- Lab 17: Choosing the Right Database
-- PostgreSQL Seed Data - Transactional Data
-- ============================================================

-- ========== Users (8 users) ==========
INSERT INTO users (username, email, password_hash) VALUES
('somchai',    'somchai@email.com',    '$2b$10$abc123hashedpassword001'),
('somying',    'somying@email.com',    '$2b$10$abc123hashedpassword002'),
('prasit',     'prasit@email.com',     '$2b$10$abc123hashedpassword003'),
('naree',      'naree@email.com',      '$2b$10$abc123hashedpassword004'),
('wichai',     'wichai@email.com',     '$2b$10$abc123hashedpassword005'),
('kanchana',   'kanchana@email.com',   '$2b$10$abc123hashedpassword006'),
('thanawat',   'thanawat@email.com',   '$2b$10$abc123hashedpassword007'),
('ploy',       'ploy@email.com',       '$2b$10$abc123hashedpassword008');

-- ========== Orders (15 orders) ==========
INSERT INTO orders (user_id, total_amount, status, shipping_address, payment_method, created_at, updated_at) VALUES
(1, 85800.00,  'completed',  '123 ถ.สุขุมวิท กรุงเทพฯ 10110',              'credit_card',      '2025-01-15 10:30:00', '2025-01-17 14:00:00'),
(1, 2500.00,   'completed',  '123 ถ.สุขุมวิท กรุงเทพฯ 10110',              'bank_transfer',    '2025-02-01 09:15:00', '2025-02-03 11:00:00'),
(2, 34900.00,  'completed',  '456 ถ.เพชรบุรี กรุงเทพฯ 10400',              'credit_card',      '2025-02-10 14:20:00', '2025-02-12 16:00:00'),
(2, 4580.00,   'shipped',    '456 ถ.เพชรบุรี กรุงเทพฯ 10400',              'promptpay',        '2025-03-01 11:45:00', '2025-03-02 09:00:00'),
(3, 52900.00,  'completed',  '789 ถ.นิมมานเหมินท์ เชียงใหม่ 50200',         'credit_card',      '2025-03-05 16:00:00', '2025-03-08 10:00:00'),
(3, 1890.00,   'completed',  '789 ถ.นิมมานเหมินท์ เชียงใหม่ 50200',         'promptpay',        '2025-03-10 08:30:00', '2025-03-12 14:00:00'),
(4, 6980.00,   'processing', '321 ถ.มิตรภาพ ขอนแก่น 40000',                'credit_card',      '2025-03-15 13:00:00', '2025-03-15 13:00:00'),
(4, 42900.00,  'pending',    '321 ถ.มิตรภาพ ขอนแก่น 40000',                'bank_transfer',    '2025-03-18 17:30:00', '2025-03-18 17:30:00'),
(5, 3290.00,   'completed',  '654 ถ.ราชดำเนิน กรุงเทพฯ 10200',             'promptpay',        '2025-01-20 10:00:00', '2025-01-22 15:00:00'),
(5, 15900.00,  'shipped',    '654 ถ.ราชดำเนิน กรุงเทพฯ 10200',             'credit_card',      '2025-02-14 12:30:00', '2025-02-15 09:00:00'),
(6, 8970.00,   'completed',  '987 ถ.เจริญกรุง กรุงเทพฯ 10500',             'bank_transfer',    '2025-02-20 15:45:00', '2025-02-23 10:00:00'),
(6, 1290.00,   'cancelled',  '987 ถ.เจริญกรุง กรุงเทพฯ 10500',             'promptpay',        '2025-03-01 09:00:00', '2025-03-01 10:30:00'),
(7, 76800.00,  'completed',  '147 ถ.พหลโยธิน กรุงเทพฯ 10900',              'credit_card',      '2025-01-25 14:15:00', '2025-01-28 11:00:00'),
(7, 5380.00,   'processing', '147 ถ.พหลโยธิน กรุงเทพฯ 10900',              'promptpay',        '2025-03-20 16:00:00', '2025-03-20 16:00:00'),
(8, 24900.00,  'shipped',    '258 ถ.ศรีนครินทร์ กรุงเทพฯ 10250',            'credit_card',      '2025-03-12 11:00:00', '2025-03-14 08:00:00');

-- ========== Order Items (30 items) ==========
-- Order 1: iPhone 15 Pro x2
INSERT INTO order_items (order_id, mongo_product_id, product_name, quantity, unit_price) VALUES
(1, 'prod_001', 'iPhone 15 Pro', 2, 42900.00);

-- Order 2: Book
INSERT INTO order_items (order_id, mongo_product_id, product_name, quantity, unit_price) VALUES
(2, 'prod_008', 'Clean Code', 1, 1250.00),
(2, 'prod_009', 'Design Patterns', 1, 1250.00);

-- Order 3: Samsung Galaxy S24
INSERT INTO order_items (order_id, mongo_product_id, product_name, quantity, unit_price) VALUES
(3, 'prod_002', 'Samsung Galaxy S24 Ultra', 1, 34900.00);

-- Order 4: Fashion items
INSERT INTO order_items (order_id, mongo_product_id, product_name, quantity, unit_price) VALUES
(4, 'prod_005', 'เสื้อยืด Uniqlo Cotton', 2, 590.00),
(4, 'prod_006', 'กางเกงยีนส์ Levi\'s 501', 1, 3400.00);

-- Order 5: MacBook Air
INSERT INTO order_items (order_id, mongo_product_id, product_name, quantity, unit_price) VALUES
(5, 'prod_003', 'MacBook Air M3', 1, 42900.00),
(5, 'prod_010', 'หมอนยางพารา', 2, 5000.00);

-- Order 6: Fashion
INSERT INTO order_items (order_id, mongo_product_id, product_name, quantity, unit_price) VALUES
(6, 'prod_006', 'กางเกงยีนส์ Levi\'s 501', 1, 1890.00);

-- Order 7: Home items
INSERT INTO order_items (order_id, mongo_product_id, product_name, quantity, unit_price) VALUES
(7, 'prod_010', 'หมอนยางพารา', 1, 2990.00),
(7, 'prod_007', 'รองเท้าวิ่ง Nike Air Max', 1, 3990.00);

-- Order 8: iPhone (pending)
INSERT INTO order_items (order_id, mongo_product_id, product_name, quantity, unit_price) VALUES
(8, 'prod_001', 'iPhone 15 Pro', 1, 42900.00);

-- Order 9: Books
INSERT INTO order_items (order_id, mongo_product_id, product_name, quantity, unit_price) VALUES
(9, 'prod_008', 'Clean Code', 1, 1250.00),
(9, 'prod_009', 'Design Patterns', 1, 1250.00),
(9, 'prod_005', 'เสื้อยืด Uniqlo Cotton', 1, 790.00);

-- Order 10: Headphones
INSERT INTO order_items (order_id, mongo_product_id, product_name, quantity, unit_price) VALUES
(10, 'prod_004', 'Sony WH-1000XM5', 1, 12900.00),
(10, 'prod_010', 'หมอนยางพารา', 1, 3000.00);

-- Order 11: Multiple items
INSERT INTO order_items (order_id, mongo_product_id, product_name, quantity, unit_price) VALUES
(11, 'prod_005', 'เสื้อยืด Uniqlo Cotton', 3, 790.00),
(11, 'prod_007', 'รองเท้าวิ่ง Nike Air Max', 1, 4990.00),
(11, 'prod_008', 'Clean Code', 1, 1250.00);

-- Order 12: Cancelled order
INSERT INTO order_items (order_id, mongo_product_id, product_name, quantity, unit_price) VALUES
(12, 'prod_009', 'Design Patterns', 1, 1290.00);

-- Order 13: Big order
INSERT INTO order_items (order_id, mongo_product_id, product_name, quantity, unit_price) VALUES
(13, 'prod_001', 'iPhone 15 Pro', 1, 42900.00),
(13, 'prod_002', 'Samsung Galaxy S24 Ultra', 1, 34900.00);

-- Order 14: Processing
INSERT INTO order_items (order_id, mongo_product_id, product_name, quantity, unit_price) VALUES
(14, 'prod_005', 'เสื้อยืด Uniqlo Cotton', 2, 790.00),
(14, 'prod_006', 'กางเกงยีนส์ Levi\'s 501', 1, 3800.00);

-- Order 15: Laptop
INSERT INTO order_items (order_id, mongo_product_id, product_name, quantity, unit_price) VALUES
(15, 'prod_003', 'MacBook Air M3', 1, 24900.00);

-- ========== Payments (12 payments) ==========
INSERT INTO payments (order_id, amount, method, status, transaction_ref, paid_at, created_at) VALUES
(1,  85800.00,  'credit_card',    'completed', 'TXN-2025-001', '2025-01-15 10:35:00', '2025-01-15 10:30:00'),
(2,  2500.00,   'bank_transfer',  'completed', 'TXN-2025-002', '2025-02-01 14:00:00', '2025-02-01 09:15:00'),
(3,  34900.00,  'credit_card',    'completed', 'TXN-2025-003', '2025-02-10 14:25:00', '2025-02-10 14:20:00'),
(4,  4580.00,   'promptpay',      'completed', 'TXN-2025-004', '2025-03-01 11:50:00', '2025-03-01 11:45:00'),
(5,  52900.00,  'credit_card',    'completed', 'TXN-2025-005', '2025-03-05 16:05:00', '2025-03-05 16:00:00'),
(6,  1890.00,   'promptpay',      'completed', 'TXN-2025-006', '2025-03-10 08:35:00', '2025-03-10 08:30:00'),
(7,  6980.00,   'credit_card',    'pending',   NULL,            NULL,                  '2025-03-15 13:00:00'),
(9,  3290.00,   'promptpay',      'completed', 'TXN-2025-009', '2025-01-20 10:05:00', '2025-01-20 10:00:00'),
(10, 15900.00,  'credit_card',    'completed', 'TXN-2025-010', '2025-02-14 12:35:00', '2025-02-14 12:30:00'),
(11, 8970.00,   'bank_transfer',  'completed', 'TXN-2025-011', '2025-02-20 15:50:00', '2025-02-20 15:45:00'),
(13, 76800.00,  'credit_card',    'completed', 'TXN-2025-013', '2025-01-25 14:20:00', '2025-01-25 14:15:00'),
(15, 24900.00,  'credit_card',    'completed', 'TXN-2025-015', '2025-03-12 11:05:00', '2025-03-12 11:00:00');
