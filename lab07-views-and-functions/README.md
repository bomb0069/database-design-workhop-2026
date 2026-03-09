# Lab 07: Views & Functions - วิว ฟังก์ชัน และทริกเกอร์

## วัตถุประสงค์

- เข้าใจ **View** (วิว) และ **Materialized View** (วิวที่ถูกบันทึกไว้) ใน PostgreSQL
- เรียนรู้การสร้าง **Function** (ฟังก์ชัน) ด้วย PL/pgSQL
- เข้าใจ **Trigger** (ทริกเกอร์) และกรณีใช้งานจริง
- ฝึกสร้าง View, Function, Trigger ด้วยตนเอง

## สิ่งที่ต้องมี (Prerequisites)

- [Docker](https://www.docker.com/) และ [Docker Compose](https://docs.docker.com/compose/) ติดตั้งบนเครื่องเรียบร้อยแล้ว
- เข้าใจ SQL พื้นฐาน (SELECT, INSERT, UPDATE, DELETE, JOIN)

## เริ่มต้นใช้งาน

### 1. เปิด Services ทั้งหมด

```bash
docker-compose up -d
```

คำสั่งนี้จะเปิด:
- **PostgreSQL 17** บน port `5432`
- **pgAdmin 4** บน port `5050`

### 2. เชื่อมต่อผ่าน pgAdmin

1. เปิดเบราว์เซอร์ไปที่ [http://localhost:5050](http://localhost:5050)
2. เข้าสู่ระบบด้วย:
   - **Email:** `admin@workshop.com`
   - **Password:** `admin`
3. เพิ่ม Server ใหม่:
   - คลิกขวาที่ **Servers** > **Register** > **Server...**
   - แท็บ **General**: ตั้งชื่อ เช่น `Workshop`
   - แท็บ **Connection**:
     - **Host name/address:** `postgres` (ใช้ชื่อ service ใน Docker network)
     - **Port:** `5432`
     - **Maintenance database:** `workshop`
     - **Username:** `workshop`
     - **Password:** `workshop`
   - กด **Save**

### 3. รัน SQL Query

- ใน pgAdmin คลิกที่ **Tools** > **Query Tool**
- เขียน SQL query แล้วกด **Execute** (ปุ่มสามเหลี่ยม หรือ F5)

---

## แนวคิดหลัก (Key Concepts)

### 1. View (วิว)

**View** คือ Virtual Table (ตารางเสมือน) ที่ถูกสร้างจาก SQL query ไม่ได้เก็บข้อมูลจริง แต่จะรัน query ทุกครั้งที่ถูกเรียกใช้

```sql
CREATE VIEW v_product_summary AS
SELECT p.id, p.name, p.price, c.name AS category_name
FROM products p
LEFT JOIN categories c ON p.category_id = c.id;
```

**ข้อดี:**
- ซ่อน query ที่ซับซ้อน (Abstraction) ทำให้เรียกใช้ง่าย
- ข้อมูล up-to-date เสมอ เพราะรัน query จริงทุกครั้ง
- ควบคุมสิทธิ์การเข้าถึงข้อมูลได้ (Security)

**ข้อเสีย:**
- อาจช้ากว่าถ้า query ซับซ้อนมาก เพราะต้องรันใหม่ทุกครั้ง

### 2. Materialized View (มุมมองที่ถูกบันทึกไว้)

**Materialized View** คล้าย View แต่ **เก็บผลลัพธ์ไว้จริง** บน disk ทำให้ query เร็วขึ้น แต่ต้อง REFRESH เพื่ออัปเดตข้อมูล

```sql
CREATE MATERIALIZED VIEW mv_monthly_sales AS
SELECT DATE_TRUNC('month', o.order_date) AS month,
       COUNT(DISTINCT o.id) AS total_orders,
       SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM orders o
JOIN order_items oi ON o.id = oi.order_id
GROUP BY DATE_TRUNC('month', o.order_date);

-- อัปเดตข้อมูล
REFRESH MATERIALIZED VIEW mv_monthly_sales;
```

**ข้อดี:**
- เร็วมากเพราะอ่านจากข้อมูลที่คำนวณไว้แล้ว
- เหมาะกับ report ที่ไม่ต้องการข้อมูล real-time

**ข้อเสีย:**
- ข้อมูลอาจไม่ up-to-date (Stale Data) จนกว่าจะ REFRESH
- ใช้พื้นที่ disk เพิ่มเติม

### View vs Materialized View

| คุณสมบัติ | View | Materialized View |
|-----------|------|-------------------|
| เก็บข้อมูลจริง | ไม่ (Virtual Table) | ใช่ (Physical Storage) |
| ข้อมูล up-to-date | เสมอ | ต้อง REFRESH |
| ความเร็ว | ช้ากว่า (รัน query ทุกครั้ง) | เร็วกว่า (อ่านจากที่เก็บ) |
| ใช้พื้นที่ disk | ไม่ | ใช่ |
| เหมาะกับ | ข้อมูลที่ต้อง real-time | Report, Dashboard, Analytics |

### 3. PL/pgSQL Function (ฟังก์ชัน)

**PL/pgSQL** เป็นภาษา procedural ของ PostgreSQL ใช้เขียน Function ที่มี logic ซับซ้อน เช่น ตัวแปร, เงื่อนไข, วนลูป

```sql
CREATE OR REPLACE FUNCTION get_order_total(p_order_id INTEGER)
RETURNS DECIMAL(10,2) AS $$
DECLARE
    v_total DECIMAL(10,2);
BEGIN
    SELECT SUM(quantity * unit_price) INTO v_total
    FROM order_items WHERE order_id = p_order_id;
    RETURN COALESCE(v_total, 0);
END;
$$ LANGUAGE plpgsql;
```

**โครงสร้างของ PL/pgSQL Function:**
- `DECLARE` -- ประกาศตัวแปร (Variable Declaration)
- `BEGIN ... END` -- ส่วนของ logic (Function Body)
- `$$` -- Dollar Quoting (ใช้แทนเครื่องหมายคำพูด)
- `LANGUAGE plpgsql` -- ระบุภาษาที่ใช้

**กรณีใช้งาน:**
- คำนวณค่าที่ซับซ้อน (เช่น ยอดรวม, ส่วนลด)
- Encapsulate business logic ที่ใช้บ่อย
- Validation ข้อมูลก่อนบันทึก

### 4. Trigger (ทริกเกอร์)

**Trigger** คือกลไกที่ทำงานอัตโนมัติเมื่อเกิดเหตุการณ์ (Event) บนตาราง เช่น INSERT, UPDATE, DELETE

```sql
-- สร้าง Trigger Function
CREATE OR REPLACE FUNCTION update_stock_after_order()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE products SET stock_quantity = stock_quantity - NEW.quantity
    WHERE id = NEW.product_id;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- สร้าง Trigger
CREATE TRIGGER trg_update_stock
    AFTER INSERT ON order_items
    FOR EACH ROW
    EXECUTE FUNCTION update_stock_after_order();
```

**ประเภทของ Trigger:**
- `BEFORE` -- ทำงานก่อนเหตุการณ์ (สามารถแก้ไขข้อมูลก่อนบันทึก)
- `AFTER` -- ทำงานหลังเหตุการณ์ (เหมาะสำหรับ logging, cascade update)
- `FOR EACH ROW` -- ทำงานทุกแถวที่ได้รับผลกระทบ
- `FOR EACH STATEMENT` -- ทำงานครั้งเดียวต่อ statement

**ตัวแปรพิเศษใน Trigger:**
- `NEW` -- ข้อมูลแถวใหม่ (สำหรับ INSERT, UPDATE)
- `OLD` -- ข้อมูลแถวเดิม (สำหรับ UPDATE, DELETE)
- `TG_OP` -- ชื่อ operation ('INSERT', 'UPDATE', 'DELETE')

**กรณีใช้งานที่พบบ่อย:**
- Audit Log -- บันทึกประวัติการเปลี่ยนแปลงข้อมูล
- Auto Update -- อัปเดต updated_at อัตโนมัติ
- Stock Management -- ลดสต็อกอัตโนมัติเมื่อมีคำสั่งซื้อ
- Data Validation -- ตรวจสอบข้อมูลก่อนบันทึก

---

## โครงสร้างฐานข้อมูลใน Lab นี้

### ตาราง (Tables)
- `categories` -- หมวดหมู่สินค้า
- `products` -- สินค้า
- `customers` -- ลูกค้า
- `orders` -- คำสั่งซื้อ
- `order_items` -- รายการสินค้าในคำสั่งซื้อ
- `audit_log` -- บันทึกการเปลี่ยนแปลงข้อมูล

### วิว (Views)
- `v_product_summary` -- แสดงสินค้าพร้อมชื่อหมวดหมู่
- `v_order_details` -- แสดงรายละเอียดคำสั่งซื้อทั้งหมด

### Materialized View
- `mv_monthly_sales` -- สรุปยอดขายรายเดือน

### ฟังก์ชัน (Functions)
- `get_order_total(order_id)` -- คำนวณยอดรวมของคำสั่งซื้อ
- `update_stock_after_order()` -- ลดสต็อกอัตโนมัติ (Trigger Function)
- `log_product_changes()` -- บันทึกการเปลี่ยนแปลงสินค้า (Trigger Function)
- `update_timestamp()` -- อัปเดต updated_at อัตโนมัติ (Trigger Function)

### ทริกเกอร์ (Triggers)
- `trg_update_stock` -- ลดสต็อกเมื่อเพิ่ม order_item
- `trg_audit_products` -- บันทึก audit log เมื่อแก้ไขสินค้า
- `trg_update_timestamp` -- อัปเดต updated_at เมื่อแก้ไขสินค้า

---

## แบบฝึกหัด

เปิดไฟล์ `exercises/01-exercise.sql` แล้วทำแบบฝึกหัดตามลำดับ:

1. **Query Views** -- ดึงข้อมูลจาก View เหมือนตารางปกติ
2. **Use Function** -- เรียกใช้ฟังก์ชัน get_order_total
3. **Materialized View** -- ทดสอบ REFRESH MATERIALIZED VIEW
4. **Audit Trigger** -- อัปเดตสินค้าแล้วตรวจสอบ audit_log
5. **Stock Trigger** -- เพิ่ม order_item แล้วตรวจสอบว่าสต็อกลด
6. **Create View** -- สร้าง View ใหม่: ลูกค้าที่ใช้จ่ายมากที่สุด
7. **Create Function** -- สร้างฟังก์ชัน: ตรวจสอบสต็อกสินค้า
8. **Performance** -- เปรียบเทียบ View vs Materialized View ด้วย EXPLAIN ANALYZE

คัดลอก SQL จากไฟล์แบบฝึกหัดไปรันใน **pgAdmin Query Tool** เพื่อดูผลลัพธ์

---

## ปิด Services

```bash
docker-compose down
```

หากต้องการลบ volume (ข้อมูลทั้งหมด) ด้วย:

```bash
docker-compose down -v
```
