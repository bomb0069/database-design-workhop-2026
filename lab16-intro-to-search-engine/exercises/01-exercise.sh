#!/bin/bash
# ============================================
# Lab 16: Elasticsearch Exercises
# ============================================
# เปิด terminal แล้วรัน command ทีละคำสั่ง
# หรือใช้ Kibana Dev Tools (http://localhost:5601 > Dev Tools)

# === 1. ตรวจสอบ cluster health ===
# curl -s "http://localhost:9200/_cluster/health" | python3 -m json.tool

# === 2. ดูข้อมูลทั้งหมดใน index ===
# curl -s "http://localhost:9200/products/_search?pretty"

# === 3. Full-text search: ค้นหาคำว่า "ไร้สาย" ===
# curl -s "http://localhost:9200/products/_search?pretty" -H 'Content-Type: application/json' -d '{
#   "query": {
#     "match": { "description": "ไร้สาย" }
#   }
# }'

# === 4. Multi-field search: ค้นหาใน name และ description ===
# curl -s "http://localhost:9200/products/_search?pretty" -H 'Content-Type: application/json' -d '{
#   "query": {
#     "multi_match": {
#       "query": "หูฟัง bluetooth",
#       "fields": ["name^2", "description"]
#     }
#   }
# }'

# === 5. Term query (exact match): ค้นหาตาม brand ===
# curl -s "http://localhost:9200/products/_search?pretty" -H 'Content-Type: application/json' -d '{
#   "query": {
#     "term": { "brand": "Apple" }
#   }
# }'

# === 6. Range query: ราคา 1000-5000 ===
# curl -s "http://localhost:9200/products/_search?pretty" -H 'Content-Type: application/json' -d '{
#   "query": {
#     "range": { "price": { "gte": 1000, "lte": 5000 } }
#   }
# }'

# === 7. Bool query: combine multiple conditions ===
# ค้นหาสินค้า Electronics ที่ราคาไม่เกิน 10000 และมีคำว่า "wireless" ใน tags
# curl -s "http://localhost:9200/products/_search?pretty" -H 'Content-Type: application/json' -d '{
#   "query": {
#     "bool": {
#       "must": [
#         { "term": { "category": "Electronics" } },
#         { "term": { "tags": "wireless" } }
#       ],
#       "filter": [
#         { "range": { "price": { "lte": 10000 } } },
#         { "term": { "in_stock": true } }
#       ]
#     }
#   }
# }'

# === 8. Aggregation: จำนวนสินค้าในแต่ละ category ===
# curl -s "http://localhost:9200/products/_search?pretty" -H 'Content-Type: application/json' -d '{
#   "size": 0,
#   "aggs": {
#     "categories": {
#       "terms": { "field": "category" }
#     }
#   }
# }'

# === 9. Aggregation: ราคาเฉลี่ย, min, max ของแต่ละ category ===
# curl -s "http://localhost:9200/products/_search?pretty" -H 'Content-Type: application/json' -d '{
#   "size": 0,
#   "aggs": {
#     "categories": {
#       "terms": { "field": "category" },
#       "aggs": {
#         "avg_price": { "avg": { "field": "price" } },
#         "min_price": { "min": { "field": "price" } },
#         "max_price": { "max": { "field": "price" } }
#       }
#     }
#   }
# }'

# === 10. Highlight: แสดงส่วนที่ match ===
# curl -s "http://localhost:9200/products/_search?pretty" -H 'Content-Type: application/json' -d '{
#   "query": {
#     "match": { "description": "กันน้ำ" }
#   },
#   "highlight": {
#     "fields": { "description": {} }
#   }
# }'

# === 11. Sort + Pagination ===
# curl -s "http://localhost:9200/products/_search?pretty" -H 'Content-Type: application/json' -d '{
#   "query": { "match_all": {} },
#   "sort": [
#     { "rating": "desc" },
#     { "review_count": "desc" }
#   ],
#   "from": 0,
#   "size": 5
# }'

# === 12. Fuzzy search: ค้นหาแม้สะกดผิด ===
# curl -s "http://localhost:9200/products/_search?pretty" -H 'Content-Type: application/json' -d '{
#   "query": {
#     "fuzzy": {
#       "name": {
#         "value": "ipone",
#         "fuzziness": "AUTO"
#       }
#     }
#   }
# }'

# === 13. เปรียบเทียบ: SQL vs Elasticsearch ===
# SQL: SELECT * FROM products WHERE description LIKE '%ไร้สาย%' AND category = 'Electronics' ORDER BY rating DESC
# Elasticsearch: ใช้ bool query + match + term + sort (ดีกว่า LIKE เพราะเป็น full-text search แท้จริง)

# === 14. Challenge: สร้าง search query สำหรับ "ระบบค้นหาสินค้า" ===
# ต้องรองรับ: keyword search, filter by category/brand/price range/in_stock, sort by relevance/price/rating
# (ลองเขียนเอง!)
