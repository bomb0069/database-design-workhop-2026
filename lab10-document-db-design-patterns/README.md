# Lab 10: Document DB Design Patterns

## วัตถุประสงค์ (Objectives)

- เข้าใจ design patterns หลักของ Document Database: **Embedding** vs **Referencing**
- รู้จักเกณฑ์การตัดสินใจ (decision criteria) ว่าเมื่อไหร่ควรใช้แบบไหน
- เข้าใจรูปแบบความสัมพันธ์ (relationships) ใน MongoDB: One-to-Many, Many-to-Many
- ใช้งาน **Aggregation Pipeline** เพื่อประมวลผลข้อมูล
- ออกแบบ schema สำหรับระบบ blog ที่ใช้งานจริง

---

## สิ่งที่ต้องมี (Prerequisites)

- Docker และ Docker Compose
- เสร็จ Lab 09 (Intro to Document DB) แล้ว

---

## เริ่มต้นใช้งาน (Getting Started)

```bash
# เริ่มต้น services
docker compose up -d

# รอสักครู่ให้ MongoDB พร้อมใช้งาน แล้วเข้า mongosh
docker exec -it lab10-mongodb mongosh "mongodb://workshop:workshop@localhost:27017/workshop?authSource=admin"

# หรือใช้ Mongo Express ผ่าน browser
# http://localhost:8081 (username: admin, password: admin)
```

```bash
# หยุด services
docker compose down

# หยุดและลบข้อมูลทั้งหมด
docker compose down -v
```

---

## แนวคิดหลัก (Key Concepts)

### 1. Embedding vs Referencing

ใน Document Database มี 2 วิธีหลักในการจัดเก็บข้อมูลที่สัมพันธ์กัน:

#### Embedding (ฝังข้อมูล)

เก็บข้อมูลที่เกี่ยวข้องไว้ใน document เดียวกัน:

```javascript
// Post พร้อม comments ฝังอยู่ภายใน
{
    title: "เริ่มต้นเรียนรู้ MongoDB",
    author: { name: "สมชาย", email: "somchai@example.com" },
    comments: [
        { user: "สมหญิง", text: "บทความดีมาก" },
        { user: "วิชัย", text: "เข้าใจง่าย" }
    ]
}
```

#### Referencing (อ้างอิง)

เก็บข้อมูลแยก collection แล้วอ้างอิงด้วย ID:

```javascript
// Post อ้างอิงไปยัง author
{ title: "เริ่มต้นเรียนรู้ MongoDB", authorId: ObjectId("...") }

// Author อยู่แยก collection
{ _id: ObjectId("..."), name: "สมชาย", email: "somchai@example.com" }

// Comments อยู่แยก collection
{ postTitle: "เริ่มต้นเรียนรู้ MongoDB", user: "สมหญิง", text: "บทความดีมาก" }
```

### 2. Decision Criteria (เกณฑ์การตัดสินใจ)

| เกณฑ์ | Embedding | Referencing |
|---|---|---|
| **Read frequency** (ความถี่ในการอ่าน) | ข้อมูลถูกอ่านพร้อมกันเสมอ | ข้อมูลถูกอ่านแยกจากกัน |
| **Write frequency** (ความถี่ในการเขียน) | ข้อมูลไม่ค่อยเปลี่ยนแปลง | ข้อมูลเปลี่ยนแปลงบ่อย |
| **Data size** (ขนาดข้อมูล) | ข้อมูลลูกมีจำนวนน้อย (bounded) | ข้อมูลลูกเพิ่มขึ้นเรื่อยๆ (unbounded) |
| **Relationships** (ความสัมพันธ์) | One-to-Few | One-to-Many, Many-to-Many |
| **Data duplication** (ข้อมูลซ้ำ) | ยอมรับข้อมูลซ้ำได้ | ไม่ต้องการข้อมูลซ้ำ |
| **Atomicity** (ความเป็นอะตอม) | ต้องการ atomic update | ไม่จำเป็น |

### 3. One-to-Many ใน MongoDB

#### แบบ Embedded Array (เหมาะกับ One-to-Few)

```javascript
// ที่อยู่ของลูกค้า (คนหนึ่งมีไม่กี่ที่อยู่)
{
    name: "สมชาย",
    addresses: [
        { type: "home", street: "123 ถนนสุขุมวิท" },
        { type: "work", street: "456 ถนนสีลม" }
    ]
}
```

#### แบบ Reference (เหมาะกับ One-to-Many/Millions)

```javascript
// Author -> Posts (author คนหนึ่งอาจมีหลายร้อย posts)
// posts collection
{ title: "...", authorId: ObjectId("...") }

// ใช้ $lookup เพื่อ join
db.authors.aggregate([
    { $lookup: { from: "posts_referenced", localField: "_id", foreignField: "authorId", as: "posts" } }
])
```

### 4. Many-to-Many ใน MongoDB

ใช้ array ของ references (ไม่ต้องสร้าง junction table เหมือน SQL):

```javascript
// Post มีหลาย tags, tag ถูกใช้ในหลาย posts
{ title: "...", tags: ["mongodb", "database", "beginner"] }

// ใช้ $unwind + $group เพื่อวิเคราะห์
db.posts_embedded.aggregate([
    { $unwind: "$tags" },
    { $group: { _id: "$tags", count: { $sum: 1 } } }
])
```

### 5. Aggregation Pipeline

Aggregation Pipeline ประมวลผลข้อมูลผ่านหลาย stage ตามลำดับ เหมือนท่อส่งน้ำที่ข้อมูลไหลผ่านไปทีละขั้น:

```
documents --> [$match] --> [$unwind] --> [$group] --> [$sort] --> results
```

| Stage | คำอธิบาย | เทียบ SQL |
|---|---|---|
| `$match` | กรองข้อมูลตามเงื่อนไข | `WHERE` |
| `$group` | จัดกลุ่มและคำนวณ aggregate | `GROUP BY` |
| `$sort` | เรียงลำดับผลลัพธ์ | `ORDER BY` |
| `$project` | เลือก/แปลง fields ที่ต้องการ | `SELECT` |
| `$unwind` | แตก array เป็นหลาย documents | (ไม่มีใน SQL) |
| `$lookup` | Join กับ collection อื่น | `JOIN` |
| `$limit` | จำกัดจำนวนผลลัพธ์ | `LIMIT` |
| `$skip` | ข้าม documents | `OFFSET` |

ตัวอย่าง pipeline:

```javascript
db.posts_embedded.aggregate([
    { $match: { likes: { $gt: 20 } } },          // WHERE likes > 20
    { $unwind: "$tags" },                          // แตก tags array
    { $group: {                                    // GROUP BY tag
        _id: "$tags",
        count: { $sum: 1 },
        avgLikes: { $avg: "$likes" }
    }},
    { $sort: { count: -1 } },                     // ORDER BY count DESC
    { $project: {                                  // SELECT tag, count, avgLikes
        tag: "$_id",
        count: 1,
        avgLikes: { $round: ["$avgLikes", 1] }
    }}
])
```

---

## ระบบ Blog: Design Walkthrough

Lab นี้ใช้ระบบ blog เป็นตัวอย่างในการเรียนรู้ design patterns:

### Collections ที่สร้างไว้

| Collection | Pattern | จำนวน | คำอธิบาย |
|---|---|---|---|
| `posts_embedded` | Embedding | 7 posts | โพสต์พร้อม comments ฝังอยู่ภายใน |
| `authors` | (Reference target) | 5 authors | ข้อมูลผู้เขียนแยก collection |
| `posts_referenced` | Referencing | 7 posts | โพสต์ที่อ้างอิง authorId |
| `comments` | (Reference target) | 16 comments | Comments แยก collection |
| `tags_collection` | Many-to-Many | 9 tags | Tags พร้อมจำนวนโพสต์ |

### ทำไมถึงมี 2 แบบ?

เพื่อให้เห็นข้อดี-ข้อเสียของแต่ละ pattern:

- **posts_embedded**: อ่านง่าย query เดียวได้ครบ แต่ถ้า comments เยอะ document จะใหญ่มาก
- **posts_referenced + comments**: ข้อมูลไม่ซ้ำกัน update ง่าย แต่ต้อง query หลายครั้งหรือใช้ `$lookup`

---

## แบบฝึกหัด (Exercises)

ไฟล์แบบฝึกหัดอยู่ที่ `exercises/01-exercise.js`

สามารถรัน exercise ได้โดย copy คำสั่งไปวางใน mongosh หรือรันทั้งไฟล์:

```bash
docker exec -it lab10-mongodb mongosh "mongodb://workshop:workshop@localhost:27017/workshop?authSource=admin" --file /docker-entrypoint-initdb.d/../exercises/01-exercise.js
```

หรือ copy คำสั่งทีละบรรทัดไปวางใน mongosh เพื่อดูผลลัพธ์แต่ละขั้นตอน

### หัวข้อแบบฝึกหัด

1. **Embedding vs Referencing** (ข้อ 1-4): เปรียบเทียบการอ่านและเขียนข้อมูลทั้ง 2 patterns
2. **Aggregation Pipeline** (ข้อ 5-9): ใช้ pipeline stages ต่างๆ วิเคราะห์ข้อมูล
3. **Schema Design Challenge** (ข้อ 10): ออกแบบ schema สำหรับ e-commerce
4. **Performance & Trade-offs** (ข้อ 11-12): ทดสอบ performance และเข้าใจ trade-offs

---

## สรุป Design Rules of Thumb

```
                    ใช้ Embedding เมื่อ:                  ใช้ Referencing เมื่อ:
                    =====================               =======================
Read pattern:       อ่านพร้อมกันเสมอ                     อ่านแยกจากกัน
Data growth:        ข้อมูลลูกจำกัด (bounded)              ข้อมูลลูกเพิ่มขึ้นเรื่อยๆ (unbounded)
Updates:            ไม่ค่อยเปลี่ยนแปลง                    เปลี่ยนแปลงบ่อย
Duplication:        ยอมรับได้                             ไม่ต้องการ
Performance:        ต้องการอ่านเร็ว                       ต้องการเขียนเร็ว / ข้อมูลถูกต้อง
```

---

## อ่านเพิ่มเติม (Further Reading)

- [MongoDB Schema Design Patterns](https://www.mongodb.com/blog/post/building-with-patterns-a-summary)
- [MongoDB Aggregation Pipeline](https://www.mongodb.com/docs/manual/aggregation/)
- [Data Model Design - Embedding vs Referencing](https://www.mongodb.com/docs/manual/core/data-model-design/)
