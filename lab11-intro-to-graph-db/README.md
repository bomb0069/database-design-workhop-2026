# Lab 11: Introduction to Graph Database - รู้จักฐานข้อมูลกราฟ (Neo4j)

## วัตถุประสงค์

- เข้าใจแนวคิดของ Graph Database และความแตกต่างจาก Relational Database
- เรียนรู้องค์ประกอบของ Graph: Nodes, Relationships, Properties, Labels
- ฝึกใช้ภาษา Cypher ในการ Query ข้อมูลแบบกราฟ
- เห็นข้อได้เปรียบของ Graph DB ในการจัดการข้อมูลที่มีความสัมพันธ์ซับซ้อน
- ใช้งาน Neo4j Browser ในการสำรวจและ Query ข้อมูล

## สิ่งที่ต้องมี (Prerequisites)

- [Docker](https://www.docker.com/) และ [Docker Compose](https://docs.docker.com/compose/) ติดตั้งบนเครื่องเรียบร้อยแล้ว
- ความเข้าใจ SQL พื้นฐาน (จาก Lab ก่อนหน้า)

## Graph Database คืออะไร?

**Graph Database** คือฐานข้อมูลที่ออกแบบมาเพื่อจัดเก็บและ Query ข้อมูลในรูปแบบ **กราฟ (Graph)** ซึ่งประกอบด้วย:

| องค์ประกอบ | คำอธิบาย | ตัวอย่าง |
|-----------|----------|---------|
| **Node** (จุด/โหนด) | สิ่งของหรือ Entity ในระบบ | คน, บริษัท, ความสนใจ |
| **Relationship** (เส้นเชื่อม/ความสัมพันธ์) | ความเกี่ยวข้องระหว่าง Node | FRIENDS_WITH, WORKS_AT |
| **Property** (คุณสมบัติ) | ข้อมูลที่แนบอยู่กับ Node หรือ Relationship | name, age, since |
| **Label** (ป้ายกำกับ) | ประเภทของ Node | :Person, :Company, :Interest |

## เมื่อไหร่ควรใช้ Graph Database?

- **Social Networks** - เครือข่ายเพื่อน, ผู้ติดตาม, การแนะนำเพื่อน
- **Recommendation Engines** - แนะนำสินค้า, หนัง, เพลง จากพฤติกรรมที่คล้ายกัน
- **Fraud Detection** - ตรวจจับธุรกรรมที่น่าสงสัยจากรูปแบบความสัมพันธ์
- **Knowledge Graphs** - ระบบจัดการความรู้, FAQ อัจฉริยะ
- **Network & IT Operations** - จัดการโครงสร้าง Network, Dependencies

## Graph DB vs Relational DB

| หัวข้อ | Relational DB (SQL) | Graph DB (Cypher) |
|--------|--------------------|--------------------|
| โครงสร้างข้อมูล | ตาราง (Tables) + แถว (Rows) | Nodes + Relationships |
| ความสัมพันธ์ | JOIN ระหว่างตาราง | Relationship เชื่อมโดยตรง |
| Schema | ต้องกำหนดล่วงหน้า (Rigid) | ยืดหยุ่น (Flexible) |
| Query ความสัมพันธ์ลึก | JOIN หลายชั้น (ช้า) | Traversal ตาม Relationship (เร็ว) |
| เหมาะกับ | ข้อมูลที่มีโครงสร้างชัดเจน | ข้อมูลที่เน้นความสัมพันธ์ |

### ตัวอย่างเปรียบเทียบ: หา "เพื่อนของเพื่อน"

**SQL (Relational):**
```sql
SELECT DISTINCT f2.friend_id
FROM friendships f1
JOIN friendships f2 ON f1.friend_id = f2.user_id
WHERE f1.user_id = 1
  AND f2.friend_id != 1;
```

**Cypher (Graph):**
```cypher
MATCH (p:Person {name: 'สมชาย'})-[:FRIENDS_WITH]-()-[:FRIENDS_WITH]-(fof)
WHERE fof <> p
RETURN DISTINCT fof.name
```

Cypher อ่านง่ายกว่าและตรงกับวิธีคิดของมนุษย์มากกว่า

## ภาพรวมข้อมูลใน Lab นี้ (Social Network)

```
                    ┌──────────┐
                    │ ประสิทธิ์  │
                    │ (Manager)│
                    └────┬─────┘
                         │ FRIENDS_WITH
                         v
┌────────┐ FRIENDS  ┌─────────┐ FRIENDS  ┌────────┐
│ สมหญิง │<────────>│ สมชาย   │<────────>│ วิชัย   │
│Designer│          │Developer│          │Developer│
└───┬────┘          └────┬────┘          └───┬─────┘
    │ FRIENDS            │ FOLLOWS           │ FRIENDS
    v                    v                   v
┌────────┐          ┌────────┐          ┌────────┐
│ นิดา    │          │ วิชัย/  │          │ มานี    │
│ Analyst│          │ นิดา   │          │Developer│
└───┬────┘          └────────┘          └───┬─────┘
    │ FRIENDS                               │ FRIENDS
    v                                       v
┌────────┐          ┌────────┐          ┌────────┐
│ พลอย   │─────────>│ อนันต์  │<─────────│ นิดา    │
│ Analyst│ FRIENDS  │Designer│          │ Analyst│
└────────┘          └────────┘          └────────┘

Labels: :Person, :Company, :Interest
Relationships: FRIENDS_WITH, WORKS_AT, INTERESTED_IN, FOLLOWS
```

## เริ่มต้นใช้งาน

### 1. เปิด Services ทั้งหมด

```bash
docker-compose up -d
```

คำสั่งนี้จะเปิด:
- **Neo4j 5** บน port `7474` (HTTP Browser) และ `7687` (Bolt Protocol)

### 2. เข้าใช้งาน Neo4j Browser

1. เปิดเบราว์เซอร์ไปที่ [http://localhost:7474](http://localhost:7474)
2. เข้าสู่ระบบด้วย:
   - **Username:** `neo4j`
   - **Password:** `workshop123`
3. จะเห็นหน้า Neo4j Browser พร้อมช่อง Command Bar ด้านบนสำหรับพิมพ์ Cypher Query

### 3. โหลดข้อมูลตั้งต้น (Seed Data)

Neo4j ไม่มีระบบ auto-run init script เหมือน PostgreSQL ต้องโหลดข้อมูลเองผ่าน Neo4j Browser:

1. เปิดไฟล์ `init/01-seed-data.cypher`
2. คัดลอก (Copy) เนื้อหาทั้งหมดในไฟล์
3. วาง (Paste) ลงในช่อง Command Bar ของ Neo4j Browser
4. กดปุ่ม **Play** (สามเหลี่ยม) หรือกด **Ctrl+Enter** เพื่อรัน
5. จะเห็นข้อความแสดงจำนวน Nodes และ Relationships ที่สร้างขึ้น

### 4. ตรวจสอบข้อมูล

ลองพิมพ์ Cypher ต่อไปนี้ใน Command Bar เพื่อดูข้อมูลทั้งหมด:

```cypher
MATCH (n) RETURN n
```

จะเห็น Graph แบบ Visual แสดง Nodes และ Relationships ทั้งหมดในรูปแบบกราฟิก

## ภาษา Cypher พื้นฐาน

Cypher เป็นภาษา Query สำหรับ Neo4j คล้ายกับ SQL แต่ออกแบบมาสำหรับข้อมูลแบบ Graph

### MATCH - ค้นหาข้อมูล (เทียบกับ SELECT...FROM ใน SQL)

```cypher
// ค้นหา Node ทุกตัว
MATCH (n) RETURN n

// ค้นหาเฉพาะ Person
MATCH (p:Person) RETURN p.name, p.age
```

### WHERE - กรองข้อมูล (เหมือน WHERE ใน SQL)

```cypher
MATCH (p:Person) WHERE p.age > 30 RETURN p.name, p.age
```

### RETURN - เลือกข้อมูลที่ต้องการแสดง (เทียบกับ SELECT columns ใน SQL)

```cypher
MATCH (p:Person) RETURN p.name, p.city ORDER BY p.age DESC
```

### Relationship Pattern - ค้นหาตามความสัมพันธ์

```cypher
// ทิศทางเดียว (Directed)
MATCH (a)-[:WORKS_AT]->(b) RETURN a.name, b.name

// สองทิศทาง (Undirected)
MATCH (a)-[:FRIENDS_WITH]-(b) RETURN a.name, b.name

// ความสัมพันธ์แบบมี Property
MATCH (a)-[r:FRIENDS_WITH]->(b) RETURN a.name, b.name, r.since
```

### CREATE - สร้างข้อมูลใหม่ (เทียบกับ INSERT ใน SQL)

```cypher
// สร้าง Node
CREATE (p:Person {name: 'ทดสอบ', age: 20})

// สร้าง Relationship
MATCH (a:Person {name: 'ทดสอบ'}), (b:Person {name: 'สมชาย'})
CREATE (a)-[:FRIENDS_WITH {since: 2024}]->(b)
```

### DELETE - ลบข้อมูล (เทียบกับ DELETE ใน SQL)

```cypher
// ลบ Node พร้อม Relationship ทั้งหมด
MATCH (p:Person {name: 'ทดสอบ'}) DETACH DELETE p
```

## แบบฝึกหัด

เปิดไฟล์ `exercises/01-exercise.cypher` แล้วทำแบบฝึกหัดตามลำดับ:

1. **Cypher พื้นฐาน** - ค้นหา Node, กรองข้อมูลด้วย Property
2. **Relationship Query** - ค้นหาเพื่อน, เพื่อนร่วมงาน, ความสนใจ
3. **Graph Traversal** - เพื่อนของเพื่อน, เส้นทางสั้นที่สุด
4. **Recommendation** - หาคนที่มีความสนใจคล้ายกัน
5. **CRUD** - สร้าง, แก้ไข, ลบ Node และ Relationship
6. **เปรียบเทียบกับ SQL** - คิดว่า Query เดียวกันจะเขียน SQL อย่างไร

คัดลอก Cypher จากไฟล์แบบฝึกหัดไปรันใน **Neo4j Browser** (ทีละคำสั่ง) เพื่อดูผลลัพธ์

## ปิด Services

```bash
docker-compose down
```

หากต้องการลบ volume (ข้อมูลทั้งหมด) ด้วย:

```bash
docker-compose down -v
```
