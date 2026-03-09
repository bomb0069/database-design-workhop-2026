# Lab 06: Indexing & Performance - ดัชนีและประสิทธิภาพ

## วัตถุประสงค์ (Objectives)

- เข้าใจว่า Index (ดัชนี) คืออะไร และทำงานอย่างไร
- เรียนรู้ประเภทของ Index ใน PostgreSQL: B-tree, Hash, GIN, GiST
- ใช้ `EXPLAIN ANALYZE` อ่าน Query Plan เพื่อวิเคราะห์ประสิทธิภาพ
- เปรียบเทียบประสิทธิภาพก่อนและหลังการสร้าง Index ด้วยข้อมูล 100,000+ แถว
- เข้าใจ Trade-offs ของการใช้ Index: อ่านเร็วขึ้น แต่เขียนช้าลง และใช้พื้นที่เพิ่ม

## สิ่งที่ต้องมี (Prerequisites)

- [Docker](https://www.docker.com/) และ [Docker Compose](https://docs.docker.com/compose/) ติดตั้งบนเครื่องเรียบร้อยแล้ว
- ผ่าน Lab 01-05 มาแล้ว หรือมีพื้นฐาน SQL ระดับกลาง

## เริ่มต้นใช้งาน

### 1. เปิด Services ทั้งหมด

```bash
docker-compose up -d
```

คำสั่งนี้จะเปิด:
- **PostgreSQL 17** บน port `5432`
- **pgAdmin 4** บน port `5050`

> **หมายเหตุ:** การเริ่มต้นครั้งแรกอาจใช้เวลา 1-2 นาที เนื่องจากต้อง seed ข้อมูล 300,000 แถว (products 100,000 + orders 200,000)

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
- เปิดไฟล์ `exercises/01-exercise.sql` แล้วรัน query ทีละข้อ

---

## Index (ดัชนี) คืออะไร?

### เปรียบเทียบกับดัชนีหนังสือ (Book Index Analogy)

ลองนึกภาพว่าคุณมีหนังสือ 1,000 หน้า และต้องการหาเนื้อหาเกี่ยวกับ "Database Normalization":

- **ไม่มี Index (Sequential Scan):** คุณต้องอ่านทีละหน้าตั้งแต่หน้า 1 ไปจนกว่าจะเจอ -- ช้ามาก!
- **มี Index (Index Scan):** คุณเปิดไปที่ดัชนีท้ายเล่ม หาคำว่า "Database Normalization" แล้วเห็นว่าอยู่หน้า 342, 567 -- เร็วกว่ามาก!

**Database Index ทำงานแบบเดียวกัน** -- มันสร้างโครงสร้างข้อมูลพิเศษที่ช่วยให้ฐานข้อมูลค้นหาข้อมูลได้เร็วขึ้น โดยไม่ต้องอ่านทุกแถว (row) ในตาราง

### ไม่มี Index vs มี Index

```
ไม่มี Index (Seq Scan):        มี Index (Index Scan):
┌─────────────────────┐        ┌──────────┐
│ อ่านทุกแถว ทีละแถว    │        │  Index    │
│ แถวที่ 1 ❌           │        │ Auto → 3 │
│ แถวที่ 2 ❌           │        │ Books → 1│──→ ตรงไปที่แถวที่ต้องการ
│ แถวที่ 3 ✅ (เจอแล้ว!) │        │ Elec → 2 │
│ แถวที่ 4 ❌           │        │ Food → 4 │
│ ...                  │        └──────────┘
│ แถวที่ 100,000 ❌     │
└─────────────────────┘
เวลา: ~50ms                   เวลา: ~1ms
```

---

## ประเภทของ Index ใน PostgreSQL

### 1. B-tree Index (ค่าเริ่มต้น)

```sql
CREATE INDEX idx_name ON table(column);
-- หรือระบุ B-tree อย่างชัดเจน:
CREATE INDEX idx_name ON table USING BTREE(column);
```

- **โครงสร้าง:** Balanced Tree -- ข้อมูลเรียงลำดับในโครงสร้างต้นไม้
- **เหมาะกับ:** การเปรียบเทียบ `=`, `<`, `>`, `<=`, `>=`, `BETWEEN`, `IN`, `LIKE 'prefix%'`
- **ใช้บ่อยที่สุด:** เป็น Index ประเภทค่าเริ่มต้นของ PostgreSQL
- **ตัวอย่าง:** ค้นหาสินค้าตามราคา, ค้นหาตามวันที่

### 2. Hash Index

```sql
CREATE INDEX idx_name ON table USING HASH(column);
```

- **โครงสร้าง:** Hash Table -- แปลงค่าเป็น hash แล้วค้นหาตรง
- **เหมาะกับ:** การเปรียบเทียบ `=` เท่านั้น (equality comparison)
- **ไม่เหมาะกับ:** การเรียงลำดับ, range query (`<`, `>`, `BETWEEN`)
- **ตัวอย่าง:** ค้นหาด้วย email ที่ตรงกันพอดี

### 3. GIN Index (Generalized Inverted Index)

```sql
CREATE INDEX idx_name ON table USING GIN(column);
```

- **โครงสร้าง:** Inverted Index -- เก็บรายการ "ค่า → แถวที่มีค่านี้"
- **เหมาะกับ:** Array (`@>`), JSONB, Full-Text Search (`tsvector`)
- **ตัวอย่าง:** ค้นหาสินค้าที่มี tag 'sale' จาก array ของ tags

### 4. GiST Index (Generalized Search Tree)

```sql
CREATE INDEX idx_name ON table USING GIST(column);
```

- **โครงสร้าง:** Search Tree ที่ยืดหยุ่น -- รองรับข้อมูลหลากหลายประเภท
- **เหมาะกับ:** ข้อมูลเชิงพื้นที่ (Geometry/Geography), Range types, Full-Text Search
- **ตัวอย่าง:** ค้นหาร้านค้าในรัศมี 5 กิโลเมตร

### สรุปเปรียบเทียบ

| ประเภท | เหมาะกับ Operator | ใช้กับข้อมูลแบบ | ข้อดี |
|--------|-------------------|------------------|-------|
| **B-tree** | `=`, `<`, `>`, `BETWEEN`, `LIKE 'x%'` | ตัวเลข, ข้อความ, วันที่ | ใช้ได้หลากหลาย, ค่าเริ่มต้น |
| **Hash** | `=` | ค่าที่เทียบตรง | เร็วมากสำหรับ equality |
| **GIN** | `@>`, `?`, `@@` | Array, JSONB, tsvector | เร็วสำหรับข้อมูลหลายค่า |
| **GiST** | `<<`, `>>`, `@>`, `<->` | Geometry, Range | รองรับข้อมูลซับซ้อน |

---

## EXPLAIN ANALYZE: อ่าน Query Plan

`EXPLAIN ANALYZE` เป็นเครื่องมือสำคัญสำหรับวิเคราะห์ว่า PostgreSQL ประมวลผล query อย่างไร

### วิธีใช้

```sql
EXPLAIN ANALYZE SELECT * FROM products WHERE category = 'Electronics';
```

### วิธีอ่านผลลัพธ์

```
Seq Scan on products  (cost=0.00..2541.00 rows=10023 width=157) (actual time=0.015..18.432 rows=9987 loops=1)
  Filter: ((category)::text = 'Electronics'::text)
  Rows Removed by Filter: 90013
Planning Time: 0.089 ms
Execution Time: 19.012 ms
```

| ส่วน | ความหมาย |
|------|----------|
| **Seq Scan** | วิธีค้นหา -- Sequential Scan อ่านทุกแถว |
| **cost=0.00..2541.00** | ต้นทุนโดยประมาณ (ยิ่งสูงยิ่งช้า) |
| **rows=10023** | จำนวนแถวที่คาดว่าจะได้ |
| **actual time=0.015..18.432** | เวลาจริงที่ใช้ (มิลลิวินาที) |
| **rows=9987** | จำนวนแถวจริงที่ได้ |
| **Rows Removed by Filter** | จำนวนแถวที่ถูกกรองออก (อ่านแล้วแต่ไม่ตรงเงื่อนไข) |
| **Execution Time** | เวลารวมที่ใช้ทั้งหมด |

### ประเภท Scan ที่พบบ่อย

- **Seq Scan** -- อ่านทุกแถว (ช้าเมื่อตารางใหญ่)
- **Index Scan** -- ใช้ Index ค้นหาแล้วไปอ่านข้อมูลจริง (เร็ว)
- **Index Only Scan** -- ใช้ข้อมูลจาก Index อย่างเดียว ไม่ต้องไปอ่านตาราง (เร็วที่สุด)
- **Bitmap Index Scan** -- ใช้ Index สร้าง bitmap แล้วอ่านข้อมูลเป็นกลุ่ม (เร็ว, ใช้กับข้อมูลจำนวนมาก)

---

## เมื่อไรควรสร้าง Index (และเมื่อไรไม่ควร)

### ควรสร้าง Index เมื่อ

- คอลัมน์ถูกใช้ใน `WHERE` clause บ่อย ๆ
- คอลัมน์ถูกใช้ใน `JOIN` condition
- คอลัมน์ถูกใช้ใน `ORDER BY` บ่อย ๆ
- ตารางมีข้อมูลจำนวนมาก (หลายพันแถวขึ้นไป)
- Query เลือกข้อมูลเพียงส่วนน้อยจากตาราง (selectivity สูง)

### ไม่ควรสร้าง Index เมื่อ

- ตารางมีข้อมูลน้อย (ไม่กี่ร้อยแถว) -- Seq Scan อาจเร็วกว่า
- คอลัมน์มีค่าซ้ำกันมาก (low cardinality) เช่น Boolean
- ตารางที่มีการ INSERT/UPDATE/DELETE บ่อยมาก -- Index ทำให้การเขียนช้าลง
- คอลัมน์ที่ไม่ค่อยถูกใช้ใน query

### Trade-offs ของ Index

```
ข้อดี                          ข้อเสีย
✅ SELECT เร็วขึ้นมาก           ❌ INSERT ช้าลง (ต้องอัปเดต Index)
✅ JOIN เร็วขึ้น                ❌ UPDATE ช้าลง (ต้องอัปเดต Index)
✅ ORDER BY เร็วขึ้น            ❌ DELETE ช้าลง (ต้องอัปเดต Index)
                               ❌ ใช้พื้นที่ดิสก์เพิ่มเติม
```

---

## Composite Index (ดัชนีหลายคอลัมน์)

### ลำดับคอลัมน์สำคัญ!

```sql
CREATE INDEX idx_orders_date_status ON orders(order_date, status);
```

Index นี้จะช่วย query ที่ใช้:
- `WHERE order_date = '...'` -- ใช้ Index ได้ (คอลัมน์แรก)
- `WHERE order_date = '...' AND status = '...'` -- ใช้ Index ได้ (ทั้งสองคอลัมน์)
- `WHERE status = '...'` -- **ใช้ Index ไม่ได้!** (ข้ามคอลัมน์แรก)

ให้นึกเปรียบเทียบกับสมุดโทรศัพท์ที่เรียงตาม "นามสกุล, ชื่อ":
- ค้นหาด้วยนามสกุลได้ (คอลัมน์แรก)
- ค้นหาด้วยนามสกุล + ชื่อได้ (ทั้งสองคอลัมน์)
- ค้นหาด้วยชื่ออย่างเดียวไม่ได้ (ข้ามคอลัมน์แรก)

---

## แบบฝึกหัด

เปิดไฟล์ `exercises/01-exercise.sql` แล้วทำแบบฝึกหัดตามลำดับ:

1. **EXPLAIN ANALYZE ก่อนสร้าง Index** -- ดู Seq Scan และจับเวลา
2. **สร้าง B-tree Index** -- บน category
3. **EXPLAIN ANALYZE หลังสร้าง Index** -- เปรียบเทียบ Index Scan กับ Seq Scan
4. **สร้าง Composite Index** -- บน orders(order_date, status)
5. **ทดสอบ Composite Index** -- ดูว่าลำดับคอลัมน์มีผลอย่างไร
6. **สร้าง GIN Index** -- สำหรับ array tags
7. **ค้นหาด้วย GIN Index** -- ใช้ @> operator
8. **เปรียบเทียบ performance** -- ก่อนและหลัง Index บน customer_email
9. **ตรวจสอบขนาด Index** -- ดู trade-off ด้านพื้นที่
10. **แสดงรายการ Index ทั้งหมด** -- ใช้ pg_indexes
11. **ลบ Index** -- ดูการเปลี่ยนแปลงของ performance

คัดลอก SQL จากไฟล์แบบฝึกหัดไปรันใน **pgAdmin Query Tool** ทีละข้อ เพื่อเปรียบเทียบผลลัพธ์

---

## ปิด Services

```bash
docker-compose down
```

หากต้องการลบ volume (ข้อมูลทั้งหมด) ด้วย:

```bash
docker-compose down -v
```
