-- =============================================================================
-- Lab 06: Indexing & Performance - Schema
-- =============================================================================
-- ตารางเหล่านี้สร้างขึ้น "โดยไม่มี Index" (ยกเว้น PRIMARY KEY และ UNIQUE)
-- เราจะเพิ่ม Index เองในแบบฝึกหัด เพื่อเปรียบเทียบประสิทธิภาพก่อนและหลัง
-- =============================================================================

-- ตารางสินค้า (Products Table)
CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    description TEXT,
    price DECIMAL(10,2) NOT NULL,
    category VARCHAR(50) NOT NULL,
    brand VARCHAR(50),
    sku VARCHAR(50) UNIQUE,
    tags TEXT[],
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ตารางคำสั่งซื้อ (Orders Table)
CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    customer_email VARCHAR(100) NOT NULL,
    product_id INTEGER REFERENCES products(id),
    quantity INTEGER NOT NULL,
    total_amount DECIMAL(10,2) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'pending',
    order_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
