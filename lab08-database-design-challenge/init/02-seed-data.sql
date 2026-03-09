-- ============================================================
-- Seed Data สำหรับระบบ E-Commerce
-- ============================================================

-- ============================================================
-- 1. Users (ผู้ใช้ 10 คน: 1 admin, 3 sellers, 6 customers)
-- ============================================================

INSERT INTO users (username, email, password_hash, role, is_active) VALUES
('admin_ton',     'ton@workshop.com',      '$2b$10$hash_admin_ton',      'admin',    true),
('seller_somchai', 'somchai@techshop.com',  '$2b$10$hash_somchai',       'seller',   true),
('seller_nida',    'nida@fashionhub.com',   '$2b$10$hash_nida',          'seller',   true),
('seller_pong',    'pong@homegoods.com',    '$2b$10$hash_pong',          'seller',   true),
('cust_ploy',      'ploy@email.com',        '$2b$10$hash_ploy',          'customer', true),
('cust_bank',      'bank@email.com',        '$2b$10$hash_bank',          'customer', true),
('cust_fern',      'fern@email.com',        '$2b$10$hash_fern',          'customer', true),
('cust_earth',     'earth@email.com',       '$2b$10$hash_earth',         'customer', true),
('cust_mint',      'mint@email.com',        '$2b$10$hash_mint',          'customer', true),
('cust_beam',      'beam@email.com',        '$2b$10$hash_beam',          'customer', false);

-- ============================================================
-- 2. User Profiles (โปรไฟล์ผู้ใช้)
-- ============================================================

INSERT INTO user_profiles (user_id, first_name, last_name, phone, avatar_url) VALUES
(1,  'Ton',     'Admin',     '081-111-1111', 'https://example.com/avatars/ton.jpg'),
(2,  'Somchai', 'Techman',   '082-222-2222', 'https://example.com/avatars/somchai.jpg'),
(3,  'Nida',    'Fashion',   '083-333-3333', 'https://example.com/avatars/nida.jpg'),
(4,  'Pong',    'HomeStyle', '084-444-4444', 'https://example.com/avatars/pong.jpg'),
(5,  'Ploy',    'Srisuk',    '085-555-5555', 'https://example.com/avatars/ploy.jpg'),
(6,  'Bank',    'Chaiyakit', '086-666-6666', 'https://example.com/avatars/bank.jpg'),
(7,  'Fern',    'Wongdee',   '087-777-7777', 'https://example.com/avatars/fern.jpg'),
(8,  'Earth',   'Kitjakarn', '088-888-8888', 'https://example.com/avatars/earth.jpg'),
(9,  'Mint',    'Pimchan',   '089-999-9999', 'https://example.com/avatars/mint.jpg'),
(10, 'Beam',    'Inactive',  '080-000-0000', 'https://example.com/avatars/beam.jpg');

-- ============================================================
-- 3. Addresses (ที่อยู่ 5 รายการ)
-- ============================================================

INSERT INTO addresses (user_id, label, address_line1, address_line2, city, province, postal_code, is_default) VALUES
(5, 'home',   '123 ถ.สุขุมวิท ซอย 22',     'ชั้น 5 ห้อง 501',   'คลองเตย',   'กรุงเทพฯ',    '10110', true),
(5, 'office', '456 ถ.สีลม',                  'อาคาร ABC ชั้น 10', 'บางรัก',     'กรุงเทพฯ',    '10500', false),
(6, 'home',   '789 ถ.เชียงใหม่-ลำพูน',      NULL,                 'เมือง',      'เชียงใหม่',   '50000', true),
(7, 'home',   '321 ถ.มิตรภาพ',              'หมู่บ้าน DEF',       'เมือง',      'ขอนแก่น',     '40000', true),
(8, 'home',   '654 ถ.เพชรเกษม',             NULL,                 'หาดใหญ่',    'สงขลา',      '90110', true);

-- ============================================================
-- 4. Categories (หมวดหมู่สินค้า - แบบ hierarchy)
-- ============================================================

-- Parent categories (หมวดหมู่หลัก)
INSERT INTO categories (name, parent_id, description) VALUES
('Electronics',    NULL, 'อุปกรณ์อิเล็กทรอนิกส์ทุกชนิด'),
('Fashion',        NULL, 'เสื้อผ้า เครื่องแต่งกาย'),
('Home & Living',  NULL, 'ของใช้ในบ้าน เฟอร์นิเจอร์'),
('Books',          NULL, 'หนังสือ สื่อการเรียนรู้');

-- Child categories (หมวดหมู่ย่อย)
INSERT INTO categories (name, parent_id, description) VALUES
('Phones',         1, 'สมาร์ทโฟน มือถือ'),
('Laptops',        1, 'โน้ตบุ๊ก แล็ปท็อป'),
('Accessories',    1, 'อุปกรณ์เสริม หูฟัง เคส'),
('Men Clothing',   2, 'เสื้อผ้าผู้ชาย'),
('Women Clothing', 2, 'เสื้อผ้าผู้หญิง'),
('Kitchen',        3, 'เครื่องครัว อุปกรณ์ทำอาหาร'),
('Furniture',      3, 'เฟอร์นิเจอร์ โต๊ะ เก้าอี้'),
('Programming',    4, 'หนังสือโปรแกรมมิ่ง');

-- ============================================================
-- 5. Products (สินค้า 20 รายการ)
-- ============================================================

INSERT INTO products (name, description, price, compare_at_price, category_id, seller_id, sku, stock_quantity, is_active) VALUES
-- Electronics > Phones
('iPhone 16 Pro',           'สมาร์ทโฟนรุ่นล่าสุดจาก Apple',                    42900.00, 45900.00, 5, 2, 'PHONE-001', 25,  true),
('Samsung Galaxy S25',      'สมาร์ทโฟน Android ตัวท็อป',                         35900.00, 38900.00, 5, 2, 'PHONE-002', 30,  true),
('Google Pixel 9',          'สมาร์ทโฟนกล้องเทพจาก Google',                       28900.00, NULL,     5, 2, 'PHONE-003', 15,  true),

-- Electronics > Laptops
('MacBook Air M4',          'โน้ตบุ๊กบางเบา ประสิทธิภาพสูง',                     44900.00, 47900.00, 6, 2, 'LAPTOP-001', 20,  true),
('ASUS ROG Strix G16',     'โน้ตบุ๊กเกมมิ่ง สเปคจัดเต็ม',                        39900.00, NULL,     6, 2, 'LAPTOP-002', 10,  true),

-- Electronics > Accessories
('AirPods Pro 3',           'หูฟังไร้สาย Active Noise Cancellation',             9490.00,  9990.00,  7, 2, 'ACC-001',   50,  true),
('Samsung Galaxy Watch 7',  'สมาร์ทวอทช์ติดตามสุขภาพ',                            8900.00,  NULL,     7, 2, 'ACC-002',   35,  true),

-- Fashion > Men
('เสื้อยืด Minimal Cotton', 'เสื้อยืดคอกลม ผ้าคอตตอน 100%',                     450.00,   590.00,   8, 3, 'MEN-001',   100, true),
('กางเกงขายาว Chino',       'กางเกง Chino ทรง slim fit',                         890.00,   1200.00,  8, 3, 'MEN-002',   80,  true),

-- Fashion > Women
('เดรสสั้นลายดอก',          'เดรสสั้นลายดอกไม้ ผ้าชีฟอง',                        750.00,   990.00,   9, 3, 'WMN-001',   60,  true),
('กระเป๋าสะพาย Tote',       'กระเป๋า Tote Bag หนัง PU คุณภาพดี',                  1290.00,  1590.00,  9, 3, 'WMN-002',   40,  true),

-- Home > Kitchen
('หม้อทอดไร้น้ำมัน 5L',     'Air Fryer ขนาด 5 ลิตร ทำอาหารเพื่อสุขภาพ',         2490.00,  2990.00, 10, 4, 'KIT-001',   45,  true),
('เครื่องชงกาแฟ Espresso',  'เครื่องชงกาแฟแรงดัน 15 บาร์',                        4590.00,  5290.00, 10, 4, 'KIT-002',   20,  true),

-- Home > Furniture
('โต๊ะทำงานไม้จริง',        'โต๊ะทำงานไม้ยางพารา 120x60 cm',                     3990.00,  4590.00, 11, 4, 'FUR-001',   15,  true),
('เก้าอี้สำนักงาน Ergonomic','เก้าอี้ทำงานรองรับสรีระ ปรับระดับได้',              5990.00,  6990.00, 11, 4, 'FUR-002',   12,  true),

-- Books > Programming
('Clean Code',              'หนังสือ Clean Code โดย Robert C. Martin',            890.00,   NULL,    12, 4, 'BOOK-001',  50,  true),
('Database Design',         'หนังสือ Database Design for Mere Mortals',           750.00,   890.00,  12, 4, 'BOOK-002',  30,  true),
('The Pragmatic Programmer','หนังสือแนวทางพัฒนาซอฟต์แวร์อย่างมืออาชีพ',          950.00,   NULL,    12, 4, 'BOOK-003',  25,  true),

-- Inactive products
('Old Phone Model X',      'สินค้ายกเลิกการขาย',                                  15900.00, NULL,     5, 2, 'PHONE-OLD', 0,   false),
('เสื้อยืดรุ่นเก่า',         'สินค้าหมดสต๊อก',                                     350.00,   NULL,     8, 3, 'MEN-OLD',   0,   false);

-- ============================================================
-- 6. Product Images (รูปสินค้า)
-- ============================================================

INSERT INTO product_images (product_id, image_url, is_primary, sort_order) VALUES
(1,  'https://example.com/products/iphone16-1.jpg',      true,  1),
(1,  'https://example.com/products/iphone16-2.jpg',      false, 2),
(2,  'https://example.com/products/galaxy-s25-1.jpg',    true,  1),
(3,  'https://example.com/products/pixel9-1.jpg',        true,  1),
(4,  'https://example.com/products/macbook-m4-1.jpg',    true,  1),
(4,  'https://example.com/products/macbook-m4-2.jpg',    false, 2),
(5,  'https://example.com/products/rog-strix-1.jpg',     true,  1),
(6,  'https://example.com/products/airpods3-1.jpg',      true,  1),
(7,  'https://example.com/products/galaxy-watch-1.jpg',  true,  1),
(8,  'https://example.com/products/tshirt-minimal-1.jpg',true,  1),
(9,  'https://example.com/products/chino-pants-1.jpg',   true,  1),
(10, 'https://example.com/products/floral-dress-1.jpg',  true,  1),
(11, 'https://example.com/products/tote-bag-1.jpg',      true,  1),
(12, 'https://example.com/products/air-fryer-1.jpg',     true,  1),
(13, 'https://example.com/products/espresso-1.jpg',      true,  1),
(14, 'https://example.com/products/desk-wood-1.jpg',     true,  1),
(15, 'https://example.com/products/ergo-chair-1.jpg',    true,  1),
(16, 'https://example.com/products/clean-code-1.jpg',    true,  1),
(17, 'https://example.com/products/db-design-1.jpg',     true,  1),
(18, 'https://example.com/products/pragmatic-1.jpg',     true,  1);

-- ============================================================
-- 7. Tags (แท็กสินค้า 10 รายการ) + Product Tags
-- ============================================================

INSERT INTO tags (name) VALUES
('bestseller'),
('new-arrival'),
('sale'),
('limited-edition'),
('eco-friendly'),
('premium'),
('budget-friendly'),
('trending'),
('recommended'),
('thai-brand');

-- Product Tags mapping
INSERT INTO product_tags (product_id, tag_id) VALUES
(1, 1),   -- iPhone: bestseller
(1, 2),   -- iPhone: new-arrival
(1, 6),   -- iPhone: premium
(2, 1),   -- Galaxy: bestseller
(2, 8),   -- Galaxy: trending
(4, 2),   -- MacBook: new-arrival
(4, 6),   -- MacBook: premium
(6, 1),   -- AirPods: bestseller
(6, 3),   -- AirPods: sale
(8, 7),   -- เสื้อยืด: budget-friendly
(8, 10),  -- เสื้อยืด: thai-brand
(10, 8),  -- เดรส: trending
(10, 10), -- เดรส: thai-brand
(12, 9),  -- Air Fryer: recommended
(12, 3),  -- Air Fryer: sale
(16, 9),  -- Clean Code: recommended
(17, 9),  -- DB Design: recommended
(18, 6),  -- Pragmatic Programmer: premium
(14, 10), -- โต๊ะไม้: thai-brand
(15, 5);  -- เก้าอี้ Ergo: eco-friendly

-- ============================================================
-- 8. Reviews (รีวิว 15 รายการ)
-- ============================================================

INSERT INTO reviews (product_id, user_id, rating, comment, created_at) VALUES
(1,  5, 5, 'สุดยอดมาก กล้องถ่ายรูปสวย แบตอึด',                          '2026-01-15 10:30:00'),
(1,  6, 4, 'ดีมากครับ แต่ราคาสูงไปนิด',                                   '2026-01-20 14:00:00'),
(1,  7, 5, 'ใช้มา 2 เดือน ประทับใจมาก',                                    '2026-02-01 09:15:00'),
(2,  5, 4, 'Android ตัวท็อป คุ้มค่ามาก',                                   '2026-01-18 11:00:00'),
(2,  8, 5, 'ชอบมากครับ ดีไซน์สวย',                                         '2026-02-05 16:30:00'),
(4,  6, 5, 'เบามาก แบตใช้ได้ทั้งวัน เหมาะสำหรับทำงาน',                      '2026-01-25 08:45:00'),
(4,  9, 4, 'ดีค่ะ แต่อยากได้หน้าจอใหญ่กว่านี้',                             '2026-02-10 13:20:00'),
(6,  5, 5, 'เสียง ANC ดีมาก ตัดเสียงรบกวนได้เยี่ยม',                        '2026-01-22 17:00:00'),
(6,  7, 4, 'คุณภาพเสียงดี แต่ราคาแพง',                                     '2026-02-08 10:00:00'),
(8,  6, 5, 'ผ้าดี ใส่สบาย คุ้มราคา',                                       '2026-02-01 12:00:00'),
(8,  8, 4, 'ดีครับ สีไม่ตก',                                               '2026-02-15 09:30:00'),
(12, 7, 5, 'ทอดไก่กรอบมาก ไม่ต้องใช้น้ำมัน',                                '2026-01-28 15:45:00'),
(12, 9, 4, 'ใช้ง่ายดีค่ะ แต่เสียงดังนิดนึง',                                '2026-02-12 11:30:00'),
(16, 5, 5, 'หนังสือดีมาก ทุกคนที่เขียนโค้ดควรอ่าน',                          '2026-02-03 19:00:00'),
(17, 6, 4, 'เนื้อหาดี เหมาะสำหรับเริ่มต้นออกแบบ database',                    '2026-02-14 20:00:00');

-- ============================================================
-- 9. Carts (ตะกร้าสินค้า 5 รายการ)
-- ============================================================

INSERT INTO carts (user_id, created_at, updated_at) VALUES
(5,  '2026-03-01 08:00:00', '2026-03-08 14:30:00'),
(6,  '2026-03-02 09:00:00', '2026-03-07 10:15:00'),
(7,  '2026-03-03 10:00:00', '2026-03-06 16:45:00'),
(8,  '2026-03-04 11:00:00', '2026-03-05 12:00:00'),
(9,  '2026-03-05 12:00:00', '2026-03-08 09:30:00');

-- Cart Items
INSERT INTO cart_items (cart_id, product_id, quantity) VALUES
(1, 4,  1),   -- Ploy: MacBook Air M4
(1, 6,  1),   -- Ploy: AirPods Pro 3
(2, 15, 1),   -- Bank: เก้าอี้ Ergonomic
(2, 14, 1),   -- Bank: โต๊ะทำงาน
(3, 10, 2),   -- Fern: เดรสสั้นลายดอก x2
(3, 11, 1),   -- Fern: กระเป๋า Tote
(4, 16, 1),   -- Earth: Clean Code
(4, 17, 1),   -- Earth: Database Design
(4, 18, 1),   -- Earth: Pragmatic Programmer
(5, 12, 1);   -- Mint: Air Fryer

-- ============================================================
-- 10. Orders (คำสั่งซื้อ 15 รายการ)
-- ============================================================

INSERT INTO orders (user_id, shipping_address_id, status, total_amount, shipping_fee, notes, order_date, updated_at) VALUES
-- Ploy's orders
(5, 1, 'delivered',  42900.00, 0.00,    'ส่งด่วนค่ะ',              '2026-01-10 09:00:00', '2026-01-15 14:00:00'),
(5, 1, 'delivered',  9490.00,  50.00,   NULL,                       '2026-01-20 10:30:00', '2026-01-25 16:00:00'),
(5, 2, 'shipped',    35900.00, 0.00,    'ส่งที่ออฟฟิศ',              '2026-02-28 14:00:00', '2026-03-02 10:00:00'),

-- Bank's orders
(6, 3, 'delivered',  44900.00, 100.00,  'กรุณาโทรก่อนส่งครับ',       '2026-01-12 11:00:00', '2026-01-18 09:00:00'),
(6, 3, 'delivered',  1340.00,  50.00,   NULL,                       '2026-02-01 13:00:00', '2026-02-06 15:00:00'),
(6, 3, 'processing', 3990.00,  150.00,  NULL,                       '2026-03-05 08:00:00', '2026-03-06 10:00:00'),

-- Fern's orders
(7, 4, 'delivered',  2490.00,  80.00,   NULL,                       '2026-01-25 15:00:00', '2026-01-30 11:00:00'),
(7, 4, 'delivered',  1500.00,  50.00,   NULL,                       '2026-02-10 09:30:00', '2026-02-15 14:00:00'),
(7, 4, 'confirmed',  1290.00,  50.00,   'ห่อของขวัญด้วยค่ะ',        '2026-03-07 16:00:00', '2026-03-08 09:00:00'),

-- Earth's orders
(8, 5, 'delivered',  890.00,   50.00,   NULL,                       '2026-01-30 12:00:00', '2026-02-04 10:00:00'),
(8, 5, 'shipped',    5990.00,  100.00,  NULL,                       '2026-03-01 10:00:00', '2026-03-04 14:00:00'),

-- Mint's orders
(9, NULL, 'delivered',  9490.00,  0.00,  NULL,                      '2026-02-05 11:00:00', '2026-02-10 16:00:00'),
(9, NULL, 'delivered',  28900.00, 0.00,  'จัดส่งวันธรรมดา',           '2026-02-15 14:00:00', '2026-02-20 10:00:00'),
(9, NULL, 'pending',    4590.00,  50.00, NULL,                      '2026-03-08 09:00:00', '2026-03-08 09:00:00'),

-- Cancelled order
(5, 1, 'cancelled',  8900.00,  50.00,   'ยกเลิก - เปลี่ยนใจ',      '2026-02-20 17:00:00', '2026-02-21 08:00:00');

-- ============================================================
-- 11. Order Items (รายการสินค้าในคำสั่งซื้อ)
-- ============================================================

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
-- Order 1: iPhone 16 Pro
(1,  1,  1, 42900.00),

-- Order 2: AirPods Pro 3
(2,  6,  1, 9490.00),

-- Order 3: Samsung Galaxy S25
(3,  2,  1, 35900.00),

-- Order 4: MacBook Air M4
(4,  4,  1, 44900.00),

-- Order 5: เสื้อยืด + กางเกง Chino
(5,  8,  1, 450.00),
(5,  9,  1, 890.00),

-- Order 6: โต๊ะทำงาน
(6,  14, 1, 3990.00),

-- Order 7: Air Fryer
(7,  12, 1, 2490.00),

-- Order 8: เดรสสั้นลายดอก x2
(8,  10, 2, 750.00),

-- Order 9: กระเป๋า Tote
(9,  11, 1, 1290.00),

-- Order 10: Clean Code
(10, 16, 1, 890.00),

-- Order 11: เก้าอี้ Ergonomic
(11, 15, 1, 5990.00),

-- Order 12: AirPods Pro 3
(12, 6,  1, 9490.00),

-- Order 13: Google Pixel 9
(13, 3,  1, 28900.00),

-- Order 14: เครื่องชง Espresso
(14, 13, 1, 4590.00),

-- Order 15: Galaxy Watch 7 (cancelled)
(15, 7,  1, 8900.00);

-- ============================================================
-- 12. Payments (การชำระเงิน 10 รายการ)
-- ============================================================

INSERT INTO payments (order_id, method, amount, status, paid_at, created_at) VALUES
(1,  'credit_card',      42900.00, 'completed', '2026-01-10 09:05:00', '2026-01-10 09:00:00'),
(2,  'e_wallet',         9540.00,  'completed', '2026-01-20 10:35:00', '2026-01-20 10:30:00'),
(3,  'credit_card',      35900.00, 'completed', '2026-02-28 14:05:00', '2026-02-28 14:00:00'),
(4,  'bank_transfer',    45000.00, 'completed', '2026-01-12 12:00:00', '2026-01-12 11:00:00'),
(5,  'e_wallet',         1390.00,  'completed', '2026-02-01 13:05:00', '2026-02-01 13:00:00'),
(6,  'cash_on_delivery', 4140.00,  'pending',   NULL,                  '2026-03-05 08:00:00'),
(7,  'bank_transfer',    2570.00,  'completed', '2026-01-25 15:30:00', '2026-01-25 15:00:00'),
(8,  'credit_card',      1550.00,  'completed', '2026-02-10 09:35:00', '2026-02-10 09:30:00'),
(10, 'e_wallet',         940.00,   'completed', '2026-01-30 12:05:00', '2026-01-30 12:00:00'),
(12, 'credit_card',      9490.00,  'completed', '2026-02-05 11:05:00', '2026-02-05 11:00:00');
