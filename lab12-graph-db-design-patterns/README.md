# Lab 12: Graph DB Design Patterns

## วัตถุประสงค์ (Objectives)

เรียนรู้การออกแบบ Graph Database สำหรับระบบ Recommendation ใน E-commerce โดยใช้ Neo4j และ Cypher query language

- เข้าใจ Graph Design Patterns สำหรับระบบแนะนำสินค้า (Recommendation System)
- เรียนรู้ Collaborative Filtering ด้วย Graph Traversal
- เรียนรู้ Content-Based Filtering ผ่าน SIMILAR_TO relationships
- ใช้ Shortest Path Algorithm หาความเชื่อมโยงระหว่าง nodes
- เปรียบเทียบ Cypher กับ SQL สำหรับ complex traversals

## ความรู้พื้นฐานที่ต้องมี (Prerequisites)

- ผ่าน Lab 11: Intro to Graph DB มาแล้ว
- เข้าใจพื้นฐาน Neo4j และ Cypher
- เข้าใจ nodes, relationships, properties, labels

## Recommendation System Concepts

### Collaborative Filtering

"คนที่ซื้อสินค้านี้ ยังซื้อสินค้าอะไรอีก" -- เป็นเทคนิคที่ใช้พฤติกรรมของ users คนอื่นมาแนะนำสินค้า

```
(User A)-[:PURCHASED]->(Product X)<-[:PURCHASED]-(User B)-[:PURCHASED]->(Product Y)
```

ถ้า User A ซื้อ Product X เหมือนกับ User B และ User B ยังซื้อ Product Y ด้วย ระบบจะแนะนำ Product Y ให้ User A

### Content-Based Filtering

หาสินค้าที่คล้ายกับสิ่งที่ user เคยซื้อ โดยอาศัย SIMILAR_TO relationship ระหว่างสินค้า

```
(User)-[:PURCHASED]->(Product A)-[:SIMILAR_TO]->(Product B)
```

### Graph Patterns สำหรับ E-commerce

| Pattern | คำอธิบาย | ตัวอย่าง Cypher |
|---------|----------|-----------------|
| Direct Purchase | สินค้าที่ user ซื้อ | `(u)-[:PURCHASED]->(p)` |
| Also Bought | คนที่ซื้อ X ซื้ออะไรอีก | `(p)<-[:PURCHASED]-(u)-[:PURCHASED]->(other)` |
| Similar Products | สินค้าคล้ายกัน | `(p)-[:SIMILAR_TO]-(other)` |
| Category Browse | สินค้าใน category เดียวกัน | `(p)-[:IN_CATEGORY]->(cat)<-[:IN_CATEGORY]-(other)` |
| Friend Recommend | เพื่อนซื้ออะไร | `(u)-[:PURCHASED]->(p)<-[:PURCHASED]-(friend)-[:PURCHASED]->(rec)` |
| Shortest Path | เส้นทางความเชื่อมโยง | `shortestPath((u1)-[*]-(u2))` |

### SQL vs Cypher: ทำไม Graph DB ถึงเหมาะกับ Recommendations

**Cypher -- "People Also Bought":**
```cypher
MATCH (p:Product {name: 'iPhone 15'})<-[:PURCHASED]-(u)-[:PURCHASED]->(other)
WHERE other <> p
RETURN other.name, count(u) AS also_bought
ORDER BY also_bought DESC
```

**SQL equivalent:**
```sql
SELECT p2.name, COUNT(DISTINCT o1.user_id) AS also_bought
FROM purchases o1
JOIN purchases o2 ON o1.user_id = o2.user_id
JOIN products p1 ON o1.product_id = p1.id
JOIN products p2 ON o2.product_id = p2.id
WHERE p1.name = 'iPhone 15'
  AND p2.id <> p1.id
GROUP BY p2.name
ORDER BY also_bought DESC;
```

Cypher อ่านง่ายกว่ามาก และเมื่อต้อง traverse หลาย hops (เช่น friends-of-friends) SQL จะซับซ้อนขึ้นแบบ exponential ในขณะที่ Cypher เพิ่มแค่ pattern เดียว

## Graph Model ของ Lab นี้

```
(:User)-[:PURCHASED {date, quantity}]->(:Product)-[:IN_CATEGORY]->(:Category)
(:User)-[:REVIEWED {rating, comment}]->(:Product)
(:User)-[:VIEWED {timestamp}]->(:Product)
(:Product)-[:SIMILAR_TO {score}]-(:Product)
```

### Nodes

| Label | Properties | จำนวน |
|-------|-----------|-------|
| User | name, email, age | 6 |
| Product | name, price, rating | 15 |
| Category | name | 4 |

### Relationships

| Type | จาก -> ถึง | Properties | คำอธิบาย |
|------|-----------|-----------|----------|
| PURCHASED | User -> Product | date, quantity | การซื้อสินค้า |
| REVIEWED | User -> Product | rating, comment | รีวิวสินค้า |
| VIEWED | User -> Product | timestamp | การดูสินค้า |
| IN_CATEGORY | Product -> Category | - | สินค้าอยู่ใน category |
| SIMILAR_TO | Product -- Product | score | ความคล้ายคลึงของสินค้า (undirected) |

## เริ่มต้นใช้งาน (Getting Started)

### 1. เปิด Neo4j

```bash
docker compose up -d
```

รอสักครู่ให้ Neo4j พร้อมใช้งาน จากนั้นเปิด browser ไปที่:

- Neo4j Browser: http://localhost:7474
- Login: `neo4j` / `workshop123`

### 2. โหลด Seed Data

เปิดไฟล์ `init/01-seed-data.cypher` แล้ว copy ทั้งหมด paste ลงใน Neo4j Browser แล้วกด Run (หรือกด Ctrl+Enter)

### 3. ตรวจสอบข้อมูล

```cypher
// ดู node ทั้งหมด
MATCH (n) RETURN n

// นับ nodes แต่ละ label
MATCH (n) RETURN labels(n) AS label, count(n) AS count

// นับ relationships แต่ละ type
MATCH ()-[r]->() RETURN type(r) AS type, count(r) AS count
```

### 4. ทำแบบฝึกหัด

เปิดไฟล์ `exercises/01-exercise.cypher` แล้วทำทีละข้อ

## แบบฝึกหัด (Exercises)

| ข้อ | หัวข้อ | ระดับ | Concept |
|-----|--------|-------|---------|
| 1 | หาสินค้าที่ user ซื้อ | Basic | Direct traversal |
| 2 | คนที่ซื้อสินค้านี้ ยังซื้ออะไรอีก | Intermediate | Collaborative filtering |
| 3 | สินค้าคล้ายกับที่เคยซื้อ | Intermediate | Content-based filtering |
| 4 | สินค้าที่เพื่อนซื้อ | Intermediate | Friend-based recommendation |
| 5 | เส้นทางเชื่อมโยง 2 users | Intermediate | Shortest path |
| 6 | Users ที่ซื้อข้าม category | Intermediate | Pattern matching |
| 7 | จัดอันดับสินค้าขายดี | Basic | Aggregation |
| 8 | สินค้า rating สูงสุด | Basic | Review analysis |
| 9 | เปรียบเทียบ SQL กับ Cypher | Advanced | SQL comparison |
| 10 | ออกแบบ WISHLIST | Advanced | Design challenge |

## คำศัพท์ (Glossary)

| ภาษาไทย | English | คำอธิบาย |
|----------|---------|----------|
| การกรองแบบร่วมมือ | Collaborative Filtering | แนะนำจากพฤติกรรมของ users คนอื่น |
| การกรองตามเนื้อหา | Content-Based Filtering | แนะนำจากความคล้ายของสินค้า |
| เส้นทางสั้นสุด | Shortest Path | เส้นทางที่สั้นที่สุดระหว่าง 2 nodes |
| การจับคู่รูปแบบ | Pattern Matching | การค้นหา pattern ใน graph |
| การข้ามผ่าน | Traversal | การเดินตาม relationships ใน graph |
| ความสัมพันธ์ | Relationship | เส้นเชื่อมระหว่าง nodes |
| คุณสมบัติ | Property | ข้อมูลที่เก็บใน node หรือ relationship |

## ปิดใช้งาน (Cleanup)

```bash
docker compose down

# ลบ data ด้วย (ถ้าต้องการเริ่มใหม่)
docker compose down -v
```
