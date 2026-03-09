# Lab 04: One-to-One Relationship & Normalization

## วัตถุประสงค์ (Objectives)

- เข้าใจความสัมพันธ์แบบ **One-to-One** (หนึ่งต่อหนึ่ง) และกรณีใช้งาน
- เข้าใจหลักการ **Normalization** (การทำให้เป็นบรรทัดฐาน) ตั้งแต่ 1NF, 2NF จนถึง 3NF
- เข้าใจปัญหาของ **Denormalization**: Update Anomaly, Insert Anomaly, Delete Anomaly
- สามารถเปรียบเทียบข้อดี-ข้อเสียระหว่าง Normalized กับ Denormalized design

---

## เตรียมตัวก่อนเริ่ม (Setup)

```bash
# เริ่มต้น containers
docker compose up -d

# เชื่อมต่อ PostgreSQL ผ่าน CLI
docker exec -it lab04-postgres psql -U workshop -d workshop

# หรือใช้ pgAdmin ผ่าน browser
# http://localhost:5050
# Email: admin@workshop.com
# Password: admin
```

**pgAdmin connection settings:**
| Field    | Value         |
|----------|---------------|
| Host     | postgres      |
| Port     | 5432          |
| Username | workshop      |
| Password | workshop      |
| Database | workshop      |

---

## One-to-One Relationship (ความสัมพันธ์แบบหนึ่งต่อหนึ่ง)

### ER Diagram

```
┌──────────────┐          ┌──────────────────┐
│    users     │          │  user_profiles   │
├──────────────┤          ├──────────────────┤
│ id (PK)      │──── 1:1 ──│ id (PK)          │
│ username     │          │ user_id (FK, UQ) │
│ email        │          │ first_name       │
│ password_hash│          │ last_name        │
│ is_active    │          │ phone            │
│ created_at   │          │ address          │
└──────────────┘          │ date_of_birth    │
                          │ avatar_url       │
                          │ updated_at       │
                          └──────────────────┘
```

### One-to-One คืออะไร?

**One-to-One Relationship** คือความสัมพันธ์ที่ record 1 แถวในตาราง A เชื่อมโยงกับ record **เพียง 1 แถว** ในตาราง B และในทางกลับกัน

ในตัวอย่างนี้:
- **User 1 คน** มี **Profile ได้ 1 อัน** เท่านั้น
- **Profile 1 อัน** เป็นของ **User 1 คน** เท่านั้น

### วิธีสร้าง One-to-One ใน SQL

ใช้ `UNIQUE` constraint บน Foreign Key column:

```sql
CREATE TABLE user_profiles (
    id SERIAL PRIMARY KEY,
    user_id INTEGER UNIQUE NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    -- UNIQUE ทำให้ user_id ซ้ำไม่ได้ → 1 user มีได้แค่ 1 profile
    ...
);
```

### เมื่อไหร่ควรใช้ One-to-One?

| กรณีใช้งาน (Use Case) | ตัวอย่าง |
|----------------------|---------|
| **แยกข้อมูลที่ sensitive** | แยก password, token ออกจากข้อมูลทั่วไป |
| **แยกข้อมูลที่ไม่ค่อยใช้** | Profile details ที่ไม่ต้อง query บ่อย |
| **แยกข้อมูลที่เปลี่ยนบ่อย** | แยก settings ที่ update บ่อยจากข้อมูลหลัก |
| **Table ใหญ่เกินไป** | แยก column ที่มีข้อมูลขนาดใหญ่ (TEXT, BLOB) |
| **Optional data** | ข้อมูลที่ไม่จำเป็นต้องมีทุก record |

---

## Normalization (การทำให้เป็นบรรทัดฐาน)

**Normalization** คือกระบวนการจัดโครงสร้างฐานข้อมูลเพื่อ**ลดความซ้ำซ้อน**ของข้อมูลและ**ป้องกันปัญหา** (anomalies) ต่าง ๆ

### First Normal Form (1NF)

**กฎ:** แต่ละ column ต้องเก็บค่า**เดียว** (atomic value) ไม่เก็บหลายค่าใน column เดียว

```
BAD (ไม่เป็น 1NF):
| name    | phones                      |
|---------|-----------------------------|
| สมชาย   | 081-111-1111, 082-222-2222  |   ← เก็บ 2 เบอร์ใน column เดียว

GOOD (เป็น 1NF):
| name    | phone        |
|---------|--------------|
| สมชาย   | 081-111-1111 |
| สมชาย   | 082-222-2222 |
```

หรือดีกว่า: แยกเป็นตาราง phones ต่างหาก

### Second Normal Form (2NF)

**กฎ:** ต้องเป็น 1NF + ทุก non-key column ต้องขึ้นอยู่กับ **Primary Key ทั้งหมด** (ไม่ใช่แค่บางส่วน)

```
BAD (ไม่เป็น 2NF):
PK = (student_id, course_id)
| student_id | course_id | student_name | grade |
|------------|-----------|--------------|-------|
| 1          | 101       | สมชาย        | A     |

student_name ขึ้นอยู่กับแค่ student_id (ส่วนหนึ่งของ PK) → ไม่เป็น 2NF

GOOD (เป็น 2NF): แยกเป็น 2 ตาราง
students: | student_id | student_name |
enrollments: | student_id | course_id | grade |
```

### Third Normal Form (3NF)

**กฎ:** ต้องเป็น 2NF + ไม่มี **transitive dependency** (non-key column ไม่ขึ้นอยู่กับ non-key column อื่น)

```
BAD (ไม่เป็น 3NF):
| order_id | product_id | product_name | product_category |
|----------|------------|--------------|------------------|
| 1        | 101        | หูฟัง         | อิเล็กทรอนิกส์     |

product_name และ product_category ขึ้นอยู่กับ product_id (ไม่ใช่ order_id)
→ transitive dependency → ไม่เป็น 3NF

GOOD (เป็น 3NF): แยกเป็นตาราง products
orders:   | order_id | product_id |
products: | product_id | product_name | category_id |
categories: | category_id | category_name |
```

---

## Anomalies (ปัญหาของข้อมูลที่ไม่ Normalize)

### 1. Update Anomaly (ปัญหาการอัปเดต)

เมื่อข้อมูลเดียวกันถูกเก็บหลายที่ การ update ต้องทำ**ทุกที่** ถ้าพลาดแม้แต่ที่เดียว ข้อมูลจะ**ไม่สอดคล้อง** (inconsistent)

```
ตัวอย่าง: เปลี่ยนเบอร์โทร สมชาย

Denormalized: ต้อง update 3 แถว (ทุกแถวที่มีชื่อ สมชาย)
→ ถ้าพลาดแถวที่ 3 → เบอร์โทรไม่ตรงกัน!

Normalized: update แค่ 1 แถว ในตาราง customers
→ ถูกต้องทันที ทุก query ที่ JOIN มาจะได้เบอร์ใหม่
```

### 2. Insert Anomaly (ปัญหาการเพิ่มข้อมูล)

ไม่สามารถเพิ่มข้อมูลบางอย่างได้ ถ้าไม่มีข้อมูลอื่นประกอบ

```
ตัวอย่าง: เพิ่มสินค้าใหม่ แต่ยังไม่มีใครสั่งซื้อ

Denormalized: เพิ่มไม่ได้! เพราะต้องใส่ customer_name, customer_email ด้วย
→ จะใส่ NULL? หรือใส่ข้อมูลปลอม? ทั้งสองทางไม่ดี

Normalized: เพิ่มได้เลย! INSERT INTO products (...) VALUES (...);
→ ไม่ต้องมี order หรือ customer ก็เพิ่มสินค้าได้
```

### 3. Delete Anomaly (ปัญหาการลบข้อมูล)

เมื่อลบข้อมูลหนึ่ง อาจทำให้ข้อมูลอื่นที่เกี่ยวข้อง**หายไปด้วย** โดยไม่ตั้งใจ

```
ตัวอย่าง: ลบคำสั่งซื้อของ ประวิทย์ ออกทั้งหมด

Denormalized: ข้อมูลสินค้า "แป้นพิมพ์ไร้สาย" อาจหายไปด้วย!
(ถ้ามีเฉพาะในคำสั่งซื้อของประวิทย์)

Normalized: ลบได้อย่างปลอดภัย
DELETE FROM orders WHERE customer_id = 3;
→ ข้อมูลสินค้าในตาราง products ยังอยู่ครบ!
```

---

## Trade-offs: Normalization vs Denormalization

| ด้าน | Normalized | Denormalized |
|------|-----------|-------------|
| **ความซ้ำซ้อน** | น้อย (ข้อมูลเก็บที่เดียว) | มาก (ข้อมูลซ้ำหลายที่) |
| **ความสอดคล้อง** | สูง (update ที่เดียว) | ต่ำ (ต้อง update หลายที่) |
| **การ query** | ต้อง JOIN หลายตาราง | query ง่าย ไม่ต้อง JOIN |
| **ประสิทธิภาพ read** | ช้ากว่า (ต้อง JOIN) | เร็วกว่า (ข้อมูลอยู่ที่เดียว) |
| **ประสิทธิภาพ write** | เร็วกว่า (update ที่เดียว) | ช้ากว่า (update หลายที่) |
| **พื้นที่จัดเก็บ** | ใช้น้อยกว่า | ใช้มากกว่า |
| **ความยืดหยุ่น** | สูง (เปลี่ยนโครงสร้างง่าย) | ต่ำ (เปลี่ยนยาก) |

### เมื่อไหร่ควร Denormalize?

- เมื่อต้องการ **read performance** สูง (เช่น reporting, analytics)
- เมื่อข้อมูลไม่ค่อย **update** (เช่น log data, historical records)
- เมื่อใช้ **caching** หรือ **materialized views** แทน denormalized table จริง
- ระบบที่ **read-heavy** มากกว่า write-heavy

> **Best Practice:** เริ่มต้นด้วย Normalized design เสมอ แล้วค่อย denormalize เมื่อพิสูจน์ได้ว่า performance เป็นปัญหาจริง

---

## ER Diagram: Normalized Order System

```
┌────────────┐       ┌────────────┐       ┌──────────────┐
│ categories │       │  products  │       │  order_items  │
├────────────┤       ├────────────┤       ├──────────────┤
│ id (PK)    │◄──┐   │ id (PK)    │◄──┐   │ id (PK)      │
│ name       │   └───│ category_id│   └───│ product_id   │
└────────────┘       │ name       │       │ order_id     │──┐
                     │ price      │       │ quantity     │  │
                     └────────────┘       │ unit_price   │  │
                                          └──────────────┘  │
┌────────────┐       ┌────────────┐       ┌──────────────┐  │
│ customers  │       │ addresses  │       │   orders     │  │
├────────────┤       ├────────────┤       ├──────────────┤  │
│ id (PK)    │◄──┐   │ id (PK)    │◄──┐   │ id (PK)      │◄─┘
│ name       │   ├───│ customer_id│   └───│ address_id   │
│ email      │   │   │ address_line│      │ customer_id  │──┐
│ phone      │   │   │ city       │       │ order_date   │  │
│ created_at │   │   │ postal_code│       │ status       │  │
└────────────┘   │   │ is_default │       └──────────────┘  │
                 │   └────────────┘                         │
                 └──────────────────────────────────────────┘
```

---

## แบบฝึกหัด (Exercises)

เปิดไฟล์ `exercises/01-exercise.sql` แล้วทำตามโจทย์:

1. **One-to-One JOIN** - ดึงข้อมูล users พร้อม profiles
2. **Active users** - ดึงเฉพาะ users ที่ active พร้อม profile
3. **เปรียบเทียบ query** - ดึงข้อมูลเดียวกันจาก denormalized vs normalized tables
4. **Update Anomaly** - เปลี่ยนเบอร์โทรลูกค้า แล้วเปรียบเทียบทั้ง 2 แบบ
5. **Insert Anomaly** - เพิ่มสินค้าใหม่ที่ยังไม่มีคำสั่งซื้อ
6. **Delete Anomaly** - ลบคำสั่งซื้อ แล้วดูว่าข้อมูลอะไรหายบ้าง
7. **Normalized update** - update ราคาสินค้า เปรียบเทียบทั้ง 2 แบบ
8. **ฝึก Normalize** - ออกแบบตารางจาก denormalized table ที่ให้มา

---

## ปิดท้าย (Cleanup)

```bash
# หยุด containers
docker compose down

# หยุดและลบ volume (ลบข้อมูลทั้งหมด)
docker compose down -v
```
