# Lab 02: One-to-Many Relationship

## วัตถุประสงค์

- เข้าใจความสัมพันธ์แบบ One-to-Many ระหว่างตาราง
- เรียนรู้การใช้ Foreign Key เพื่อเชื่อมโยงข้อมูลระหว่างตาราง
- เข้าใจ Referential Integrity (ความถูกต้องของการอ้างอิง)
- ฝึกใช้ JOIN ประเภทต่าง ๆ เพื่อดึงข้อมูลจากหลายตาราง

## สิ่งที่ต้องมี (Prerequisites)

- Docker และ Docker Compose
- เครื่องมือจัดการ database (pgAdmin, DBeaver, หรือ psql)
- ความเข้าใจพื้นฐานเรื่อง SQL จาก Lab 01

## วิธีเริ่มต้น

```bash
# เข้าไปที่โฟลเดอร์ lab02
cd lab02-one-to-many

# เริ่มต้น services
docker compose up -d

# ดู logs
docker compose logs -f
```

- **PostgreSQL** จะพร้อมใช้งานที่ `localhost:5432`
  - User: `workshop`
  - Password: `workshop`
  - Database: `workshop`
- **pgAdmin** จะพร้อมใช้งานที่ `http://localhost:5050`
  - Email: `admin@workshop.com`
  - Password: `admin`

### เชื่อมต่อผ่าน psql

```bash
docker exec -it lab02-postgres psql -U workshop
```

### หยุด services

```bash
# หยุดและเก็บข้อมูลไว้
docker compose down

# หยุดและลบข้อมูลทั้งหมด (รวม volume)
docker compose down -v
```

---

## ER Diagram

```
 ┌─────────────────────┐        ┌──────────────────────────────┐
 │     categories      │        │          products            │
 ├─────────────────────┤        ├──────────────────────────────┤
 │ id (PK)             │───┐    │ id (PK)                      │
 │ name                │   │    │ name                         │
 │ description         │   │    │ description                  │
 │ created_at          │   │    │ price                        │
 └─────────────────────┘   │    │ stock_quantity               │
                           └───<│ category_id (FK)             │
                                │ sku                          │
                                │ is_active                    │
                                │ created_at                   │
                                │ updated_at                   │
                                └──────────────────────────────┘

 One category ──────────< Many products
```

- **categories** คือฝั่ง "One" (หนึ่ง category)
- **products** คือฝั่ง "Many" (หลาย products)
- หนึ่ง category มีได้หลาย products แต่หนึ่ง product อยู่ได้แค่ใน category เดียว

---

## Foreign Key คืออะไร?

**Foreign Key** คือคอลัมน์ (หรือกลุ่มคอลัมน์) ในตารางหนึ่ง ที่อ้างอิงไปยัง Primary Key ของอีกตารางหนึ่ง ใช้สร้างความสัมพันธ์ระหว่างตาราง

```sql
-- ตัวอย่าง: คอลัมน์ category_id ในตาราง products อ้างอิงไปยัง id ในตาราง categories
category_id INTEGER NOT NULL REFERENCES categories(id) ON DELETE RESTRICT
```

### Referential Integrity (ความถูกต้องของการอ้างอิง)

Referential Integrity คือกฎที่รับประกันว่า Foreign Key จะชี้ไปยังข้อมูลที่มีอยู่จริงเสมอ

- **ไม่สามารถ INSERT** product ที่มี `category_id` ที่ไม่มีอยู่ในตาราง categories ได้
- **ไม่สามารถ DELETE** category ที่ยังมี product อ้างอิงอยู่ได้ (ขึ้นอยู่กับ ON DELETE behavior)
- **ไม่สามารถ UPDATE** `category_id` ของ product ให้เป็นค่าที่ไม่มีอยู่ในตาราง categories ได้

---

## ON DELETE Behavior

เมื่อพยายามลบ row ในตาราง parent (categories) ที่มี row ในตาราง child (products) อ้างอิงอยู่ จะเกิดอะไรขึ้น? ขึ้นอยู่กับ ON DELETE ที่กำหนดไว้:

| Option | พฤติกรรม |
|--------|---------|
| `RESTRICT` | **ห้ามลบ** - จะเกิด error ทันที ถ้ายังมี product อ้างอิงอยู่ |
| `CASCADE` | **ลบต่อเนื่อง** - ลบ category แล้ว products ทั้งหมดในนั้นจะถูกลบตามไปด้วย |
| `SET NULL` | **ตั้งค่าเป็น NULL** - ลบ category แล้ว `category_id` ของ products จะถูกเปลี่ยนเป็น NULL |
| `SET DEFAULT` | **ตั้งค่าเป็น DEFAULT** - ลบ category แล้ว `category_id` จะถูกเปลี่ยนเป็นค่า default |
| `NO ACTION` | คล้าย RESTRICT แต่ตรวจสอบตอนจบ transaction แทน |

### ใน Lab นี้ใช้ RESTRICT

```sql
category_id INTEGER NOT NULL REFERENCES categories(id) ON DELETE RESTRICT
```

เลือกใช้ `RESTRICT` เพราะเราไม่ต้องการให้ลบ category ที่ยังมีสินค้าอยู่โดยไม่ตั้งใจ ต้องย้ายหรือลบสินค้าทั้งหมดในนั้นก่อนจึงจะลบ category ได้

---

## JOIN Types (ประเภทของ JOIN)

JOIN ใช้เพื่อรวมข้อมูลจากหลายตารางเข้าด้วยกัน

### INNER JOIN

ดึงเฉพาะ rows ที่มีข้อมูลตรงกัน **ทั้งสองตาราง**

```sql
SELECT p.name, p.price, c.name AS category_name
FROM products p
INNER JOIN categories c ON p.category_id = c.id;
```

```
 categories       products
 ┌───────┐       ┌───────┐
 │       │       │       │
 │   ████████████████    │
 │       │       │       │
 └───────┘       └───────┘
       ส่วนที่ตรงกัน (match)
```

### LEFT JOIN (LEFT OUTER JOIN)

ดึง rows **ทั้งหมดจากตารางซ้าย** และ rows ที่ตรงกันจากตารางขวา (ถ้าไม่ตรงจะเป็น NULL)

```sql
SELECT c.name AS category_name, p.name AS product_name
FROM categories c
LEFT JOIN products p ON c.id = p.category_id;
```

```
 categories       products
 ┌───────┐       ┌───────┐
 │███████████████████    │
 │███████│       │       │
 │███████│       │       │
 └───────┘       └───────┘
 ตารางซ้ายทั้งหมด + ส่วนที่ตรงกัน
```

### RIGHT JOIN (RIGHT OUTER JOIN)

ดึง rows **ทั้งหมดจากตารางขวา** และ rows ที่ตรงกันจากตารางซ้าย (ถ้าไม่ตรงจะเป็น NULL)

```sql
SELECT c.name AS category_name, p.name AS product_name
FROM categories c
RIGHT JOIN products p ON c.id = p.category_id;
```

```
 categories       products
 ┌───────┐       ┌───────┐
 │       ████████████████│
 │       │       │███████│
 │       │       │███████│
 └───────┘       └───────┘
 ส่วนที่ตรงกัน + ตารางขวาทั้งหมด
```

> **หมายเหตุ:** ใน Lab นี้ข้อมูลตัวอย่างทุก product มี category ดังนั้น INNER JOIN และ LEFT JOIN (จาก products) จะได้ผลเหมือนกัน
> แต่ LEFT JOIN จาก categories จะเห็นความแตกต่างถ้ามี category ที่ไม่มีสินค้าเลย

---

## แบบฝึกหัด

เปิดไฟล์ `exercises/01-exercise.sql` แล้วทำแบบฝึกหัดทั้ง 8 ข้อ:

| ข้อ | หัวข้อ | สิ่งที่ได้เรียนรู้ |
|-----|-------|-------------------|
| 1 | INNER JOIN | การเชื่อมตารางเพื่อแสดงข้อมูลจากทั้งสองตาราง |
| 2 | LEFT JOIN | การแสดงข้อมูลทุก row จากตารางซ้ายแม้ไม่มีคู่ match |
| 3 | Filter with JOIN | การใช้ WHERE ร่วมกับ JOIN |
| 4 | Aggregate with JOIN | การใช้ GROUP BY และ COUNT() กับ JOIN |
| 5 | JOIN with ORDER BY | การเรียงลำดับข้อมูลจากหลายตาราง |
| 6 | INSERT with FK | การเพิ่มข้อมูลที่อ้างอิง Foreign Key |
| 7 | Invalid FK | ทดสอบ Referential Integrity เมื่อใส่ FK ที่ไม่มีอยู่จริง |
| 8 | DELETE RESTRICT | ทดสอบ ON DELETE RESTRICT เมื่อพยายามลบ parent row |

---

## เฉลย

<details>
<summary>ข้อ 1: INNER JOIN</summary>

```sql
SELECT p.name AS product_name, p.price, c.name AS category_name
FROM products p
INNER JOIN categories c ON p.category_id = c.id;
```
</details>

<details>
<summary>ข้อ 2: LEFT JOIN</summary>

```sql
SELECT c.name AS category_name, p.name AS product_name
FROM categories c
LEFT JOIN products p ON c.id = p.category_id;
```
</details>

<details>
<summary>ข้อ 3: Filter with JOIN</summary>

```sql
SELECT p.name, p.price, p.stock_quantity
FROM products p
INNER JOIN categories c ON p.category_id = c.id
WHERE c.name = 'อิเล็กทรอนิกส์';
```
</details>

<details>
<summary>ข้อ 4: Aggregate with JOIN</summary>

```sql
SELECT c.name AS category_name, COUNT(p.id) AS product_count
FROM categories c
LEFT JOIN products p ON c.id = p.category_id
GROUP BY c.name
ORDER BY product_count DESC;
```
</details>

<details>
<summary>ข้อ 5: JOIN with ORDER BY</summary>

```sql
SELECT c.name AS category_name, p.name AS product_name, p.price
FROM products p
INNER JOIN categories c ON p.category_id = c.id
ORDER BY c.name ASC, p.price DESC;
```
</details>

<details>
<summary>ข้อ 6: INSERT with Foreign Key</summary>

```sql
INSERT INTO products (name, description, price, stock_quantity, category_id, sku)
VALUES ('พาวเวอร์แบงก์ 20000mAh', 'พาวเวอร์แบงก์ชาร์จเร็ว QC3.0 + PD', 1290.00, 25, 1, 'ELEC-005');
```
</details>

<details>
<summary>ข้อ 7: Invalid Foreign Key</summary>

```sql
-- query นี้จะ error!
INSERT INTO products (name, description, price, stock_quantity, category_id, sku)
VALUES ('สินค้าทดสอบ', 'ทดสอบ FK ที่ไม่มีอยู่จริง', 100.00, 1, 999, 'TEST-001');

-- Error: insert or update on table "products" violates foreign key constraint
-- Key (category_id)=(999) is not present in table "categories".
```
</details>

<details>
<summary>ข้อ 8: DELETE RESTRICT</summary>

```sql
-- query นี้จะ error!
DELETE FROM categories WHERE name = 'อิเล็กทรอนิกส์';

-- Error: update or delete on table "categories" violates foreign key constraint
-- Key (id)=(1) is still referenced from table "products".
```
</details>
