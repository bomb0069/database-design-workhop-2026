# Lab 17: Choosing the Right Database

# เลือกฐานข้อมูลให้เหมาะกับงาน (Polyglot Persistence)

## Overview

นี่คือ **lab สุดท้าย (capstone)** ของ workshop นี้ เราจะนำความรู้ทั้งหมดมารวมกัน โดยสร้างระบบ **E-Commerce Platform** ที่ใช้หลายฐานข้อมูลทำงานร่วมกัน แต่ละตัวทำในสิ่งที่มันเก่งที่สุด

**Polyglot Persistence** = การใช้ฐานข้อมูลหลายชนิดในระบบเดียว แต่ละตัวรับผิดชอบข้อมูลที่เหมาะกับมัน

---

## สรุปฐานข้อมูลทั้งหมดที่เรียนมา (Workshop Summary)

| Database | Type | Best For | Labs |
|---|---|---|---|
| **PostgreSQL** | Relational (RDBMS) | Structured data, ACID transactions, complex queries, financial data | 01-08 |
| **MongoDB** | Document | Flexible schema, nested data, rapid iteration, product catalogs | 09-10 |
| **Neo4j** | Graph | Relationships, recommendations, network analysis, social graphs | 11-12 |
| **TimescaleDB** | Time Series | Sensor data, metrics, monitoring, IoT, time-based analytics | 13-14 |
| **Redis** | Key-Value / In-Memory | Caching, sessions, real-time counters, leaderboards, rate limiting | 15 |
| **Elasticsearch** | Search Engine | Full-text search, log analytics, faceted search, autocomplete | 16 |

---

## Decision Matrix: เมื่อไหร่ควรใช้ DB แบบไหน

### Relational Database (PostgreSQL, MySQL)

```
ใช้เมื่อ:
  [x] ข้อมูลมีโครงสร้างชัดเจน (schema ตายตัว)
  [x] ต้องการ ACID transactions (การเงิน, คำสั่งซื้อ)
  [x] มีความสัมพันธ์ระหว่างข้อมูลซับซ้อน (JOINs)
  [x] ต้องการ data integrity สูง (foreign keys, constraints)
  [x] ต้องทำ complex queries, reports, analytics

ไม่เหมาะเมื่อ:
  [ ] ข้อมูลไม่มีโครงสร้างตายตัว (schema เปลี่ยนบ่อย)
  [ ] ต้องการ horizontal scaling ง่ายๆ
  [ ] ข้อมูลเป็น graph/network (relationships ซับซ้อนมาก)
```

### Document Database (MongoDB)

```
ใช้เมื่อ:
  [x] ข้อมูลมีโครงสร้างยืดหยุ่น (แต่ละ record ต่างกันได้)
  [x] มี nested/embedded data (ข้อมูลซ้อนกัน)
  [x] ต้องการ rapid iteration (เพิ่ม/เปลี่ยน field ง่าย)
  [x] Product catalogs, content management, user profiles
  [x] ต้องการ horizontal scaling (sharding)

ไม่เหมาะเมื่อ:
  [ ] ต้องการ strict ACID transactions ข้าม collections
  [ ] มี complex JOINs ระหว่างข้อมูลจำนวนมาก
  [ ] ข้อมูลทางการเงินที่ต้องการ integrity สูงมาก
```

### Graph Database (Neo4j)

```
ใช้เมื่อ:
  [x] ข้อมูลเป็น network/graph (nodes + relationships)
  [x] ต้องการ traverse relationships (เพื่อน-ของ-เพื่อน)
  [x] Recommendation engines (คนที่ซื้อสิ่งนี้ ยังซื้อ...)
  [x] Social networks, fraud detection, knowledge graphs
  [x] ต้อง query ข้าม relationships หลายชั้น

ไม่เหมาะเมื่อ:
  [ ] ข้อมูลเป็น tabular ธรรมดา
  [ ] ไม่มี relationships ที่ซับซ้อน
  [ ] ต้องการ aggregate/summarize ข้อมูลจำนวนมาก
```

### Time Series Database (TimescaleDB, InfluxDB)

```
ใช้เมื่อ:
  [x] ข้อมูลมี timestamp เป็นหลัก
  [x] Write-heavy (เขียนข้อมูลเข้าตลอดเวลา)
  [x] IoT sensors, application metrics, monitoring
  [x] ต้อง query ตามช่วงเวลา (time-range queries)
  [x] ต้อง downsample/aggregate ข้อมูลเก่า

ไม่เหมาะเมื่อ:
  [ ] ข้อมูลไม่มี time dimension
  [ ] ต้องการ update/delete บ่อย
  [ ] ต้องการ complex relationships
```

### Key-Value Store (Redis, Memcached)

```
ใช้เมื่อ:
  [x] ต้องการความเร็วสูงสุด (sub-millisecond)
  [x] Caching (ลด load ที่ primary database)
  [x] Session management (login state)
  [x] Real-time features (counters, leaderboards)
  [x] ข้อมูลชั่วคราวที่หายได้ (ephemeral data)
  [x] Rate limiting, pub/sub messaging

ไม่เหมาะเมื่อ:
  [ ] ข้อมูลใหญ่กว่า RAM
  [ ] ต้องการ complex queries (JOIN, GROUP BY)
  [ ] ข้อมูลที่หายไม่ได้ (Redis มี persistence แต่ไม่ใช่ primary storage)
```

### Search Engine (Elasticsearch)

```
ใช้เมื่อ:
  [x] Full-text search (ค้นหาข้อความ)
  [x] Log analytics, application monitoring
  [x] Faceted search (กรองหลายมิติพร้อมกัน)
  [x] Autocomplete, suggestions
  [x] ต้องการ near real-time search

ไม่เหมาะเมื่อ:
  [ ] Primary data storage (ใช้เป็น secondary index)
  [ ] ต้องการ ACID transactions
  [ ] ข้อมูลที่ต้อง update บ่อยมากๆ
```

---

## Polyglot Persistence Architecture

### Concept

แทนที่จะใช้ database ตัวเดียวทำทุกอย่าง เราเลือกใช้ database ที่เหมาะกับงานแต่ละส่วน:

```
                    +-----------------------+
                    |    E-Commerce App     |
                    |   (Application Layer) |
                    +-----------+-----------+
                                |
            +-------------------+-------------------+
            |                   |                   |
            v                   v                   v
    +-------+-------+  +-------+-------+  +--------+------+
    |  PostgreSQL   |  |    MongoDB    |  |     Redis     |
    |  (Port 5432)  |  |  (Port 27017) |  |  (Port 6379)  |
    +---------------+  +---------------+  +---------------+
    | Users         |  | Products      |  | Sessions      |
    | Orders        |  | Categories    |  | Cache         |
    | Order Items   |  | Reviews       |  | Carts         |
    | Payments      |  |               |  | Counters      |
    +---------------+  +---------------+  +---------------+
    |               |  |               |  |               |
    | ACID          |  | Flexible      |  | Speed         |
    | Transactions  |  | Schema        |  | TTL           |
    | Integrity     |  | Nested Data   |  | Real-time     |
    | Financial     |  | Rich Queries  |  | Ephemeral     |
    +---------------+  +---------------+  +---------------+
```

### Lab 17 Architecture

```
+------------------+     +------------------+     +------------------+
|   PostgreSQL     |     |    MongoDB       |     |     Redis        |
|   (Relational)   |     |   (Document)     |     |   (Key-Value)    |
+------------------+     +------------------+     +------------------+
|                  |     |                  |     |                  |
| users            |     | products         |     | session:user:*   |
|   - id           |     |   - _id --------+---->| cache:product:*  |
|   - username     |     |   - name         |     | cart:user:*      |
|   - email        |     |   - description  |     | views:products   |
|                  |     |   - category     |     | recent:user:*    |
| orders           |     |   - price        |     | flashsale:*      |
|   - user_id (FK) |     |   - specs {}     |     | ratelimit:*      |
|   - total_amount |     |   - variants []  |     | stats:*          |
|   - status       |     |   - tags []      |     | search:popular   |
|                  |     |   - rating {}    |     |                  |
| order_items      |     |                  |     |                  |
|   - order_id (FK)|     | categories       |     |                  |
|   - mongo_prod_id+---->|   - name         |     |                  |
|   - quantity     |     |   - subcats []   |     |                  |
|   - unit_price   |     |                  |     |                  |
|                  |     | reviews          |     |                  |
| payments         |     |   - productId    |     |                  |
|   - order_id (FK)|     |   - rating       |     |                  |
|   - amount       |     |   - comment      |     |                  |
|   - status       |     |   - pros/cons?   |     |                  |
+------------------+     +------------------+     +------------------+
```

---

## Data Flow: ข้อมูลไหลอย่างไรระหว่าง 3 ฐานข้อมูล

### 1. User browses products (ดูสินค้า)

```
User -> App -> Redis (check cache:product:xxx)
                |
                +-- Cache HIT  -> return cached data (< 1ms)
                |
                +-- Cache MISS -> MongoDB (query product)
                                   |
                                   +-> App -> Redis (SET cache with TTL)
                                   +-> App -> Redis (LPUSH recent:user:x)
                                   +-> App -> Redis (ZINCRBY views:products)
                                   +-> return product data to user
```

### 2. User adds to cart (เพิ่มสินค้าลงตะกร้า)

```
User -> App -> Redis (HSET cart:user:x product_id quantity)
         |
         +-> Redis (update session cartCount)
         +-> response to user (fast!)
```

### 3. User places order (สั่งซื้อ)

```
User -> App -> PostgreSQL (BEGIN TRANSACTION)
                |
                +-> INSERT orders (สร้างคำสั่งซื้อ)
                +-> INSERT order_items (รายการสินค้า, ref mongo_product_id)
                +-> INSERT payments (สร้างรายการชำระเงิน)
                +-> COMMIT (ทุกอย่างสำเร็จ หรือไม่สำเร็จทั้งหมด)
                |
         +------+
         |
         +-> Redis (DEL cart:user:x)       -- ลบตะกร้า
         +-> Redis (INCR stats:orders:today) -- อัปเดตสถิติ
         +-> MongoDB (update product stock)  -- อัปเดต stock
         +-> Redis (DEL cache:product:xxx)   -- invalidate cache
```

### 4. Admin views dashboard (ดู dashboard)

```
Admin -> App -> Redis (GET stats:orders:today, stats:revenue:today)
          |                      -- real-time stats จาก Redis (เร็ว)
          |
          +-> PostgreSQL (SELECT ... GROUP BY ... for detailed reports)
          |                      -- รายงานละเอียดจาก PostgreSQL
          |
          +-> MongoDB (aggregate products, reviews)
                                 -- ข้อมูลสินค้า/รีวิวจาก MongoDB
```

---

## CAP Theorem (ทฤษฎี CAP)

ในระบบกระจาย (distributed system) เราเลือกได้แค่ 2 จาก 3:

```
              Consistency (C)
             /              \
            /                \
           /    เลือกได้      \
          /    แค่ 2 จาก 3    \
         /                    \
   Availability (A) ------- Partition Tolerance (P)
```

| คุณสมบัติ | ความหมาย |
|-----------|----------|
| **Consistency** (C) | ทุก node เห็นข้อมูลเหมือนกัน ณ เวลาเดียวกัน |
| **Availability** (A) | ทุก request ได้ response (ไม่ timeout) |
| **Partition Tolerance** (P) | ระบบยังทำงานได้แม้ network แบ่งส่วน |

### แต่ละ Database เลือกอะไร?

| Database | CAP | อธิบาย |
|----------|-----|--------|
| PostgreSQL | CA (single node) / CP (cluster) | เน้น Consistency - ข้อมูลถูกต้องเสมอ |
| MongoDB | CP | เน้น Consistency + Partition Tolerance |
| Redis | AP (default) / CP (with config) | เน้น Availability + Speed |
| Elasticsearch | AP | เน้น Availability - eventual consistency |
| Neo4j | CA (single) / CP (cluster) | เน้น Consistency |

> **หมายเหตุ:** CAP theorem เป็นแนวคิดให้เข้าใจ trade-offs ในทางปฏิบัติ การตั้งค่าและ deployment mode มีผลต่อคุณสมบัติที่ได้จริง

---

## Getting Started

### Prerequisites

- Docker and Docker Compose

### Start Services

```bash
cd lab17-choosing-the-right-database
docker compose up -d
```

### Verify Services

```bash
# ตรวจสอบว่าทุก service ทำงาน
docker compose ps
```

### Access Points

| Service | URL / Connection | Credentials |
|---------|-----------------|-------------|
| PostgreSQL | `localhost:5432` | workshop / workshop |
| MongoDB | `localhost:27017` | workshop / workshop |
| Redis | `localhost:6379` | (no auth) |
| pgAdmin | http://localhost:5050 | admin@workshop.com / admin |
| Mongo Express | http://localhost:8081 | admin / admin |
| RedisInsight | http://localhost:5540 | (no auth) |

### Connect via CLI

```bash
# PostgreSQL
docker exec -it lab17-postgres psql -U workshop -d workshop

# MongoDB
docker exec -it lab17-mongodb mongosh -u workshop -p workshop --authenticationDatabase admin workshop

# Redis
docker exec -it lab17-redis redis-cli
```

### Load Redis Seed Data

Redis ไม่มี auto-init เหมือน PostgreSQL/MongoDB ต้องโหลด seed data เอง:

```bash
# โหลด seed data เข้า Redis
docker exec -i lab17-redis redis-cli < init/redis/seed-data.redis
```

---

## Exercises

### Exercise 1: PostgreSQL - Transactional Data

ไฟล์: `exercises/01-postgres-exercise.sql`

ฝึก query ข้อมูลธุรกรรม:
1. ดูคำสั่งซื้อของผู้ใช้แต่ละคน พร้อมยอดรวม
2. รายงานรายได้รายเดือน (Monthly revenue report)
3. ตรวจสอบการชำระเงิน (Payment reconciliation)
4. ติดตามสถานะคำสั่งซื้อ (Order status pipeline)
5. สินค้าขายดี (Top selling products)

**คำถามชวนคิด:** ทำไมข้อมูลเหล่านี้ถึงอยู่ใน PostgreSQL?

### Exercise 2: MongoDB - Product Catalog

ไฟล์: `exercises/02-mongo-exercise.js`

ฝึก query ข้อมูลสินค้า:
1. ค้นหาสินค้าด้วย keyword (Text search)
2. กรองตาม category + ช่วงราคา
3. Aggregation: คะแนนเฉลี่ยต่อหมวดหมู่
4. ค้นหาสินค้าที่มี variant เฉพาะ (Nested query)
5. รีวิวที่มีโครงสร้างต่างกัน (Flexible schema)
6. สินค้ายอดนิยมจากรีวิว (Aggregation pipeline)

**คำถามชวนคิด:** ทำไมข้อมูลสินค้าถึงอยู่ใน MongoDB?

### Exercise 3: Redis - Caching & Real-time

ไฟล์: `exercises/03-redis-exercise.redis`

ฝึกใช้ Redis สำหรับ:
1. จัดการ Session data (GET/SET with TTL)
2. จัดการตะกร้าสินค้า (Hash operations)
3. ติดตามสินค้าที่ดูล่าสุด (List operations)
4. สินค้ายอดนิยม - Trending (Sorted set)
5. Cache-Aside pattern (check cache -> miss -> query DB -> set cache)
6. Flash sale & Rate limiting (TTL-based features)

**คำถามชวนคิด:** ทำไมข้อมูลเหล่านี้ถึงอยู่ใน Redis?

---

## Mini Project Challenge

ออกแบบ database architecture สำหรับระบบต่อไปนี้ โดยเลือกฐานข้อมูลที่เหมาะสม พร้อมอธิบายเหตุผล

### Challenge 1: Social Media Platform (แพลตฟอร์มโซเชียลมีเดีย)

ระบบที่มี:
- User profiles และ authentication
- Posts, comments, likes
- Friend/follower relationships
- News feed (timeline)
- Notifications (real-time)
- Search posts and users
- Hashtag trending

**คำถาม:**
- ข้อมูลไหนควรอยู่ใน database อะไร?
- ทำไมถึงเลือก database นั้น?
- ข้อมูลไหลระหว่าง databases อย่างไร?

<details>
<summary>ตัวอย่างคำตอบ (คลิกเพื่อดู)</summary>

| ข้อมูล | Database | เหตุผล |
|--------|----------|--------|
| Users, Authentication | PostgreSQL | ACID, structured, login ต้องถูกต้อง |
| Posts, Comments | MongoDB | Flexible schema (post มีรูป/วิดีโอ/poll ต่างกัน) |
| Friendships, Followers | Neo4j | Graph relationships, friend-of-friend queries |
| News Feed Cache | Redis | Speed, ต้องแสดงทันทีเมื่อเปิดแอป |
| Sessions, Notifications | Redis | Real-time, TTL, ephemeral |
| Search (posts, users) | Elasticsearch | Full-text search, hashtag search |

</details>

### Challenge 2: IoT Monitoring System (ระบบ monitoring IoT)

ระบบที่มี:
- Device registration and management
- Sensor data (temperature, humidity, etc.) ทุก 5 วินาที
- Alert rules and notifications
- Dashboard with real-time graphs
- Historical data analysis
- Device relationship mapping (which sensors are in which building)

**คำถาม:**
- ข้อมูลไหนควรอยู่ใน database อะไร?
- ทำไมถึงเลือก database นั้น?
- จัดการกับ high write throughput อย่างไร?

<details>
<summary>ตัวอย่างคำตอบ (คลิกเพื่อดู)</summary>

| ข้อมูล | Database | เหตุผล |
|--------|----------|--------|
| Devices, Users, Alert Rules | PostgreSQL | Structured, ACID, configuration data |
| Sensor Data (time series) | TimescaleDB | Optimized for time-series writes, retention policies |
| Device Topology | Neo4j | Building -> Floor -> Room -> Sensor relationships |
| Real-time Dashboard | Redis | Cache latest readings, pub/sub for live updates |
| Log Search, Alert History | Elasticsearch | Full-text search, log analytics |

</details>

### Challenge 3: E-Learning Platform (แพลตฟอร์มเรียนออนไลน์)

ระบบที่มี:
- User accounts (students, instructors)
- Courses with lessons (video, text, quiz)
- Student progress tracking
- Payments and subscriptions
- Course reviews and ratings
- Recommendations ("students who took this also took...")
- Search courses by keyword
- Real-time quiz leaderboard

**คำถาม:**
- ข้อมูลไหนควรอยู่ใน database อะไร?
- ทำไมถึงเลือก database นั้น?
- วาด architecture diagram แสดง data flow

<details>
<summary>ตัวอย่างคำตอบ (คลิกเพื่อดู)</summary>

| ข้อมูล | Database | เหตุผล |
|--------|----------|--------|
| Users, Payments, Subscriptions | PostgreSQL | ACID, financial data, structured |
| Courses, Lessons, Quizzes | MongoDB | Flexible (video/text/quiz ต่างกัน), nested content |
| Student Progress | PostgreSQL or MongoDB | ขึ้นกับว่าต้อง report ละเอียดแค่ไหน |
| Recommendations | Neo4j | Student-Course-Instructor relationships |
| Course Search | Elasticsearch | Full-text search, faceted filters |
| Quiz Leaderboard, Sessions | Redis | Real-time ranking, session management |

</details>

---

## Workshop Conclusion

### สิ่งที่เราได้เรียนรู้ตลอด Workshop

```
Lab 01-08: PostgreSQL (Relational Database)
  - ออกแบบ table, relationships, normalization
  - Queries, JOINs, aggregations
  - Indexes, views, functions
  - Database design challenge

Lab 09-10: MongoDB (Document Database)
  - Flexible schema design
  - Embedded vs referenced documents
  - Aggregation pipeline

Lab 11-12: Neo4j (Graph Database)
  - Nodes, relationships, properties
  - Cypher query language
  - Graph algorithms, recommendations

Lab 13-14: TimescaleDB (Time Series Database)
  - Hypertables, continuous aggregates
  - Time-series queries, retention policies
  - IoT and monitoring use cases

Lab 15: Redis (Key-Value Store)
  - Data structures (String, Hash, List, Set, Sorted Set)
  - Caching patterns, sessions, real-time features

Lab 16: Elasticsearch (Search Engine)
  - Full-text search, analyzers
  - Aggregations, faceted search

Lab 17: Polyglot Persistence (This Lab!)
  - เลือก database ให้เหมาะกับงาน
  - ใช้หลาย databases ทำงานร่วมกัน
  - Data flow ระหว่าง databases
```

### Key Takeaways

1. **ไม่มี database ที่ดีที่สุดสำหรับทุกงาน** - แต่ละตัวมีจุดเด่นและจุดด้อย
2. **เลือกจาก use case** - ดูว่าข้อมูลเป็นแบบไหน, query แบบไหน, ต้องการ consistency หรือ speed
3. **เริ่มจากสิ่งที่ง่ายที่สุด** - ถ้า PostgreSQL ทำได้ดีพอ ก็ใช้ตัวเดียว ไม่ต้องซับซ้อน
4. **เพิ่มเมื่อจำเป็น** - เพิ่ม Redis เมื่อต้องการ caching, เพิ่ม Elasticsearch เมื่อต้องการ search
5. **Polyglot Persistence มี cost** - หลาย databases = มากกว่า 1 ที่ต้องดูแล, backup, monitor

### Next Steps

หลังจบ workshop นี้ สิ่งที่ควรศึกษาต่อ:

- **Database Administration** - backup, replication, monitoring, security
- **ORM/ODM** - Prisma, TypeORM, Mongoose, SQLAlchemy
- **Migration Tools** - Flyway, Liquibase, Alembic
- **Data Modeling** - advanced patterns, denormalization strategies
- **Distributed Systems** - consensus, eventual consistency, CRDT
- **Cloud Databases** - AWS RDS, MongoDB Atlas, ElastiCache, Cloud SQL
- **NewSQL** - CockroachDB, TiDB (relational + horizontal scaling)

---

## Cleanup

```bash
# หยุด services
docker compose down

# หยุดและลบ volumes (ลบข้อมูลทั้งหมด)
docker compose down -v
```
