# Lab 16: Introduction to Search Engine (Elasticsearch)

## Search Engine คืออะไร?

Search Engine Database คือฐานข้อมูลที่ออกแบบมาเพื่อ **การค้นหาข้อความ (full-text search)** โดยเฉพาะ ต่างจากฐานข้อมูลแบบ relational ที่ใช้ `LIKE '%keyword%'` ซึ่งช้าและไม่ฉลาด Search Engine ใช้เทคนิคพิเศษที่ทำให้ค้นหาได้เร็วและแม่นยำกว่ามาก

### ทำไมต้องใช้ Search Engine?

| ปัญหาของ SQL LIKE | Search Engine แก้ปัญหาได้ |
|---|---|
| `LIKE '%keyword%'` ต้อง scan ทุกแถว (slow) | ใช้ Inverted Index ค้นหาเร็วมาก |
| ไม่รองรับการตัดคำ (tokenization) | ตัดคำอัตโนมัติ รองรับหลายภาษา |
| ไม่มีการจัดอันดับผลลัพธ์ (relevance) | จัดอันดับตามความเกี่ยวข้อง (scoring) |
| สะกดผิดหาไม่เจอ | รองรับ fuzzy search (typo tolerance) |
| ไม่มี synonym, stemming | รองรับคำพ้อง, การผันคำ |

## Key Concepts (แนวคิดสำคัญ)

### 1. Inverted Index

หัวใจของ Search Engine คือ **Inverted Index** -- โครงสร้างข้อมูลที่เก็บ mapping จาก "คำ" ไปยัง "เอกสารที่มีคำนั้น"

```
ปกติ (Forward Index):
  Doc 1 -> ["หูฟัง", "ไร้สาย", "Apple"]
  Doc 2 -> ["หูฟัง", "ครอบหู", "Sony"]

Inverted Index:
  "หูฟัง"   -> [Doc 1, Doc 2]
  "ไร้สาย"  -> [Doc 1]
  "Apple"   -> [Doc 1]
  "ครอบหู"  -> [Doc 2]
  "Sony"    -> [Doc 2]
```

เมื่อค้นหาคำว่า "หูฟัง" ระบบจะรู้ทันทีว่าอยู่ใน Doc 1 และ Doc 2 โดยไม่ต้อง scan ทุกเอกสาร

### 2. Tokenizer & Analyzer

**Analyzer** คือ pipeline ที่แปลงข้อความเป็น token (คำ) สำหรับจัดเก็บใน index

```
ข้อความ: "หูฟังไร้สายจาก Apple ตัดเสียงรบกวน"
         ↓
Tokenizer: ["หูฟังไร้สายจาก", "Apple", "ตัดเสียงรบกวน"]
         ↓
Filter (lowercase): ["หูฟังไร้สายจาก", "apple", "ตัดเสียงรบกวน"]
```

Analyzer ประกอบด้วย:
- **Character Filters** -- แปลง character ก่อน tokenize (เช่น ลบ HTML tags)
- **Tokenizer** -- ตัดข้อความเป็น token (เช่น standard, whitespace, thai)
- **Token Filters** -- แปลง token (เช่น lowercase, stemming, synonym)

### 3. Relevance Scoring (BM25)

Elasticsearch ใช้ **BM25 algorithm** ในการคำนวณคะแนนความเกี่ยวข้อง:

- **TF (Term Frequency)** -- คำที่ปรากฏบ่อยในเอกสารได้คะแนนสูง
- **IDF (Inverse Document Frequency)** -- คำที่หายากในทุกเอกสารมีความสำคัญมากกว่า
- **Field Length** -- เอกสารที่สั้นกว่าและมีคำค้นหาจะได้คะแนนสูงกว่า

ตัวอย่าง: ค้นหา "database" -- เอกสารที่มีคำว่า "database" 5 ครั้ง ใน 10 คำ จะได้คะแนนสูงกว่าเอกสารที่มี "database" 5 ครั้ง ใน 1000 คำ

## Elasticsearch Concepts

### Index, Document, Mapping

| Elasticsearch | เปรียบเทียบกับ SQL |
|---|---|
| **Index** | Table |
| **Document** | Row |
| **Field** | Column |
| **Mapping** | Schema |
| **Shard** | Partition |
| **Replica** | Replication |

- **Index** -- ที่เก็บ document (เหมือน table ใน SQL)
- **Document** -- ข้อมูล 1 รายการ เก็บในรูปแบบ JSON (เหมือน row ใน SQL)
- **Mapping** -- กำหนดโครงสร้างและชนิดข้อมูลของ field (เหมือน schema ใน SQL)
- **Shard** -- ส่วนย่อยของ index ที่กระจายไปยัง node ต่าง ๆ เพื่อกระจายภาระงาน
- **Replica** -- สำเนาของ shard เพื่อเพิ่มความทนทานและรองรับการอ่านพร้อมกัน

### Field Types ที่สำคัญ

| Type | ใช้เมื่อไหร่ | ตัวอย่าง |
|---|---|---|
| `text` | ข้อความที่ต้องการ full-text search | name, description |
| `keyword` | ค่าที่ต้องการ exact match, aggregation | category, brand, tags |
| `float` / `integer` | ตัวเลข, range query | price, rating |
| `boolean` | true/false | in_stock |
| `date` | วันที่ | created_at |
| `object` | ข้อมูลซ้อน (nested JSON) | specifications |

> **สำคัญ:** `text` จะถูก analyze (ตัดคำ) แต่ `keyword` จะไม่ถูก analyze (เก็บทั้ง string)

## SQL vs Elasticsearch Comparison

| Operation | SQL | Elasticsearch |
|---|---|---|
| Full-text search | `WHERE description LIKE '%ไร้สาย%'` | `{ "match": { "description": "ไร้สาย" } }` |
| Exact match | `WHERE brand = 'Apple'` | `{ "term": { "brand": "Apple" } }` |
| Range | `WHERE price BETWEEN 1000 AND 5000` | `{ "range": { "price": { "gte": 1000, "lte": 5000 } } }` |
| Multiple conditions | `WHERE ... AND ... AND ...` | `{ "bool": { "must": [...], "filter": [...] } }` |
| Sorting | `ORDER BY rating DESC` | `"sort": [{ "rating": "desc" }]` |
| Pagination | `LIMIT 10 OFFSET 20` | `"from": 20, "size": 10` |
| Count by group | `GROUP BY category` | `"aggs": { "terms": { "field": "category" } }` |
| Typo tolerance | ไม่รองรับ | `{ "fuzzy": { "name": { "value": "ipone" } } }` |
| Relevance ranking | ไม่รองรับ | อัตโนมัติ (BM25 scoring) |

## Query Types Overview

### 1. match -- Full-text search
ค้นหาข้อความที่ผ่าน analyzer แล้ว เหมาะสำหรับค้นหาใน `text` field

### 2. multi_match -- ค้นหาหลาย field
ค้นหาข้อความเดียวกันในหลาย field พร้อมกัน พร้อม boosting (เช่น `name^2` ให้น้ำหนัก name มากกว่า)

### 3. term -- Exact match
ค้นหาค่าที่ตรงเป๊ะ ไม่ผ่าน analyzer เหมาะสำหรับ `keyword`, `boolean`, `integer` field

### 4. range -- ช่วงค่า
ค้นหาข้อมูลที่อยู่ในช่วงที่กำหนด (gte, gt, lte, lt)

### 5. bool -- รวมหลายเงื่อนไข
รวม query หลายตัวเข้าด้วยกัน:
- **must** -- ต้องตรง (มีผลต่อ score)
- **should** -- ควรตรง (เพิ่ม score ถ้าตรง)
- **must_not** -- ต้องไม่ตรง
- **filter** -- ต้องตรง (ไม่มีผลต่อ score, เร็วกว่า must)

### 6. fuzzy -- ค้นหาแม้สะกดผิด
รองรับ typo โดยใช้ edit distance (Levenshtein distance)

## Aggregations Overview

Aggregation ใน Elasticsearch เทียบเท่ากับ `GROUP BY` + aggregate functions ใน SQL:

- **Terms Aggregation** -- นับจำนวนตาม field (เหมือน `GROUP BY ... COUNT(*)`)
- **Avg / Min / Max / Sum** -- คำนวณค่าสถิติ
- **Nested Aggregation** -- aggregation ซ้อน aggregation

## Use Case: ระบบค้นหาสินค้า (Product Search)

ในแล็บนี้เราจะสร้างระบบค้นหาสินค้า 20 รายการ ครอบคลุม:
- Electronics (มือถือ, หูฟัง, โน้ตบุ๊ค, เมาส์, คีย์บอร์ด, ลำโพง)
- Fashion (เสื้อ, กางเกง, กระเป๋า, เสื้อกันหนาว)
- Sports (รองเท้าวิ่ง, แผ่นโยคะ, ดัมเบล)
- Books (หนังสือ programming, database)
- Home (กระทะ, หม้อหุงข้าว, ที่นอน)

## Setup

### 1. Start services

```bash
cd lab16-intro-to-search-engine
docker compose up -d
```

### 2. Wait for Elasticsearch to be ready

```bash
# ตรวจสอบว่า Elasticsearch พร้อมใช้งาน
curl -s http://localhost:9200
```

คุณควรจะเห็น response แบบนี้:
```json
{
  "name": "...",
  "cluster_name": "docker-cluster",
  "version": {
    "number": "8.12.0"
  },
  "tagline": "You Know, for Search"
}
```

### 3. Load seed data

```bash
bash init/01-seed-data.sh
```

### 4. Verify data

```bash
curl -s "http://localhost:9200/products/_count?pretty"
```

ควรได้ `"count": 20`

## Kibana Dev Tools

นอกจากใช้ `curl` คุณสามารถใช้ **Kibana Dev Tools** ได้:

1. เปิด browser ไปที่ http://localhost:5601
2. ไปที่ **Management > Dev Tools** (หรือกด shortcut ที่เมนูด้านซ้าย)
3. พิมพ์ query ในรูปแบบ:

```
GET /products/_search
{
  "query": {
    "match": { "description": "ไร้สาย" }
  }
}
```

> Kibana Dev Tools สะดวกกว่า curl เพราะมี autocomplete, syntax highlighting, และ response formatting

## Exercises

ทำแบบฝึกหัดใน `exercises/01-exercise.sh`:

1. ตรวจสอบ cluster health
2. ดูข้อมูลทั้งหมด
3. Full-text search (match)
4. Multi-field search (multi_match)
5. Exact match (term)
6. Range query
7. Bool query (combine conditions)
8. Aggregation (count by category)
9. Nested aggregation (stats per category)
10. Highlight matched text
11. Sort + Pagination
12. Fuzzy search (typo tolerance)
13. SQL vs Elasticsearch comparison
14. Challenge: สร้าง search query สำหรับระบบค้นหาสินค้า

## Cleanup

```bash
docker compose down
docker compose down -v  # ลบ volumes ด้วย
```

## Further Reading

- [Elasticsearch Official Guide](https://www.elastic.co/guide/en/elasticsearch/reference/8.12/index.html)
- [Inverted Index Explained](https://www.elastic.co/guide/en/elasticsearch/reference/current/documents-indices.html)
- [BM25 Scoring](https://www.elastic.co/guide/en/elasticsearch/reference/current/index-modules-similarity.html)
- [Kibana Dev Tools](https://www.elastic.co/guide/en/kibana/current/console-kibana.html)
