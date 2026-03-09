# Lab 15 - Introduction to Key-Value Database (Redis)

## จุดประสงค์ (Objectives)

- เข้าใจแนวคิดของ Key-Value Store
- รู้จัก Redis data structures ทั้ง 5 แบบ: String, Hash, List, Set, Sorted Set
- เข้าใจ TTL (Time-To-Live) และการหมดอายุของข้อมูล
- รู้จัก Pub/Sub pattern สำหรับ real-time messaging
- เข้าใจ Caching Pattern และเมื่อไหร่ควรใช้ Redis ร่วมกับ PostgreSQL

---

## Key-Value Store คืออะไร? (What is a Key-Value Store?)

Key-Value Store เป็นฐานข้อมูลประเภท NoSQL ที่เก็บข้อมูลในรูปแบบ **key-value pair** (คู่ของ key กับ value) คล้ายกับ Dictionary ใน Python หรือ Map ใน Java

```
Key                     Value
─────────────────       ──────────────────────────────
session:user:1001   →   {"userId":1001,"username":"somchai","role":"admin"}
cache:product:1     →   {"id":1,"name":"iPhone 15","price":35900}
stats:page_views    →   12345
```

### คุณสมบัติหลัก (Key Characteristics)

| คุณสมบัติ | รายละเอียด |
|---|---|
| **In-Memory** | เก็บข้อมูลใน RAM ทำให้อ่าน/เขียนเร็วมาก (sub-millisecond latency) |
| **Key-based access** | เข้าถึงข้อมูลผ่าน key เท่านั้น ไม่มี query language แบบ SQL |
| **TTL support** | ตั้งเวลาหมดอายุให้ key ได้ เหมาะกับ cache และ session |
| **Data structures** | Redis รองรับ data structures หลายแบบ ไม่ใช่แค่ string |
| **Single-threaded** | ประมวลผลทีละคำสั่ง ทำให้ไม่มีปัญหา race condition |

---

## Use Cases ที่เหมาะกับ Key-Value Store

| Use Case | ตัวอย่าง | ทำไมถึงเหมาะ |
|---|---|---|
| **Caching** | Cache ผลลัพธ์จาก database query | อ่านเร็ว, มี TTL |
| **Session Management** | เก็บ login session ของ user | เข้าถึงเร็ว, หมดอายุอัตโนมัติ |
| **Real-time Leaderboard** | กระดานผู้นำในเกม, trending products | Sorted Set เรียงอันดับอัตโนมัติ |
| **Message Queue** | คิวงาน, order processing | List ทำหน้าที่เป็น queue ได้ |
| **Pub/Sub** | Real-time notifications, chat | Built-in publish/subscribe |
| **Rate Limiting** | จำกัดจำนวน API calls ต่อนาที | Counter + TTL |
| **Online Presence** | ดูว่า user ไหน online อยู่ | Set + TTL |

---

## Redis Data Structures (โครงสร้างข้อมูลใน Redis)

Redis ไม่ใช่แค่ Key-Value Store ธรรมดา แต่รองรับ data structures หลายแบบ:

### 1. String

โครงสร้างพื้นฐานที่สุด เก็บได้ทั้ง text, number, JSON, binary data

```
Key                         Value
─────────────────────       ──────────────────────────────
session:user:1001       →   '{"userId":1001,"role":"admin"}'
cache:product:1         →   '{"id":1,"name":"iPhone 15"}'
stats:page_views        →   12345
```

**Use cases:** Session storage, caching, counters

**คำสั่งสำคัญ:**
- `SET key value` - ตั้งค่า
- `GET key` - อ่านค่า
- `SET key value EX seconds` - ตั้งค่าพร้อม TTL
- `INCR key` - เพิ่มค่าทีละ 1 (counter)
- `INCRBY key amount` - เพิ่มค่าตามจำนวนที่กำหนด

### 2. Hash

เก็บข้อมูลแบบ field-value pairs ภายใน key เดียว คล้ายกับ object หรือ row ใน table

```
Key: user:1001
┌────────────┬────────────────────┐
│ Field      │ Value              │
├────────────┼────────────────────┤
│ username   │ somchai            │
│ email      │ somchai@example.com│
│ role       │ admin              │
│ loginCount │ 42                 │
└────────────┴────────────────────┘
```

**Use cases:** User profiles, product details, configuration settings

**คำสั่งสำคัญ:**
- `HSET key field value` - ตั้งค่า field
- `HGET key field` - อ่าน field เดียว
- `HGETALL key` - อ่านทุก field
- `HINCRBY key field amount` - เพิ่มค่า field ที่เป็นตัวเลข
- `HKEYS key` - ดู field ทั้งหมด

### 3. List

Ordered collection ของ strings เรียงตามลำดับที่เพิ่มเข้าไป ใช้เป็น queue หรือ stack ได้

```
Key: queue:orders
┌───────────────────────────────────────────┐
│ [0] {"orderId":1001,"status":"pending"}   │
│ [1] {"orderId":1002,"status":"pending"}   │
│ [2] {"orderId":1003,"status":"pending"}   │
└───────────────────────────────────────────┘
```

**Use cases:** Message queue, activity feed, recent items list

**คำสั่งสำคัญ:**
- `RPUSH key value` - เพิ่มท้าย list (enqueue)
- `LPUSH key value` - เพิ่มหัว list
- `LPOP key` - ดึงออกจากหัว list (dequeue)
- `LRANGE key start stop` - อ่านช่วงของ list
- `LLEN key` - นับจำนวนสมาชิก

### 4. Set

Unordered collection ของ unique strings ไม่มีสมาชิกซ้ำ รองรับ set operations (union, intersection, difference)

```
Key: tags:product:1              Key: tags:product:2
┌─────────────────────┐          ┌─────────────────────┐
│ smartphone          │          │ smartphone          │
│ apple               │          │ samsung             │
│ premium             │          │ premium             │
│ 5g                  │          │ 5g                  │
│ flagship            │          │ android             │
└─────────────────────┘          └─────────────────────┘

SINTER tags:product:1 tags:product:2 → {smartphone, premium, 5g}
```

**Use cases:** Tags, online users tracking, unique visitors, product categories

**คำสั่งสำคัญ:**
- `SADD key member` - เพิ่มสมาชิก
- `SMEMBERS key` - ดูสมาชิกทั้งหมด
- `SISMEMBER key member` - เช็คว่าเป็นสมาชิกหรือไม่
- `SINTER key1 key2` - หา intersection
- `SUNION key1 key2` - หา union
- `SDIFF key1 key2` - หา difference
- `SCARD key` - นับจำนวนสมาชิก

### 5. Sorted Set

เหมือน Set แต่แต่ละสมาชิกมี **score** (คะแนน) กำกับ เรียงลำดับตาม score อัตโนมัติ

```
Key: leaderboard:top_buyers
┌────────────┬─────────┐
│ Member     │ Score   │
├────────────┼─────────┤
│ user:1004  │ 45890   │
│ user:1001  │ 35900   │
│ user:1003  │ 29900   │
│ user:1005  │ 12980   │
│ user:1002  │ 8990    │
└────────────┴─────────┘
```

**Use cases:** Leaderboards, trending products, priority queues, rate limiting

**คำสั่งสำคัญ:**
- `ZADD key score member` - เพิ่มสมาชิกพร้อม score
- `ZREVRANGE key start stop WITHSCORES` - ดูสมาชิกเรียงจากมากไปน้อย
- `ZREVRANK key member` - ดูอันดับ (จากมากไปน้อย)
- `ZINCRBY key amount member` - เพิ่ม score
- `ZRANGEBYSCORE key min max` - หาสมาชิกตามช่วง score

---

## TTL และการหมดอายุ (TTL & Expiry)

Redis สามารถตั้ง **TTL (Time-To-Live)** ให้กับ key ได้ เมื่อหมดเวลา key จะถูกลบอัตโนมัติ

```
SET session:user:1001 "data" EX 3600    # หมดอายุใน 3600 วินาที (1 ชั่วโมง)
TTL session:user:1001                    # ดูเวลาที่เหลือ (วินาที)
EXPIRE cache:product:1 120              # ตั้ง TTL ให้ key ที่มีอยู่แล้ว
PERSIST cache:product:1                  # ลบ TTL (ไม่หมดอายุ)
```

**ค่าที่ TTL return:**
- ตัวเลขบวก: เวลาที่เหลือ (วินาที)
- `-1`: key ไม่มี TTL (ไม่หมดอายุ)
- `-2`: key ไม่มีอยู่แล้ว (หมดอายุไปแล้วหรือไม่เคยสร้าง)

---

## Pub/Sub Concept

Redis รองรับ **Publish/Subscribe** pattern สำหรับส่งข้อความแบบ real-time

```
                    Channel: notifications:orders
                    ┌─────────────────────────────┐
Publisher ──────►   │  {"orderId":1005,...}        │  ──────► Subscriber 1
                    │                             │  ──────► Subscriber 2
                    └─────────────────────────────┘  ──────► Subscriber 3
```

- **Publisher** ส่งข้อความไปที่ channel
- **Subscriber** ฟังข้อความจาก channel
- ข้อความจะถูกส่งถึง subscriber ทุกตัวที่กำลัง subscribe อยู่ ณ ขณะนั้น
- ข้อความที่ส่งไปแล้วจะไม่ถูกเก็บไว้ (fire-and-forget)

---

## Caching Patterns (รูปแบบการทำ Cache)

### 1. Cache-Aside (Lazy Loading)

รูปแบบที่นิยมที่สุด: Application เป็นคนจัดการ cache เอง

```
App ──► Redis (cache hit?) ──► Yes ──► Return data
                              │
                              No (cache miss)
                              │
                              ▼
                         PostgreSQL
                              │
                              ▼
                         เก็บใน Redis + Return data
```

**ข้อดี:** เก็บ cache เฉพาะข้อมูลที่ถูกเรียกใช้จริง
**ข้อเสีย:** Request แรกจะช้าเสมอ (cache miss)

### 2. Write-Through

เขียนข้อมูลลง cache และ database พร้อมกัน

```
App ──► Redis (write) ──► PostgreSQL (write) ──► Return
```

**ข้อดี:** Cache ตรงกับ database เสมอ
**ข้อเสีย:** เขียนช้าลง (ต้องเขียน 2 ที่)

### 3. Write-Behind (Write-Back)

เขียนลง cache ก่อน แล้วค่อย sync ไป database ทีหลัง (asynchronous)

```
App ──► Redis (write) ──► Return
                │
                ▼ (async)
           PostgreSQL (write later)
```

**ข้อดี:** เขียนเร็วมาก
**ข้อเสีย:** อาจสูญเสียข้อมูลได้ถ้า Redis ล่มก่อน sync

---

## เริ่มต้นใช้งาน (Getting Started)

### 1. Start Services

```bash
cd lab15-intro-to-key-value-db
docker compose up -d
```

### 2. ตรวจสอบสถานะ (Check Status)

```bash
docker compose ps
```

ต้องเห็น 3 services ทำงาน:
- `lab15-redis` - Redis Server (port 6379)
- `lab15-redisinsight` - Web UI (port 5540)
- `lab15-postgres` - PostgreSQL (port 5432) สำหรับ caching use case

### 3. หยุดใช้งาน (Stop Services)

```bash
docker compose down
```

ลบข้อมูลทั้งหมด (รวม volume):
```bash
docker compose down -v
```

---

## เชื่อมต่อ Redis (Connecting to Redis)

### วิธีที่ 1: redis-cli ผ่าน Docker

```bash
docker exec -it lab15-redis redis-cli -a workshop
```

ทดสอบว่าเชื่อมต่อได้:
```
127.0.0.1:6379> PING
PONG
```

### วิธีที่ 2: RedisInsight Web UI

เปิดเบราว์เซอร์ไปที่: **http://localhost:5540**

1. คลิก **"Add Redis Database"**
2. กรอกข้อมูล:
   - Host: `redis` (ถ้าเชื่อมจาก RedisInsight container) หรือ `localhost` (ถ้าเชื่อมจากเครื่อง host)
   - Port: `6379`
   - Password: `workshop`
3. คลิก **"Add Redis Database"**

RedisInsight ช่วยให้:
- ดู key ทั้งหมดในรูปแบบ tree view
- รัน Redis commands ผ่าน workbench
- ดูข้อมูลแบบ visual (Hash, List, Set, Sorted Set)
- Monitor คำสั่งที่รันแบบ real-time

---

## โหลด Seed Data (Loading Seed Data)

Redis ไม่โหลด script อัตโนมัติเหมือน PostgreSQL ต้องโหลดข้อมูลเอง:

### วิธีที่ 1: ผ่าน redis-cli (แนะนำ)

```bash
docker exec -i lab15-redis redis-cli -a workshop < init/01-seed-data.redis
```

### วิธีที่ 2: คัดลอกจากไฟล์ไปวางใน redis-cli

1. เปิดไฟล์ `init/01-seed-data.redis` ใน editor
2. คัดลอกคำสั่งทีละบล็อก
3. วางใน redis-cli หรือ RedisInsight Workbench

### ตรวจสอบว่าโหลดข้อมูลสำเร็จ

```bash
docker exec -it lab15-redis redis-cli -a workshop DBSIZE
```

ควรเห็น key ประมาณ 20+ keys

หรือดู key ทั้งหมด:
```bash
docker exec -it lab15-redis redis-cli -a workshop KEYS '*'
```

---

## Seed Data ที่มีให้ (Available Seed Data)

| ประเภท | Key Pattern | จำนวน | รายละเอียด |
|---|---|---|---|
| String (Session) | `session:user:*` | 3 | Session data พร้อม TTL 1 ชั่วโมง |
| String (Cache) | `cache:product:*` | 3 | Product cache พร้อม TTL 5 นาที |
| String (Counter) | `stats:page_views:*` | 2 | Page view counters |
| Hash | `user:*` | 5 | User profiles (username, email, role, loginCount) |
| List (Queue) | `queue:orders` | 1 (4 items) | Order processing queue |
| List (Feed) | `feed:user:1001` | 1 (3 items) | Activity feed |
| Set (Tags) | `tags:product:*` | 3 | Product tags |
| Set (Online) | `online:users` | 1 (3 members) | Online user tracking |
| Sorted Set | `leaderboard:top_buyers` | 1 (5 members) | Buyer leaderboard |
| Sorted Set | `trending:products` | 1 (5 members) | Trending product scores |

---

## แบบฝึกหัด (Exercises)

ไฟล์แบบฝึกหัดอยู่ที่ `exercises/01-exercise.redis`

### วิธีทำแบบฝึกหัด

1. เชื่อมต่อ redis-cli:
   ```bash
   docker exec -it lab15-redis redis-cli -a workshop
   ```

2. เปิดไฟล์ `exercises/01-exercise.redis` ในโปรแกรม editor

3. คัดลอกคำสั่งจากไฟล์ไปวางใน redis-cli ทีละคำสั่ง

4. สังเกตผลลัพธ์ และลองเปลี่ยนค่าต่างๆ ดู

### หัวข้อในแบบฝึกหัด

1. **String Operations** - GET, SET, INCR, TTL
2. **Hash Operations** - HGETALL, HGET, HSET, HINCRBY
3. **List Operations** - LRANGE, LPOP, RPUSH, LLEN
4. **Set Operations** - SMEMBERS, SINTER, SUNION, SDIFF, SISMEMBER
5. **Sorted Set Operations** - ZREVRANGE, ZREVRANK, ZINCRBY, ZRANGEBYSCORE
6. **TTL & Expiry** - EXPIRE, PERSIST, TTL
7. **Pub/Sub** - SUBSCRIBE, PUBLISH
8. **Caching Layer** - Cache-Aside pattern กับ PostgreSQL

---

## เปรียบเทียบ: เมื่อไหร่ควรใช้ Redis vs PostgreSQL

| หัวข้อ | Redis | PostgreSQL |
|---|---|---|
| **ประเภท** | Key-Value Store (In-Memory) | Relational Database |
| **ความเร็ว** | เร็วมาก (sub-millisecond) | เร็วปานกลาง (milliseconds) |
| **ข้อมูลหลัก** | เก็บใน RAM | เก็บใน Disk |
| **ความทนทาน** | อาจสูญเสียข้อมูลได้ (ถ้าไม่ตั้ง persistence) | ทนทานสูง (ACID) |
| **Query** | Key-based access เท่านั้น | SQL (JOIN, subquery, aggregate) |
| **Schema** | Schema-free | Fixed schema |
| **ความสัมพันธ์** | ไม่รองรับ relationship | รองรับ relationship (FK, JOIN) |
| **ขนาดข้อมูล** | จำกัดตาม RAM | ไม่จำกัด (disk) |
| **Transaction** | จำกัด (MULTI/EXEC) | ACID เต็มรูปแบบ |

### ใช้ Redis เมื่อ:

- ต้องการ **ความเร็ว** ในการอ่าน/เขียนสูงมาก
- ข้อมูลเป็น **temporary** (cache, session, queue)
- ต้องการ **real-time** features (leaderboard, pub/sub, counters)
- ข้อมูลมีขนาดไม่ใหญ่มาก (พอเก็บใน RAM ได้)

### ใช้ PostgreSQL เมื่อ:

- ข้อมูลต้องการ **ความถูกต้องสูง** (financial, inventory)
- มี **relationship ซับซ้อน** ระหว่างข้อมูล
- ต้องการ **query ซับซ้อน** (JOIN, GROUP BY, subquery)
- ข้อมูลมีขนาดใหญ่ ต้องการ **persistent storage**

### ใช้ทั้งสองร่วมกัน (Best Practice):

ในระบบจริง มักใช้ **Redis เป็น cache layer** หน้า **PostgreSQL**:

```
Client ──► Application ──► Redis (cache) ──► PostgreSQL (primary)
```

- PostgreSQL เป็น **source of truth** (ข้อมูลหลัก)
- Redis เป็น **cache layer** (เร่งความเร็ว)
- ใช้ Cache-Aside pattern ในการจัดการ

---

## Redis Key Naming Convention (แนวทางการตั้งชื่อ Key)

ใช้ colon (`:`) เป็นตัวคั่น เพื่อสร้าง namespace:

```
object-type:id              → user:1001
object-type:id:field        → user:1001:email
action:object-type:id       → cache:product:1
scope:metric:detail         → stats:page_views:homepage
```

**แนวทาง:**
- ใช้ lowercase
- ใช้ `:` เป็นตัวคั่น (Redis convention)
- ตั้งชื่อให้สื่อความหมาย
- หลีกเลี่ยง key ที่ยาวเกินไป (ประหยัด memory)

---

## Tips

- ใช้ `KEYS '*'` เพื่อดู key ทั้งหมด (ใช้ในการเรียนรู้เท่านั้น ห้ามใช้ใน production เพราะจะ block Redis)
- ใน production ใช้ `SCAN` แทน `KEYS` เพื่อไม่ให้ block server
- ใช้ `TYPE key` เพื่อดูชนิดของ key (string, hash, list, set, zset)
- ใช้ `EXISTS key` เพื่อเช็คว่า key มีอยู่หรือไม่
- ใช้ `DEL key` เพื่อลบ key
- ใช้ `FLUSHDB` เพื่อลบข้อมูลทั้งหมดใน database ปัจจุบัน (ระวัง!)
- ใช้ `INFO` เพื่อดูข้อมูลสถิติของ Redis server
