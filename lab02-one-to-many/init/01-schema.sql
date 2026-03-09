-- Lab 02: One-to-Many Relationship
-- สร้างตาราง categories และ products ที่มีความสัมพันธ์แบบ one-to-many

-- ตาราง categories (ฝั่ง "one")
CREATE TABLE categories (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ตาราง products (ฝั่ง "many")
-- แต่ละ product ต้องอยู่ใน category หนึ่ง (NOT NULL)
-- ใช้ REFERENCES เพื่อสร้าง Foreign Key
-- ON DELETE RESTRICT ป้องกันการลบ category ที่ยังมี product อยู่
CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    price DECIMAL(10,2) NOT NULL CHECK (price >= 0),
    stock_quantity INTEGER NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0),
    category_id INTEGER NOT NULL REFERENCES categories(id) ON DELETE RESTRICT,
    sku VARCHAR(50) UNIQUE NOT NULL,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
