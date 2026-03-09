# Lab 09 - Introduction to Document Database (MongoDB)

## จุดประสงค์ (Objectives)

- เข้าใจแนวคิดของ Document Database
- เปรียบเทียบ Document Model กับ Relational Model
- ใช้งาน MongoDB เบื้องต้นได้ (CRUD Operations)
- เข้าใจ Embedding Pattern สำหรับข้อมูลที่สัมพันธ์กัน

---

## Document Database คืออะไร? (What is a Document Database?)

Document Database เป็นฐานข้อมูลประเภท NoSQL ที่เก็บข้อมูลในรูปแบบ **Document** (เอกสาร) ซึ่งโดยทั่วไปจะอยู่ในรูปแบบ JSON หรือ BSON

แทนที่จะเก็บข้อมูลเป็น **row** ใน **table** แบบ Relational Database, Document Database จะเก็บข้อมูลเป็น **document** ใน **collection** โดยแต่ละ document สามารถมีโครงสร้างที่แตกต่างกันได้ (Schema-flexible)

```json
{
    "name": "Wireless Headphones",
    "price": 2990,
    "category": "Electronics",
    "tags": ["wireless", "audio", "bluetooth"],
    "specifications": {
        "brand": "Sony",
        "model": "WH-1000XM5",
        "dimensions": { "w": 19, "h": 22, "d": 7 }
    }
}
```

---

## Document Model vs Relational Model (เปรียบเทียบ)

| หัวข้อ | Relational (SQL) | Document (MongoDB) |
|---|---|---|
| โครงสร้างข้อมูล | Table (ตาราง) | Collection |
| หน่วยข้อมูล | Row (แถว) | Document (เอกสาร) |
| คอลัมน์ | Column (ต้องกำหนดล่วงหน้า) | Field (ยืดหยุ่น ไม่ต้องกำหนดล่วงหน้า) |
| Schema | Fixed Schema (ต้องกำหนดก่อน) | Flexible Schema (ไม่ต้องกำหนดก่อน) |
| ความสัมพันธ์ | JOIN ระหว่าง tables | Embedding (ฝังใน document) หรือ Reference |
| ข้อมูลซ้อน | ต้องแยก table + JOIN | รองรับ nested object/array โดยตรง |
| ภาษาที่ใช้ | SQL | MongoDB Query Language (MQL) |
| Primary Key | กำหนดเอง (id, serial) | `_id` (สร้างอัตโนมัติ - ObjectId) |
| Transaction | ACID เต็มรูปแบบ | รองรับ ACID (ตั้งแต่ MongoDB 4.0+) |

---

## เมื่อไหร่ควรใช้ Document DB vs Relational DB

### ใช้ Document DB เมื่อ:
- ข้อมูลมีโครงสร้างไม่แน่นอน หรือเปลี่ยนแปลงบ่อย
- ข้อมูลมี nested structure ลึกหลายชั้น
- ต้องการ read performance สูง (ดึงข้อมูลทั้งหมดได้จาก document เดียว)
- Schema ต้องการความยืดหยุ่น เช่น Product catalog ที่สินค้าต่างชนิดมี attributes ต่างกัน
- ต้องการ horizontal scaling (sharding)
- เก็บข้อมูล semi-structured เช่น log, event, IoT data

### ใช้ Relational DB เมื่อ:
- ข้อมูลมี relationship ซับซ้อน (many-to-many)
- ต้องการความถูกต้องของข้อมูลสูง (data integrity)
- มี transaction ที่ซับซ้อน ข้ามหลาย entities
- ต้องการ query ที่ซับซ้อน เช่น JOIN หลาย tables, subquery
- ข้อมูลมีโครงสร้างแน่นอน ไม่เปลี่ยนบ่อย

---

## MongoDB Concepts (แนวคิดหลักของ MongoDB)

```
Relational DB          MongoDB
─────────────          ──────────
Database        →      Database
Table           →      Collection
Row             →      Document
Column          →      Field
Primary Key     →      _id (ObjectId)
JOIN            →      Embedding / Reference ($lookup)
```

### BSON Data Types (ชนิดข้อมูลใน MongoDB)

MongoDB เก็บข้อมูลในรูปแบบ **BSON** (Binary JSON) ซึ่งรองรับชนิดข้อมูลมากกว่า JSON ปกติ:

| Type | ตัวอย่าง | หมายเหตุ |
|---|---|---|
| String | `"Hello"` | ข้อความ UTF-8 |
| Number (Int32) | `42` | จำนวนเต็ม |
| Number (Double) | `3.14` | ทศนิยม |
| Boolean | `true`, `false` | ค่าจริง/เท็จ |
| Date | `new Date()` | วันที่เวลา (ISODate) |
| Array | `["a", "b", "c"]` | อาร์เรย์ (เก็บได้หลายชนิด) |
| Object | `{ key: "value" }` | วัตถุซ้อน (nested) |
| ObjectId | `ObjectId("...")` | ID เฉพาะ 12 bytes |
| Null | `null` | ค่าว่าง |
| Binary Data | `BinData(...)` | ข้อมูล binary |

---

## เริ่มต้นใช้งาน (Getting Started)

### 1. Start Services

```bash
cd lab09-intro-to-document-db
docker compose up -d
```

### 2. ตรวจสอบสถานะ (Check Status)

```bash
docker compose ps
```

ต้องเห็น 2 services ทำงาน:
- `lab09-mongodb` - MongoDB Server (port 27017)
- `lab09-mongo-express` - Web UI (port 8081)

### 3. หยุดใช้งาน (Stop Services)

```bash
docker compose down
```

ลบข้อมูลทั้งหมด (รวม volume):
```bash
docker compose down -v
```

---

## ใช้งาน Mongo Express (Web UI)

เปิดเบราว์เซอร์ไปที่: **http://localhost:8081**

- Username: `admin`
- Password: `admin`

Mongo Express เป็น Web UI สำหรับจัดการ MongoDB ซึ่งช่วยให้:
- ดู database และ collection ทั้งหมด
- ดู document ในรูปแบบที่อ่านง่าย
- เพิ่ม แก้ไข ลบ document ผ่านหน้าเว็บ
- ดูข้อมูลสถิติของ database

---

## ใช้งาน mongosh (MongoDB Shell)

### เชื่อมต่อ mongosh ผ่าน Docker

```bash
docker exec -it lab09-mongodb mongosh -u workshop -p workshop --authenticationDatabase admin
```

### คำสั่งพื้นฐานใน mongosh

```javascript
// แสดง database ทั้งหมด (Show all databases)
show dbs

// เลือก database (Switch to database)
use workshop

// แสดง collections ทั้งหมด (Show all collections)
show collections

// นับจำนวน documents (Count documents)
db.products.countDocuments()

// ออกจาก mongosh (Exit)
exit
```

---

## CRUD Operations Overview

### Create (สร้าง)

```javascript
// เพิ่ม 1 document
db.collection.insertOne({ key: "value" })

// เพิ่มหลาย documents
db.collection.insertMany([{ key: "value1" }, { key: "value2" }])
```

### Read (อ่าน)

```javascript
// ค้นหาทั้งหมด
db.collection.find()

// ค้นหาแบบมีเงื่อนไข
db.collection.find({ key: "value" })

// ค้นหา document เดียว
db.collection.findOne({ key: "value" })

// Projection (เลือก fields)
db.collection.find({}, { name: 1, price: 1, _id: 0 })
```

### Update (แก้ไข)

```javascript
// แก้ไข 1 document
db.collection.updateOne({ filter }, { $set: { key: "newValue" } })

// แก้ไขหลาย documents
db.collection.updateMany({ filter }, { $set: { key: "newValue" } })

// เพิ่ม element ใน array
db.collection.updateOne({ filter }, { $push: { arrayField: "newItem" } })
```

### Delete (ลบ)

```javascript
// ลบ 1 document
db.collection.deleteOne({ filter })

// ลบหลาย documents
db.collection.deleteMany({ filter })
```

---

## Query Operators (ตัวดำเนินการค้นหา)

| Operator | ความหมาย | ตัวอย่าง |
|---|---|---|
| `$eq` | เท่ากับ (equals) | `{ price: { $eq: 100 } }` |
| `$gt` | มากกว่า (greater than) | `{ price: { $gt: 500 } }` |
| `$gte` | มากกว่าหรือเท่ากับ | `{ price: { $gte: 500 } }` |
| `$lt` | น้อยกว่า (less than) | `{ price: { $lt: 1000 } }` |
| `$lte` | น้อยกว่าหรือเท่ากับ | `{ price: { $lte: 1000 } }` |
| `$ne` | ไม่เท่ากับ (not equals) | `{ category: { $ne: "Food" } }` |
| `$in` | อยู่ในรายการ | `{ category: { $in: ["Food", "Clothing"] } }` |
| `$nin` | ไม่อยู่ในรายการ | `{ category: { $nin: ["Food"] } }` |

---

## SQL vs MongoDB Query Syntax (เปรียบเทียบ)

| SQL | MongoDB |
|---|---|
| `SELECT * FROM products` | `db.products.find()` |
| `SELECT name, price FROM products` | `db.products.find({}, { name: 1, price: 1, _id: 0 })` |
| `SELECT * FROM products WHERE price > 500` | `db.products.find({ price: { $gt: 500 } })` |
| `SELECT * FROM products WHERE category = 'Food'` | `db.products.find({ category: "Food" })` |
| `SELECT * FROM products WHERE price > 500 AND category = 'Electronics'` | `db.products.find({ price: { $gt: 500 }, category: "Electronics" })` |
| `SELECT * FROM products WHERE category IN ('Food', 'Clothing')` | `db.products.find({ category: { $in: ["Food", "Clothing"] } })` |
| `SELECT * FROM products ORDER BY price DESC` | `db.products.find().sort({ price: -1 })` |
| `SELECT * FROM products ORDER BY price DESC LIMIT 3` | `db.products.find().sort({ price: -1 }).limit(3)` |
| `SELECT COUNT(*) FROM products` | `db.products.countDocuments()` |
| `SELECT category, COUNT(*) FROM products GROUP BY category` | `db.products.aggregate([{ $group: { _id: "$category", count: { $sum: 1 } } }])` |
| `INSERT INTO products (name, price) VALUES ('X', 100)` | `db.products.insertOne({ name: "X", price: 100 })` |
| `UPDATE products SET price = 999 WHERE name = 'X'` | `db.products.updateOne({ name: "X" }, { $set: { price: 999 } })` |
| `DELETE FROM products WHERE name = 'X'` | `db.products.deleteOne({ name: "X" })` |

---

## แบบฝึกหัด (Exercises)

ไฟล์แบบฝึกหัดอยู่ที่ `exercises/01-exercise.js`

### วิธีทำแบบฝึกหัด

1. เปิด mongosh:
   ```bash
   docker exec -it lab09-mongodb mongosh -u workshop -p workshop --authenticationDatabase admin
   ```

2. เปิดไฟล์ `exercises/01-exercise.js` ในโปรแกรม editor

3. คัดลอกคำสั่งจากไฟล์ไปวางใน mongosh ทีละคำสั่ง

4. สังเกตผลลัพธ์ และลองเปลี่ยนเงื่อนไขต่างๆ ดู

### หัวข้อในแบบฝึกหัด

1. ดูข้อมูลทั้งหมด (Find All)
2. ค้นหาแบบมีเงื่อนไข (Filter)
3. ค้นหาตาม category
4. ค้นหาใน array field
5. ค้นหาใน nested field (dot notation)
6. Projection (เลือก fields)
7. Sort and Limit
8. Insert document
9. Update document
10. Push element to array
11. Delete document
12. Aggregation (Group By)
13. เปรียบเทียบ SQL vs MongoDB

---

## Seed Data (ข้อมูลตัวอย่าง)

Lab นี้มีข้อมูลตัวอย่างที่ถูกโหลดอัตโนมัติเมื่อ start services:

### Collection: products (10 documents)
- **Electronics** (4 รายการ): Wireless Headphones, Mechanical Keyboard, USB-C Hub, Portable Speaker
- **Food** (3 รายการ): Organic Green Tea, Dark Chocolate Bar, Mixed Nuts Pack
- **Clothing** (3 รายการ): Cotton T-Shirt, Running Shoes, Denim Jacket

สังเกตว่าสินค้าแต่ละประเภทมี `specifications` ที่แตกต่างกัน ซึ่งเป็นจุดแข็งของ Document Database ที่ไม่ต้องบังคับ schema เดียวกัน

### Collection: customers (5 documents)
- แสดง **Embedding Pattern** โดยฝัง `addresses` (array of objects) ไว้ใน document เดียวกัน
- ใน Relational DB จะต้องแยกเป็น table `customers` กับ table `addresses` แล้วใช้ JOIN

---

## Tips

- ใช้ `.pretty()` ต่อท้ายคำสั่ง `find()` เพื่อให้ผลลัพธ์อ่านง่ายขึ้น (ใน mongosh ใหม่จะ pretty โดยอัตโนมัติ)
- ใช้ `db.collection.find().explain("executionStats")` เพื่อดูว่า MongoDB ค้นหาข้อมูลอย่างไร
- ObjectId ประกอบด้วย: timestamp (4 bytes) + random (5 bytes) + counter (3 bytes) ทำให้ sort ตาม `_id` ได้เวลาสร้างโดยประมาณ
