# Database Design Workshop 2026

Workshop สำหรับเรียนรู้การออกแบบฐานข้อมูล ตั้งแต่พื้นฐานจนถึงการเลือกใช้ database ที่เหมาะสมกับงาน

เริ่มจากการออกแบบ Relational Database ด้วย PostgreSQL แล้วค่อย ๆ เพิ่มความซับซ้อน จากนั้นแนะนำ database เทคโนโลยีอื่น ๆ ที่เหมาะกับงานเฉพาะทาง

## Prerequisites

- [Docker](https://www.docker.com/) และ Docker Compose
- Text editor หรือ IDE
- Terminal / Command Line พื้นฐาน

## วิธีใช้งาน

แต่ละ lab เป็น folder แยก มี `docker-compose.yml` สำหรับเริ่มต้นใช้งาน

```bash
# เข้า folder ของ lab ที่ต้องการ
cd lab01-single-table

# เริ่มต้น services
docker compose up -d

# หยุด services
docker compose down

# หยุดและลบ data ทั้งหมด
docker compose down -v
```

---

## Part 1: Relational Database (PostgreSQL)

พื้นฐานการออกแบบฐานข้อมูลเชิงสัมพันธ์ ตั้งแต่ตารางเดียวจนถึงระบบจริง

| Lab | หัวข้อ | เนื้อหา |
|-----|--------|---------|
| [Lab 01 - Single Table](lab01-single-table/) | ตารางเดียว | Data types, constraints (NOT NULL, UNIQUE, CHECK, DEFAULT), CRUD operations |
| [Lab 02 - One-to-Many](lab02-one-to-many/) | ความสัมพันธ์แบบ 1:N | Foreign keys, referential integrity, INNER JOIN, LEFT JOIN |
| [Lab 03 - Many-to-Many](lab03-many-to-many/) | ความสัมพันธ์แบบ M:N | Junction table, composite keys, JOIN หลายตาราง |
| [Lab 04 - One-to-One & Normalization](lab04-one-to-one-and-normalization/) | ความสัมพันธ์แบบ 1:1 และ Normalization | 1NF, 2NF, 3NF, denormalized vs normalized |
| [Lab 05 - Advanced Queries](lab05-advanced-queries/) | Query ขั้นสูง | Subqueries, CTEs, GROUP BY, HAVING, Window functions |
| [Lab 06 - Indexing & Performance](lab06-indexing-and-performance/) | Index และ Performance | B-tree, GIN, EXPLAIN ANALYZE, query optimization |
| [Lab 07 - Views & Functions](lab07-views-and-functions/) | Views และ Functions | Views, Materialized Views, PL/pgSQL, Triggers |
| [Lab 08 - Database Design Challenge](lab08-database-design-challenge/) | ออกแบบระบบจริง | Capstone: ระบบ E-Commerce ครบวงจร |

## Part 2: Alternative Database Technologies

เรียนรู้ database เทคโนโลยีอื่น ๆ ที่เหมาะกับงานเฉพาะทาง

### Document Database (MongoDB)

| Lab | หัวข้อ | เนื้อหา |
|-----|--------|---------|
| [Lab 09 - Intro to Document DB](lab09-intro-to-document-db/) | เริ่มต้น MongoDB | Schema-less, JSON documents, CRUD, เปรียบเทียบกับ SQL |
| [Lab 10 - Document DB Design Patterns](lab10-document-db-design-patterns/) | Design Patterns | Embedding vs Referencing, Aggregation pipeline, Blog system |

### Graph Database (Neo4j)

| Lab | หัวข้อ | เนื้อหา |
|-----|--------|---------|
| [Lab 11 - Intro to Graph DB](lab11-intro-to-graph-db/) | เริ่มต้น Neo4j | Nodes, Relationships, Cypher queries, Social network |
| [Lab 12 - Graph DB Design Patterns](lab12-graph-db-design-patterns/) | Design Patterns | Recommendation system, shortest path, pattern matching |

### Time Series Database (TimescaleDB)

| Lab | หัวข้อ | เนื้อหา |
|-----|--------|---------|
| [Lab 13 - Intro to Time Series DB](lab13-intro-to-timeseries-db/) | เริ่มต้น TimescaleDB | Hypertable, time_bucket, sensor/IoT data, Grafana |
| [Lab 14 - TimeSeries Monitoring](lab14-timeseries-monitoring/) | ระบบ Monitoring | Continuous aggregates, retention policies, Grafana dashboard |

### Key-Value Store (Redis)

| Lab | หัวข้อ | เนื้อหา |
|-----|--------|---------|
| [Lab 15 - Intro to Key-Value DB](lab15-intro-to-key-value-db/) | เริ่มต้น Redis | String, Hash, List, Set, Sorted Set, TTL, Pub/Sub, Caching |

### Search Engine (Elasticsearch)

| Lab | หัวข้อ | เนื้อหา |
|-----|--------|---------|
| [Lab 16 - Intro to Search Engine](lab16-intro-to-search-engine/) | เริ่มต้น Elasticsearch | Full-text search, inverted index, analyzers, Kibana |

### Polyglot Persistence

| Lab | หัวข้อ | เนื้อหา |
|-----|--------|---------|
| [Lab 17 - Choosing the Right Database](lab17-choosing-the-right-database/) | เลือก DB ที่เหมาะสม | Decision matrix, polyglot persistence, PostgreSQL + MongoDB + Redis |

---

## Technologies Used

| Technology | ใช้ใน Lab | หน้าที่ |
|------------|-----------|---------|
| PostgreSQL 17 | 01-08, 15, 17 | Relational database |
| pgAdmin 4 | 01-08, 17 | PostgreSQL GUI |
| MongoDB 7 | 09-10, 17 | Document database |
| Mongo Express | 09-10, 17 | MongoDB GUI |
| Neo4j 5 | 11-12 | Graph database |
| TimescaleDB | 13-14 | Time series database |
| Grafana | 13-14 | Monitoring dashboard |
| Redis 7 | 15, 17 | Key-value store |
| RedisInsight | 15, 17 | Redis GUI |
| Elasticsearch 8 | 16 | Search engine |
| Kibana 8 | 16 | Elasticsearch GUI |
