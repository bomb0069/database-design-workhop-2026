# Lab 03: Many-to-Many Relationship

## วัตถุประสงค์

- เข้าใจความสัมพันธ์แบบ many-to-many ระหว่างตาราง
- สามารถสร้าง junction table (bridge table / associative table) เพื่อเชื่อมตาราง
- เข้าใจ composite primary key
- เข้าใจการทำงานของ ON DELETE CASCADE
- สามารถ JOIN หลายตารางเพื่อดึงข้อมูลจากความสัมพันธ์ many-to-many

## ER Diagram

```
ตัวอย่างที่ 1: Products ↔ Tags

  products              product_tags              tags
  +-----------+         +-------------+          +-----------+
  | id    (PK)|----<    | product_id (PK,FK)|    | id    (PK)|
  | name      |         | tag_id     (PK,FK)|>---| name      |
  | description|        | created_at  |          | created_at|
  | price     |         +-------------+          +-----------+
  | created_at|
  +-----------+

  สินค้า 1 ชิ้น มีได้หลาย tags
  tag 1 ตัว ใช้กับได้หลายสินค้า


ตัวอย่างที่ 2: Customers → Orders → Order Items ← Products

  customers           orders              order_items            products
  +-----------+       +-----------+       +--------------+       +-----------+
  | id    (PK)|---<   | id    (PK)|---<   | id       (PK)|      | id    (PK)|
  | name      |       | customer_id(FK)|  | order_id  (FK)|     | name      |
  | email     |       | order_date |      | product_id(FK)|>----| description|
  | created_at|       | status     |      | quantity   |        | price     |
  +-----------+       +-----------+       | unit_price |        | created_at|
                                          +--------------+       +-----------+

  customer 1 คน สั่งได้หลาย orders
  order 1 ใบ มีได้หลายสินค้า (ผ่าน order_items)
  สินค้า 1 ชิ้น อยู่ในได้หลาย orders
```

## แนวคิดสำคัญ

### Junction Table (Bridge Table / Associative Table)

ในฐานข้อมูลเชิงสัมพันธ์ (relational database) ไม่สามารถสร้างความสัมพันธ์แบบ many-to-many ได้โดยตรง ต้องใช้ **junction table** เป็นตัวกลางเชื่อมสองตาราง

```
products  ←→  tags          -- ไม่สามารถทำได้โดยตรง
products  →  product_tags  ←  tags   -- ใช้ junction table เชื่อม
```

Junction table จะเก็บคู่ของ foreign key ที่ชี้ไปยังตารางทั้งสอง:

```sql
CREATE TABLE product_tags (
    product_id INTEGER REFERENCES products(id),
    tag_id     INTEGER REFERENCES tags(id),
    PRIMARY KEY (product_id, tag_id)
);
```

### Junction Table แบบมีข้อมูลเพิ่มเติม

บางครั้ง junction table ไม่ได้เก็บแค่คู่ของ foreign key แต่เก็บข้อมูลเพิ่มเติมที่เกี่ยวข้องกับความสัมพันธ์นั้นด้วย เช่น `order_items` เก็บ `quantity` และ `unit_price` เพิ่มเติม

```sql
CREATE TABLE order_items (
    id         SERIAL PRIMARY KEY,
    order_id   INTEGER REFERENCES orders(id),
    product_id INTEGER REFERENCES products(id),
    quantity   INTEGER NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL
);
```

### Composite Primary Key

**Composite primary key** คือ primary key ที่ประกอบด้วยหลายคอลัมน์ ใช้ในกรณีที่คอลัมน์เดียวไม่สามารถระบุแถวได้อย่างเฉพาะเจาะจง

```sql
PRIMARY KEY (product_id, tag_id)
```

หมายความว่า:
- คู่ของ `(product_id, tag_id)` ต้องไม่ซ้ำกัน
- สินค้าเดียวกันจะมี tag เดียวกันได้แค่ครั้งเดียว
- แต่สินค้าเดียวกันสามารถมีหลาย tag ได้ (ต่าง tag_id)
- tag เดียวกันสามารถใช้กับหลายสินค้าได้ (ต่าง product_id)

### ON DELETE CASCADE

`ON DELETE CASCADE` กำหนดว่าเมื่อลบข้อมูลในตารางหลัก (parent) ข้อมูลที่เกี่ยวข้องในตารางลูก (child) จะถูกลบตามไปโดยอัตโนมัติ

```sql
product_id INTEGER REFERENCES products(id) ON DELETE CASCADE
```

ตัวอย่าง: ถ้าลบ product id=1 ออกจากตาราง `products` ทุกแถวใน `product_tags` ที่มี `product_id = 1` จะถูกลบตามไปด้วยโดยอัตโนมัติ

ทางเลือกอื่นของ ON DELETE:
| Option | พฤติกรรม |
|--------|----------|
| `CASCADE` | ลบข้อมูลลูกตามไปด้วย |
| `RESTRICT` | ห้ามลบถ้ายังมีข้อมูลลูกอยู่ |
| `SET NULL` | ตั้งค่า foreign key เป็น NULL |
| `SET DEFAULT` | ตั้งค่า foreign key เป็นค่า default |

## เริ่มต้นใช้งาน

### 1. เปิด Docker containers

```bash
docker compose up -d
```

### 2. เชื่อมต่อฐานข้อมูล

**ผ่าน psql (command line):**
```bash
docker exec -it lab03-postgres psql -U workshop -d workshop
```

**ผ่าน pgAdmin (web browser):**
1. เปิด http://localhost:5050
2. Login ด้วย email: `admin@workshop.com` / password: `admin`
3. Add New Server:
   - Name: `lab03`
   - Host: `postgres`
   - Port: `5432`
   - Username: `workshop`
   - Password: `workshop`

### 3. ตรวจสอบข้อมูล

```sql
-- ดูสินค้าทั้งหมด
SELECT * FROM products;

-- ดู tags ทั้งหมด
SELECT * FROM tags;

-- ดูความสัมพันธ์ product-tag
SELECT p.name AS product, t.name AS tag
FROM products p
JOIN product_tags pt ON p.id = pt.product_id
JOIN tags t ON pt.tag_id = t.id
ORDER BY p.name, t.name;
```

### 4. ทำแบบฝึกหัด

เปิดไฟล์ `exercises/01-exercise.sql` แล้วเขียน SQL ตามโจทย์แต่ละข้อ

## แบบฝึกหัด

| ข้อ | หัวข้อ | ระดับ |
|-----|--------|-------|
| 1 | แสดงสินค้าพร้อม tags ทั้งหมด (JOIN 3 tables) | พื้นฐาน |
| 2 | หาสินค้าที่มี tag ที่กำหนด | พื้นฐาน |
| 3 | นับจำนวน tag ของแต่ละสินค้า | ปานกลาง |
| 4 | หา tag ที่ถูกใช้มากที่สุด | ปานกลาง |
| 5 | แสดงรายละเอียด order (customer, products, quantities, total) | ปานกลาง |
| 6 | หายอดรวมของแต่ละ customer | ปานกลาง |
| 7 | เพิ่ม/ลบ tag ของสินค้า | พื้นฐาน |
| 8 | ทดสอบ CASCADE delete | พื้นฐาน |

## ปิด Docker containers

```bash
docker compose down

# ลบข้อมูลทั้งหมด (รวม volume)
docker compose down -v
```
