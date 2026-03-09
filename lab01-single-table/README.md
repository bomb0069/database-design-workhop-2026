# Lab 01: Single Table Design - ออกแบบตารางเดียว

## วัตถุประสงค์

- เข้าใจการออกแบบตาราง (Table) เบื้องต้นใน Relational Database
- เรียนรู้ Data Types ที่ใช้บ่อยใน PostgreSQL
- เข้าใจ Constraints ต่าง ๆ เช่น PRIMARY KEY, NOT NULL, UNIQUE, CHECK, DEFAULT
- ฝึกเขียน SQL พื้นฐาน: SELECT, INSERT, UPDATE, DELETE
- ใช้งาน pgAdmin ในการจัดการฐานข้อมูล

## สิ่งที่ต้องมี (Prerequisites)

- [Docker](https://www.docker.com/) และ [Docker Compose](https://docs.docker.com/compose/) ติดตั้งบนเครื่องเรียบร้อยแล้ว
- พื้นฐาน SQL เบื้องต้น (หรือพร้อมเรียนรู้ไปด้วยกัน)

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
4. ไปที่ **Servers > Workshop > Databases > workshop > Schemas > public > Tables** จะเห็นตาราง `products`
5. คลิกขวาที่ตาราง `products` > **View/Edit Data** > **All Rows** เพื่อดูข้อมูล

### 3. รัน SQL Query

- ใน pgAdmin คลิกที่ **Tools** > **Query Tool**
- เขียน SQL query แล้วกด **Execute** (ปุ่มสามเหลี่ยม หรือ F5)

## โครงสร้างตาราง products

```sql
CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    price DECIMAL(10,2) NOT NULL CHECK (price >= 0),
    stock_quantity INTEGER NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0),
    sku VARCHAR(50) UNIQUE NOT NULL,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

## Data Types ที่ใช้ในตารางนี้

| Data Type | คอลัมน์ | คำอธิบาย |
|-----------|---------|----------|
| `SERIAL` | id | ตัวเลขจำนวนเต็มที่เพิ่มค่าอัตโนมัติ (Auto Increment) เหมาะสำหรับ Primary Key |
| `VARCHAR(n)` | name, sku | ข้อความที่จำกัดความยาวสูงสุด n ตัวอักษร เช่น `VARCHAR(100)` เก็บได้ไม่เกิน 100 ตัวอักษร |
| `TEXT` | description | ข้อความยาวไม่จำกัดความยาว เหมาะสำหรับคำอธิบาย |
| `DECIMAL(p,s)` | price | ตัวเลขทศนิยมแม่นยำ `p` คือจำนวนหลักทั้งหมด `s` คือจำนวนทศนิยม เช่น `DECIMAL(10,2)` เก็บได้สูงสุด 99999999.99 |
| `INTEGER` | stock_quantity | ตัวเลขจำนวนเต็ม |
| `BOOLEAN` | is_active | ค่า true หรือ false |
| `TIMESTAMP` | created_at, updated_at | วันที่และเวลา |

## Constraints ที่ใช้ในตารางนี้

### PRIMARY KEY
```sql
id SERIAL PRIMARY KEY
```
- ระบุว่าคอลัมน์นี้เป็น **ตัวระบุหลัก** ของแต่ละแถว (row)
- ค่าต้องไม่ซ้ำกัน (unique) และไม่เป็น null
- แต่ละตารางมีได้เพียง 1 Primary Key

### NOT NULL
```sql
name VARCHAR(100) NOT NULL
price DECIMAL(10,2) NOT NULL
```
- บังคับว่าคอลัมน์นี้ **ต้องมีค่า** ไม่สามารถเว้นว่างได้
- ใช้กับคอลัมน์ที่ข้อมูลจำเป็นต้องมีเสมอ

### UNIQUE
```sql
sku VARCHAR(50) UNIQUE NOT NULL
```
- บังคับว่าค่าในคอลัมน์นี้ **ต้องไม่ซ้ำกัน** ในทุกแถว
- เหมาะสำหรับข้อมูลที่ต้องไม่มี duplicate เช่น รหัสสินค้า (SKU), อีเมล

### CHECK
```sql
price DECIMAL(10,2) NOT NULL CHECK (price >= 0)
stock_quantity INTEGER NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0)
```
- ตรวจสอบเงื่อนไขก่อนบันทึกข้อมูล
- ถ้าข้อมูลไม่ตรงตามเงื่อนไข จะไม่อนุญาตให้บันทึก
- ตัวอย่าง: ราคาต้องไม่ติดลบ, จำนวนสต็อกต้องไม่ติดลบ

### DEFAULT
```sql
stock_quantity INTEGER NOT NULL DEFAULT 0
is_active BOOLEAN DEFAULT true
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
```
- กำหนด **ค่าเริ่มต้น** ให้คอลัมน์เมื่อไม่ได้ระบุค่าตอน INSERT
- `DEFAULT 0` - ค่าเริ่มต้นเป็น 0
- `DEFAULT true` - ค่าเริ่มต้นเป็น true
- `DEFAULT CURRENT_TIMESTAMP` - ค่าเริ่มต้นเป็นเวลาปัจจุบัน

## แบบฝึกหัด

เปิดไฟล์ `exercises/01-exercise.sql` แล้วทำแบบฝึกหัดตามลำดับ:

1. **SELECT** - ดึงข้อมูลทั้งหมด
2. **WHERE** - กรองข้อมูลตามเงื่อนไข (ราคา, สถานะ, SKU)
3. **INSERT** - เพิ่มสินค้าใหม่
4. **UPDATE** - แก้ไขราคาสินค้า
5. **DELETE** - ลบสินค้า
6. **ORDER BY & LIMIT** - เรียงลำดับและจำกัดจำนวนผลลัพธ์
7. **Aggregate Functions** - ใช้ฟังก์ชัน COUNT, AVG, MAX, MIN, SUM

คัดลอก SQL จากไฟล์แบบฝึกหัดไปรันใน **pgAdmin Query Tool** เพื่อดูผลลัพธ์

## ปิด Services

```bash
docker-compose down
```

หากต้องการลบ volume (ข้อมูลทั้งหมด) ด้วย:

```bash
docker-compose down -v
```
