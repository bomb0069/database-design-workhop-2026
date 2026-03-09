-- Lab 03: Many-to-Many Relationship
-- สร้างตารางที่มีความสัมพันธ์แบบ many-to-many

-- ============================================================
-- ตัวอย่างที่ 1: Products ↔ Tags (many-to-many แบบพื้นฐาน)
-- สินค้าหนึ่งชิ้นมีได้หลาย tag, tag หนึ่งตัวใช้กับได้หลายสินค้า
-- ============================================================

-- ตาราง products
CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    price DECIMAL(10,2) NOT NULL CHECK (price >= 0),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ตาราง tags
CREATE TABLE tags (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ตาราง product_tags (junction table / bridge table / associative table)
-- ใช้ composite primary key จาก product_id + tag_id
-- ON DELETE CASCADE: ถ้าลบ product หรือ tag ข้อมูลใน product_tags จะถูกลบตามไปด้วย
CREATE TABLE product_tags (
    product_id INTEGER REFERENCES products(id) ON DELETE CASCADE,
    tag_id INTEGER REFERENCES tags(id) ON DELETE CASCADE,
    PRIMARY KEY (product_id, tag_id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- ตัวอย่างที่ 2: Orders ↔ Products (many-to-many พร้อมข้อมูลเพิ่มเติม)
-- order หนึ่งใบมีได้หลายสินค้า, สินค้าหนึ่งชิ้นอยู่ในได้หลาย order
-- junction table (order_items) เก็บข้อมูลเพิ่มเติม เช่น quantity, unit_price
-- ============================================================

-- ตาราง customers
CREATE TABLE customers (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ตาราง orders
CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(id),
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'confirmed', 'shipped', 'delivered', 'cancelled'))
);

-- ตาราง order_items (junction table พร้อมข้อมูลเพิ่มเติม)
-- มี id เป็น primary key แยกต่างหาก (เพราะอาจต้องอ้างอิงแต่ละ row)
-- ใช้ UNIQUE(order_id, product_id) เพื่อป้องกันสินค้าซ้ำใน order เดียวกัน
CREATE TABLE order_items (
    id SERIAL PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    product_id INTEGER NOT NULL REFERENCES products(id),
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),
    UNIQUE(order_id, product_id)
);
