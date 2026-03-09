-- =============================================================================
-- Lab 06: Indexing & Performance - Seed Data
-- =============================================================================
-- สร้างข้อมูลจำนวนมากเพื่อให้เห็นความแตกต่างของประสิทธิภาพ
-- - products: 100,000 แถว
-- - orders: 200,000 แถว
-- =============================================================================

-- =============================
-- สร้างข้อมูลสินค้า 100,000 รายการ
-- =============================
INSERT INTO products (name, description, price, category, brand, sku, tags, is_active, created_at)
SELECT
    'Product ' || i,
    'Description for product ' || i || '. This is a sample product used for performance testing in our indexing workshop.',
    (random() * 9990 + 10)::DECIMAL(10,2),
    (ARRAY[
        'Electronics', 'Clothing', 'Food', 'Books', 'Sports',
        'Home', 'Beauty', 'Toys', 'Garden', 'Auto'
    ])[floor(random() * 10 + 1)::int],
    (ARRAY[
        'AlphaGear', 'BetaTech', 'CraftCo', 'DeltaPro', 'EcoLife',
        'FreshMart', 'GlobeTrend', 'HyperMax', 'InnoVibe', 'JoltWave',
        'KineticX', 'LuxeLine', 'MegaPulse', 'NovaStar', 'OptiCore',
        'PrimeEdge', 'QuantumLeap', 'RapidFlow', 'StellarFit', 'TurboNex'
    ])[floor(random() * 20 + 1)::int],
    'SKU-' || LPAD(i::text, 6, '0'),
    ARRAY[
        (ARRAY['sale', 'new', 'popular', 'limited', 'organic'])[floor(random() * 5 + 1)::int],
        (ARRAY['featured', 'clearance', 'bestseller', 'eco-friendly', 'premium'])[floor(random() * 5 + 1)::int]
    ],
    random() > 0.1,
    CURRENT_TIMESTAMP - (random() * interval '365 days')
FROM generate_series(1, 100000) AS i;

-- =============================
-- สร้างข้อมูลคำสั่งซื้อ 200,000 รายการ
-- =============================
INSERT INTO orders (customer_email, product_id, quantity, total_amount, status, order_date)
SELECT
    'customer' || (floor(random() * 5000 + 1)::int) || '@example.com',
    floor(random() * 100000 + 1)::int,
    floor(random() * 10 + 1)::int,
    (random() * 9990 + 10)::DECIMAL(10,2),
    (ARRAY['pending', 'confirmed', 'shipped', 'delivered', 'cancelled'])[floor(random() * 5 + 1)::int],
    CURRENT_TIMESTAMP - (random() * interval '180 days')
FROM generate_series(1, 200000) AS i;

-- =============================
-- ตรวจสอบจำนวนข้อมูลที่สร้าง
-- =============================
-- SELECT 'products' AS table_name, COUNT(*) AS row_count FROM products
-- UNION ALL
-- SELECT 'orders', COUNT(*) FROM orders;
