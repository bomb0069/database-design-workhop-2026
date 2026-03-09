# Lab 05: Advanced Queries (คิวรีขั้นสูง)

## วัตถุประสงค์ (Objectives)

ในแล็บนี้ คุณจะได้เรียนรู้เทคนิค SQL ขั้นสูงสำหรับการดึงและวิเคราะห์ข้อมูล:

- **Subqueries** - การเขียน query ซ้อน query
- **Common Table Expressions (CTEs)** - การสร้าง query ชั่วคราวที่อ่านง่าย
- **Aggregate Functions + GROUP BY + HAVING** - การรวมข้อมูลและกรองผลลัพธ์
- **Window Functions** - ฟังก์ชันหน้าต่างสำหรับการวิเคราะห์ข้อมูล

## เริ่มต้นใช้งาน (Getting Started)

```bash
# เริ่ม containers
docker-compose up -d

# เข้าใช้ pgAdmin
# เปิด browser ไปที่ http://localhost:5050
# Email: admin@workshop.com
# Password: admin

# เชื่อมต่อ PostgreSQL ใน pgAdmin:
# Host: postgres
# Port: 5432
# Username: workshop
# Password: workshop
# Database: workshop

# หรือใช้ psql ผ่าน command line:
docker exec -it lab05-postgres psql -U workshop

# หยุด containers
docker-compose down

# หยุดและลบ volume (ล้างข้อมูลทั้งหมด)
docker-compose down -v
```

## โครงสร้างฐานข้อมูล (Database Schema)

ใช้ schema แบบ e-commerce ประกอบด้วย 5 ตาราง:

```
categories ──┐
             ├──> products ──┐
customers ──┐                ├──> order_items
            ├──> orders ─────┘
```

| ตาราง (Table) | คำอธิบาย (Description) |
|---|---|
| `categories` | หมวดหมู่สินค้า (Product categories) |
| `products` | สินค้า (Products) - มี FK ไปยัง categories |
| `customers` | ลูกค้า (Customers) |
| `orders` | คำสั่งซื้อ (Orders) - มี FK ไปยัง customers |
| `order_items` | รายการสินค้าในคำสั่งซื้อ (Order line items) - มี FK ไปยัง orders และ products |

## เนื้อหา (Concepts)

---

### 1. Subqueries (คิวรีย่อย)

Subquery คือ query ที่ซ้อนอยู่ภายใน query อื่น สามารถใช้ได้ใน SELECT, FROM, WHERE, HAVING

#### ประเภทของ Subquery

| ประเภท | คำอธิบาย | คืนค่า |
|---|---|---|
| **Scalar Subquery** | คืนค่าเดียว (1 แถว 1 คอลัมน์) | ค่าเดียว เช่น ค่าเฉลี่ย |
| **Column Subquery** | คืนหลายแถว 1 คอลัมน์ | ใช้กับ IN, ANY, ALL |
| **Table Subquery** | คืนหลายแถวหลายคอลัมน์ | ใช้ใน FROM เป็น derived table |
| **Correlated Subquery** | อ้างอิง outer query | ทำงานซ้ำทุกแถวของ outer query |

#### ตัวอย่าง Scalar Subquery

```sql
-- หาสินค้าที่ราคาสูงกว่าค่าเฉลี่ย
SELECT name, price
FROM products
WHERE price > (SELECT AVG(price) FROM products);
```

#### ตัวอย่าง Column Subquery (IN)

```sql
-- หาลูกค้าที่เคยสั่งซื้อ
SELECT name FROM customers
WHERE id IN (SELECT customer_id FROM orders);
```

#### ตัวอย่าง Correlated Subquery

```sql
-- สินค้าที่แพงที่สุดในแต่ละ category
SELECT name, price, category_id
FROM products p
WHERE price = (
    SELECT MAX(price) FROM products
    WHERE category_id = p.category_id
);
```

---

### 2. Common Table Expressions - CTEs (นิพจน์ตารางทั่วไป)

CTE คือ result set ชั่วคราวที่ตั้งชื่อได้ ทำให้ query อ่านง่ายและจัดการได้ดีขึ้น

#### Syntax

```sql
WITH cte_name AS (
    SELECT ...
    FROM ...
    WHERE ...
)
SELECT * FROM cte_name;
```

#### ข้อดีของ CTE

- อ่านง่ายกว่า subquery ที่ซ้อนหลายชั้น
- ใช้ซ้ำได้หลายครั้งใน query เดียวกัน
- สามารถสร้าง CTE หลายตัวต่อกันได้
- รองรับ Recursive CTE สำหรับข้อมูลแบบ hierarchy

#### ตัวอย่าง CTE หลายตัว

```sql
WITH
order_totals AS (
    SELECT order_id, SUM(quantity * unit_price) AS total
    FROM order_items
    GROUP BY order_id
),
customer_totals AS (
    SELECT o.customer_id, SUM(ot.total) AS grand_total
    FROM orders o
    JOIN order_totals ot ON o.id = ot.order_id
    GROUP BY o.customer_id
)
SELECT c.name, ct.grand_total
FROM customers c
JOIN customer_totals ct ON c.id = ct.customer_id
ORDER BY ct.grand_total DESC;
```

#### Recursive CTE

```sql
-- สร้างชุดตัวเลข 1-10
WITH RECURSIVE numbers AS (
    SELECT 1 AS n              -- Base case
    UNION ALL
    SELECT n + 1 FROM numbers  -- Recursive case
    WHERE n < 10               -- Termination condition
)
SELECT n FROM numbers;
```

---

### 3. Aggregate Functions + GROUP BY + HAVING

#### Aggregate Functions ที่ใช้บ่อย

| Function | คำอธิบาย |
|---|---|
| `COUNT(*)` | นับจำนวนแถว |
| `COUNT(DISTINCT col)` | นับจำนวนค่าที่ไม่ซ้ำ |
| `SUM(col)` | ผลรวม |
| `AVG(col)` | ค่าเฉลี่ย |
| `MAX(col)` | ค่าสูงสุด |
| `MIN(col)` | ค่าต่ำสุด |

#### WHERE vs HAVING

```sql
-- WHERE กรอง "ก่อน" GROUP BY
-- HAVING กรอง "หลัง" GROUP BY

SELECT c.name, COUNT(o.id) AS order_count, SUM(oi.quantity * oi.unit_price) AS total
FROM customers c
JOIN orders o ON c.id = o.customer_id
JOIN order_items oi ON o.id = oi.order_id
WHERE o.status = 'completed'       -- กรองก่อน group (เฉพาะ completed)
GROUP BY c.id, c.name
HAVING SUM(oi.quantity * oi.unit_price) > 10000  -- กรองหลัง group (ยอดรวม > 10000)
ORDER BY total DESC;
```

---

### 4. Window Functions (ฟังก์ชันหน้าต่าง)

Window Functions ทำงานคล้าย aggregate functions แต่ **ไม่ยุบแถว** - ทุกแถวยังคงอยู่ และมีค่าที่คำนวณจาก "หน้าต่าง" (window) ของแถวที่เกี่ยวข้อง

#### Syntax

```sql
function_name() OVER (
    [PARTITION BY column]    -- แบ่งกลุ่ม (optional)
    [ORDER BY column]        -- เรียงลำดับ
    [ROWS/RANGE frame]       -- กำหนดขอบเขต (optional)
)
```

#### Window Functions ที่ใช้บ่อย

| Function | คำอธิบาย | ตัวอย่างผลลัพธ์ |
|---|---|---|
| `ROW_NUMBER()` | ลำดับไม่ซ้ำ | 1, 2, 3, 4, 5 |
| `RANK()` | ลำดับ ข้ามเมื่อซ้ำ | 1, 2, 2, 4, 5 |
| `DENSE_RANK()` | ลำดับ ไม่ข้ามเมื่อซ้ำ | 1, 2, 2, 3, 4 |
| `LAG(col, n)` | ดูค่าย้อนหลัง n แถว | ค่าจากแถวก่อน |
| `LEAD(col, n)` | ดูค่าล่วงหน้า n แถว | ค่าจากแถวถัดไป |
| `SUM() OVER` | ผลรวมสะสม | running total |
| `AVG() OVER` | ค่าเฉลี่ยเลื่อน | moving average |

#### ตัวอย่าง ROW_NUMBER vs RANK vs DENSE_RANK

```sql
SELECT
    name,
    price,
    ROW_NUMBER() OVER (ORDER BY price DESC) AS row_num,
    RANK()       OVER (ORDER BY price DESC) AS rank,
    DENSE_RANK() OVER (ORDER BY price DESC) AS dense_rank
FROM products;
```

#### ตัวอย่าง PARTITION BY

```sql
-- อันดับสินค้าขายดีในแต่ละ category
SELECT
    c.name AS category,
    p.name AS product,
    SUM(oi.quantity) AS total_sold,
    ROW_NUMBER() OVER (
        PARTITION BY c.id        -- แบ่งกลุ่มตาม category
        ORDER BY SUM(oi.quantity) DESC  -- เรียงตามยอดขาย
    ) AS rank_in_category
FROM categories c
JOIN products p ON c.id = p.category_id
JOIN order_items oi ON p.id = oi.product_id
GROUP BY c.id, c.name, p.id, p.name;
```

#### ตัวอย่าง LAG/LEAD

```sql
-- เปรียบเทียบยอดขายกับเดือนก่อน
SELECT
    month,
    total_sales,
    LAG(total_sales, 1) OVER (ORDER BY month) AS prev_month,
    total_sales - LAG(total_sales, 1) OVER (ORDER BY month) AS diff
FROM monthly_sales;
```

#### ตัวอย่าง Running Total

```sql
-- ยอดสะสมรายเดือน
SELECT
    month,
    total_sales,
    SUM(total_sales) OVER (ORDER BY month) AS running_total
FROM monthly_sales;
```

---

## แบบฝึกหัด (Exercises)

ไฟล์แบบฝึกหัดอยู่ที่ `exercises/01-exercise.sql` ประกอบด้วย 10 ข้อ:

| ข้อ | หัวข้อ | ระดับ |
|---|---|---|
| 1 | Subquery - สินค้าราคาสูงกว่าค่าเฉลี่ย | พื้นฐาน |
| 2 | Subquery in WHERE - ลูกค้าที่ซื้อ category ที่กำหนด | พื้นฐาน |
| 3 | Correlated Subquery - สินค้าแพงสุดในแต่ละ category | ปานกลาง |
| 4 | CTE - สรุปยอดขายรายเดือน | ปานกลาง |
| 5 | Recursive CTE - สร้างชุดเดือนครบ (ไม่มียอดก็แสดง 0) | ขั้นสูง |
| 6 | GROUP BY + HAVING - ลูกค้ายอดซื้อรวมมากกว่า 10,000 | พื้นฐาน |
| 7 | ROW_NUMBER - อันดับสินค้าขายดีในแต่ละ category | ปานกลาง |
| 8 | RANK / DENSE_RANK - อันดับลูกค้าตามยอดซื้อ | ปานกลาง |
| 9 | LAG / LEAD - เปรียบเทียบยอดขายรายเดือน | ปานกลาง |
| 10 | SUM() OVER - running total ยอดขายสะสม | ปานกลาง |

## Tips

- ลองเขียนเองก่อนดู hint ในไฟล์แบบฝึกหัด
- รัน query ใน pgAdmin เพื่อดูผลลัพธ์
- ลองเปลี่ยน PARTITION BY, ORDER BY ดูผลที่แตกต่าง
- เปรียบเทียบ subquery กับ JOIN ว่าแบบไหนอ่านง่ายกว่า
- ใช้ `EXPLAIN ANALYZE` ดู query plan เพื่อเปรียบเทียบประสิทธิภาพ
