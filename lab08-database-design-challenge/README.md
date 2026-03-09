# Lab 08: Database Design Challenge

**Capstone Lab** - รวมทุกทักษะจาก Lab 01-07 มาออกแบบระบบจริง

Lab นี้เป็น lab สรุปของ Part 1 (Relational Database) โดยจะให้ระบบ E-Commerce เป็น reference implementation ที่สมบูรณ์ แล้วท้าทายให้นักเรียนออกแบบ schema เพิ่มเติมด้วยตัวเอง

## สิ่งที่จะได้เรียนรู้

- วิเคราะห์ระบบ E-Commerce ที่สมบูรณ์ (complete schema)
- เข้าใจ design decisions ต่าง ๆ: ทำไมถึงออกแบบแบบนี้
- เขียน query ที่ซับซ้อนจากหลาย tables
- ออกแบบ schema ใหม่จาก requirements ด้วยตัวเอง

## ER Diagram (E-Commerce System)

```
                            +----------------+
                            |    users       |
                            +----------------+
                            | id (PK)        |
                            | username       |
                            | email          |
                            | password_hash  |
                            | role           |
                            | is_active      |
                            | created_at     |
                            +-------+--------+
                               |1         |1          |1
                               |          |           |
                              1|         *|          0..1|
                  +------------+--+  +----+------+  +----+----------+
                  | user_profiles |  | addresses  |  |    carts      |
                  +---------------+  +-----------+   +----+----------+
                  | id (PK)       |  | id (PK)   |  | id (PK)       |
                  | user_id (FK)  |  | user_id   |  | user_id (FK)  |
                  | first_name    |  | label     |  | created_at    |
                  | last_name     |  | address.. |  | updated_at    |
                  | phone         |  | city      |  +----+----------+
                  | avatar_url    |  | province  |       |1
                  +---------------+  | postal..  |       |
                                     +-----------+      *|
                                                   +-----+--------+
                                                   |  cart_items   |
                                                   +--------------+
                                                   | id (PK)      |
                                                   | cart_id (FK)  |
                                                   | product_id   |
                                                   | quantity     |
                                                   +--------------+

  +------------+        +----------------+        +----------------+
  | categories |        |   products     |        | product_images |
  +------------+   1    +----------------+   1    +----------------+
  | id (PK)    +--------+ id (PK)        +--------+ id (PK)       |
  | name       |      * | name           |      * | product_id    |
  | parent_id  |        | description    |        | image_url     |
  | description|        | price          |        | is_primary    |
  +-----+------+        | compare_at_pr..|        | sort_order    |
        |               | category_id(FK)|        +----------------+
        |               | seller_id (FK) |
        +--self ref     | sku            |
                        | stock_quantity |        +----------------+
                        | is_active      |   *    |  product_tags  |
                        | created_at     +--------+----------------+
                        | updated_at     |        | product_id(FK) |
                        +------+---------+        | tag_id (FK)    |
                            |1      |1            +--------+-------+
                            |       |                      |*
                           *|      *|              +-------+-------+
                    +-------+--+ +--+--------+     |     tags      |
                    | reviews  | |order_items |     +---------------+
                    +----------+ +-----------+     | id (PK)       |
                    | id (PK)  | | id (PK)   |     | name          |
                    |product_id| | order_id   |     +---------------+
                    | user_id  | | product_id |
                    | rating   | | quantity   |
                    | comment  | | unit_price |
                    |created_at| +-----------+
                    +----------+       |*
                                      1|
                                +------+--------+
                                |    orders     |
                                +---------------+       +---------------+
                                | id (PK)       |   1   |   payments    |
                                | user_id (FK)  +-------+---------------+
                                | shipping_addr.|     * | id (PK)       |
                                | status        |       | order_id (FK) |
                                | total_amount  |       | method        |
                                | shipping_fee  |       | amount        |
                                | notes         |       | status        |
                                | order_date    |       | paid_at       |
                                | updated_at    |       | created_at    |
                                +---------------+       +---------------+
```

## Design Principles ที่ใช้ในระบบนี้

| Principle | ตัวอย่างในระบบ |
|-----------|---------------|
| **Primary Key** | ทุก table มี `id SERIAL PRIMARY KEY` |
| **Foreign Key** | `products.category_id` -> `categories.id` |
| **1:1 Relationship** | `users` <-> `user_profiles` (UNIQUE FK) |
| **1:N Relationship** | `users` -> `addresses` (user มีได้หลาย address) |
| **M:N Relationship** | `products` <-> `tags` ผ่าน `product_tags` |
| **Self-referencing** | `categories.parent_id` -> `categories.id` |
| **CHECK Constraint** | `price >= 0`, `rating BETWEEN 1 AND 5` |
| **UNIQUE Constraint** | `reviews(product_id, user_id)` - รีวิวได้ 1 ครั้ง/สินค้า |
| **ON DELETE CASCADE** | ลบ user แล้ว profile, addresses, cart ถูกลบตาม |
| **Index** | `idx_products_category` เพิ่มความเร็ว query |
| **View** | `v_product_catalog` สรุปข้อมูลที่ใช้บ่อย |
| **Normalization** | แยก table ตามหน้าที่ ลด data redundancy |

## ขั้นตอนการออกแบบ Database (Design Process)

```
Step 1: Requirements     --> เข้าใจระบบที่จะสร้าง ต้องเก็บข้อมูลอะไรบ้าง
         |
Step 2: ERD              --> วาด Entity-Relationship Diagram
         |
Step 3: Schema           --> เขียน CREATE TABLE พร้อม constraints
         |
Step 4: Seed Data        --> ใส่ข้อมูลตัวอย่างเพื่อทดสอบ
         |
Step 5: Queries & Views  --> เขียน query สำหรับ use case ต่าง ๆ
         |
Step 6: Optimize         --> เพิ่ม index, ปรับปรุงประสิทธิภาพ
```

## เริ่มต้นใช้งาน

### 1. Start services

```bash
docker compose up -d
```

### 2. เชื่อมต่อ Database

**ผ่าน command line:**

```bash
docker compose exec db psql -U workshop -d workshop
```

**ผ่าน pgAdmin:**

1. เปิด browser ไปที่ http://localhost:5050
2. Login ด้วย email: `admin@workshop.com` / password: `admin`
3. Add New Server:
   - Name: `lab08`
   - Host: `db`
   - Port: `5432`
   - Username: `workshop`
   - Password: `workshop`

### 3. สำรวจ Schema

```sql
-- ดู tables ทั้งหมด
\dt

-- ดูโครงสร้าง table
\d products

-- ดู views
\dv

-- ดูข้อมูลจาก view
SELECT * FROM v_product_catalog;
SELECT * FROM v_order_summary;
```

## แบบฝึกหัด (Exercises)

เปิดไฟล์ `exercises/01-exercise.sql` แล้วทำตามคำสั่ง

### Part A: Query Challenges (ข้อ 1-5)

เขียน query เพื่อดึงข้อมูลจากระบบ E-Commerce:

| ข้อ | โจทย์ | ทักษะที่ใช้ |
|-----|-------|------------|
| 1 | Product catalog พร้อม rating และ seller | JOIN, GROUP BY, COALESCE |
| 2 | สรุปยอดขายรายเดือน | DATE_TRUNC, aggregate functions |
| 3 | Top 5 สินค้าขายดี | JOIN, SUM, ORDER BY, LIMIT |
| 4 | Customers ที่ซื้อบ่อยที่สุด | Multiple JOINs, aggregate |
| 5 | Revenue by category | Self-join (parent category), SUM |

### Part B: Design Challenges (ข้อ 6-8)

ออกแบบ schema ใหม่จาก requirements ที่กำหนด:

| ข้อ | โจทย์ | สิ่งที่ต้องทำ |
|-----|-------|-------------|
| 6 | Coupon / Discount System | CREATE TABLE + constraints |
| 7 | Wishlist Feature | CREATE TABLE + relationships |
| 8 | Shipping Tracking | CREATE TABLE + timeline tracking |

**แนวทางการทำ Design Challenges:**

1. อ่าน requirements ให้เข้าใจ
2. ระบุ entities (สิ่งที่ต้องเก็บ) และ relationships
3. เขียน CREATE TABLE พร้อม:
   - Primary Key
   - Foreign Key ที่เชื่อมกับ tables เดิม
   - CHECK constraints ที่เหมาะสม
   - UNIQUE constraints ที่จำเป็น
   - Default values
4. ลองใส่ข้อมูลตัวอย่าง (INSERT) เพื่อทดสอบว่า schema ใช้งานได้จริง

## Bonus Challenges

สำหรับนักเรียนที่ต้องการความท้าทายเพิ่มเติม:

- **Notification System**: ออกแบบระบบแจ้งเตือน (สั่งซื้อสำเร็จ, สินค้าจัดส่ง, โปรโมชัน)
- **Product Variants**: ออกแบบระบบ variant ของสินค้า (สี, ไซส์) โดยแต่ละ variant มีราคาและ stock แยกกัน
- **Return / Refund System**: ออกแบบระบบคืนสินค้าและขอเงินคืน

## หยุดใช้งาน

```bash
docker compose down

# ลบข้อมูลทั้งหมด (ถ้าต้องการเริ่มใหม่)
docker compose down -v
```
