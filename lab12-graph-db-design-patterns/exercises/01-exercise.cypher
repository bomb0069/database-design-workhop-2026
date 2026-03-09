// ============================================================
// Lab 12: Graph DB Design Patterns - Exercises
// Recommendation System Patterns สำหรับ E-commerce
// ============================================================
// วิธีใช้:
//   1. เปิด Neo4j Browser ที่ http://localhost:7474
//   2. Login ด้วย neo4j / workshop123
//   3. โหลด seed data จาก init/01-seed-data.cypher (copy-paste ทั้งหมด แล้วรัน)
//   4. ทำแบบฝึกหัดด้านล่างทีละข้อ
// ============================================================


// ============================================================
// Exercise 1: Basic - หาสินค้าที่ user ซื้อ
// (Find all products purchased by a specific user)
// ============================================================
// หาสินค้าทั้งหมดที่ สมชาย ซื้อ พร้อมวันที่ซื้อและราคาสินค้า

// TODO: เขียน query ของคุณที่นี่
// MATCH ...
// RETURN ...

// HINT: ใช้ pattern (User)-[:PURCHASED]->(Product)
// ผลลัพธ์ควรได้ 4 สินค้า: iPhone 15, AirPods Pro, Clean Code, Running Shoes Nike


// ============================================================
// Exercise 2: Collaborative Filtering
// "คนที่ซื้อสินค้านี้ ยังซื้อสินค้าอะไรอีก"
// (People who bought X also bought Y)
// ============================================================
// หาว่าคนที่ซื้อ "iPhone 15" ยังซื้ออะไรอีกบ้าง
// นับจำนวนคนที่ซื้อสินค้าแต่ละชิ้น แล้วเรียงจากมากไปน้อย

// TODO: เขียน query ของคุณที่นี่
// MATCH ...
// WHERE ...
// RETURN ...

// HINT: pattern คือ (Product)<-[:PURCHASED]-(User)-[:PURCHASED]->(OtherProduct)
//       ต้อง filter ไม่ให้สินค้าเดิม (iPhone 15) ปนมาด้วย
// ผลลัพธ์ควรเห็น: Clean Code (2 คนซื้อ), AirPods Pro (1), Running Shoes Nike (1), T-Shirt Uniqlo (1)


// ============================================================
// Exercise 3: Content-Based Filtering
// หาสินค้าที่คล้ายกับที่ user เคยซื้อ (via SIMILAR_TO)
// (Find products similar to what a user has purchased)
// ============================================================
// หาสินค้าที่คล้ายกับสินค้าที่ สมชาย เคยซื้อ
// โดยใช้ relationship SIMILAR_TO
// แสดงชื่อสินค้าที่ซื้อ -> สินค้าที่คล้าย พร้อม similarity score
// ไม่แสดงสินค้าที่ สมชาย ซื้อไปแล้ว

// TODO: เขียน query ของคุณที่นี่
// MATCH ...
// WHERE ...
// RETURN ...

// HINT: pattern คือ (User)-[:PURCHASED]->(Product)-[:SIMILAR_TO]-(SimilarProduct)
//       ใช้ NOT (u)-[:PURCHASED]->(similar) เพื่อกรองสินค้าที่ซื้อแล้วออก
//       SIMILAR_TO เป็น undirected relationship ให้ใช้ -[:SIMILAR_TO]- (ไม่ใส่ลูกศร)
// ผลลัพธ์ควรเห็น: Samsung Galaxy S24, iPad Air, Galaxy Buds, Design Patterns,
//                  The Pragmatic Programmer, Yoga Mat


// ============================================================
// Exercise 4: Recommend - Friend-based Recommendation
// หาสินค้าที่ user ยังไม่ได้ซื้อ แต่เพื่อน (คนที่ซื้อสินค้าเดียวกัน) ซื้อ
// (Recommend products that "purchase-friends" bought but the user hasn't)
// ============================================================
// สำหรับ สมชาย:
//   1. หา users ที่ซื้อสินค้าเดียวกับสมชาย (purchase-friends)
//   2. หาสินค้าที่ purchase-friends ซื้อ แต่สมชายยังไม่ได้ซื้อ
//   3. จัดอันดับตามจำนวน friends ที่ซื้อ (ยิ่งมากยิ่งน่าซื้อ)
//   4. แสดง top 5

// TODO: เขียน query ของคุณที่นี่
// MATCH ...
// WHERE ...
// RETURN ...
// ORDER BY ...
// LIMIT 5

// HINT: pattern คือ
//   (User)-[:PURCHASED]->(Product)<-[:PURCHASED]-(Friend)-[:PURCHASED]->(Recommended)
//   ต้อง filter: NOT (user)-[:PURCHASED]->(recommended)
//   ใช้ count(DISTINCT friend) เป็นตัว rank


// ============================================================
// Exercise 5: Shortest Path
// หาเส้นทางความเชื่อมโยงระหว่าง 2 users ผ่านสินค้า
// (Find the shortest connection path between two users through products)
// ============================================================
// หา shortest path ระหว่าง สมชาย กับ นิดา
// ผ่าน relationship ใดก็ได้ (PURCHASED, VIEWED, REVIEWED, SIMILAR_TO)

// TODO: เขียน query ของคุณที่นี่
// MATCH ...
// RETURN ...

// HINT: ใช้ shortestPath() function
//   MATCH p = shortestPath((u1:User {name: ...})-[*]-(u2:User {name: ...}))
//   RETURN p
// ลองดูว่าเส้นทางผ่าน node อะไรบ้าง


// ============================================================
// Exercise 6: Pattern Matching
// หา users ที่ซื้อสินค้าทั้งใน Electronics และ Books
// (Find users who purchased from both Electronics AND Books categories)
// ============================================================
// หา users ที่ซื้อสินค้าอย่างน้อย 1 ชิ้นจาก Electronics
// และซื้ออย่างน้อย 1 ชิ้นจาก Books ด้วย
// แสดงชื่อ user และชื่อสินค้าที่ซื้อในแต่ละ category

// TODO: เขียน query ของคุณที่นี่
// MATCH ...
// MATCH ...
// RETURN ...

// HINT: ใช้ 2 MATCH clauses:
//   MATCH (u:User)-[:PURCHASED]->(pe:Product)-[:IN_CATEGORY]->(cat1:Category {name: 'Electronics'})
//   MATCH (u)-[:PURCHASED]->(pb:Product)-[:IN_CATEGORY]->(cat2:Category {name: 'Books'})
// ผลลัพธ์ควรเห็น: สมชาย (iPhone 15 + AirPods Pro จาก Electronics, Clean Code จาก Books)
//                  สมหญิง (iPhone 15 จาก Electronics, Clean Code จาก Books)


// ============================================================
// Exercise 7: Aggregation - จัดอันดับสินค้าขายดี
// (Rank best-selling products)
// ============================================================
// นับจำนวนการซื้อของแต่ละสินค้า (รวม quantity)
// เรียงจากขายดีที่สุด แสดง top 5
// แสดงชื่อสินค้า, จำนวน orders, จำนวนชิ้นรวม (total quantity), และ category

// TODO: เขียน query ของคุณที่นี่
// MATCH ...
// RETURN ...
// ORDER BY ...
// LIMIT 5

// HINT: ใช้ count() สำหรับจำนวน orders และ sum(rel.quantity) สำหรับจำนวนชิ้น
//       อย่าลืม relationship property: (u)-[r:PURCHASED]->(p) แล้วใช้ r.quantity


// ============================================================
// Exercise 8: Review Analysis
// หาสินค้าที่มี average rating สูงสุด (จาก REVIEWED relationships)
// (Find products with highest average review rating)
// ============================================================
// คำนวณ average rating จาก REVIEWED relationships
// แสดงเฉพาะสินค้าที่มี review อย่างน้อย 1 รีวิว
// เรียงจาก average rating มากไปน้อย
// แสดงชื่อสินค้า, average rating, จำนวน reviews, และ comments ทั้งหมด

// TODO: เขียน query ของคุณที่นี่
// MATCH ...
// RETURN ...
// ORDER BY ...

// HINT: ใช้ avg(r.rating) สำหรับค่าเฉลี่ย และ collect(r.comment) สำหรับรวม comments
//       (u)-[r:REVIEWED]->(p:Product)


// ============================================================
// Exercise 9: SQL Comparison
// เขียน equivalent SQL query สำหรับ "People Also Bought"
// (Write the equivalent SQL for collaborative filtering to see complexity difference)
// ============================================================
// เปรียบเทียบ Cypher กับ SQL สำหรับ "คนที่ซื้อ iPhone 15 ยังซื้ออะไรอีก"
//
// Cypher (จาก Exercise 2):
// MATCH (p:Product {name: 'iPhone 15'})<-[:PURCHASED]-(u:User)-[:PURCHASED]->(other:Product)
// WHERE other <> p
// RETURN other.name, count(u) AS also_bought_count
// ORDER BY also_bought_count DESC
//
// TODO: เขียน SQL ที่ทำงานเหมือนกัน (เขียนเป็น comment)
// สมมติมี tables: users, products, purchases (user_id, product_id, date, quantity)

/*
-- SQL equivalent:
-- เขียน SQL query ของคุณที่นี่

-- HINT: ต้องใช้ self-join หรือ subquery
-- SELECT ...
-- FROM purchases p1
-- JOIN purchases p2 ON ...
-- JOIN products prod ON ...
-- WHERE ...
-- GROUP BY ...
-- ORDER BY ...
*/

// คำถามให้คิด:
// 1. SQL query ซับซ้อนกว่า Cypher อย่างไร?
// 2. ถ้าต้องการหา "friends of friends" (ระยะ 3 hops) SQL จะซับซ้อนแค่ไหน?
// 3. Performance ต่างกันอย่างไรเมื่อข้อมูลมีขนาดใหญ่?


// ============================================================
// Exercise 10: Design Challenge
// เพิ่ม WISHLIST relationship และ query recommendations จาก wishlist
// (Add WISHLIST relationships and create wishlist-based recommendations)
// ============================================================
// Part A: สร้าง WISHLIST relationships
// TODO: เพิ่ม WISHLIST relationships ตามนี้:

// สมชาย อยากได้ MacBook Air และ Design Patterns
// สมหญิง อยากได้ iPad Air และ Running Shoes Nike
// นิดา อยากได้ iPhone 15 และ Clean Code
// มานี อยากได้ AirPods Pro และ Backpack

// HINT: CREATE (u)-[:WISHLIST {added_date: '2024-03-15'}]->(p)
//       ต้อง MATCH user และ product ก่อนแล้วค่อย CREATE relationship


// Part B: Wishlist-based Recommendation
// TODO: เขียน query หาสินค้าที่ควรแนะนำให้ สมชาย โดยดูจาก:
//   1. สินค้าใน wishlist ของคนที่ซื้อสินค้าเดียวกับสมชาย
//   2. สินค้าที่คล้ายกับสินค้าใน wishlist ของสมชาย (via SIMILAR_TO)
// แสดง top 5 recommendations พร้อมเหตุผล (มาจาก wishlist ของใคร หรือคล้ายกับอะไร)


// Part C: คำถามออกแบบ (ตอบเป็น comment)
// 1. WISHLIST ควรมี properties อะไรบ้าง? (priority, added_date, price_alert?)
// 2. ถ้าต้องการทำ "price drop notification" ควรออกแบบ graph อย่างไร?
// 3. ถ้า user ซื้อสินค้าที่อยู่ใน wishlist แล้ว ควร delete WISHLIST relationship
//    หรือเปลี่ยน status? ข้อดีข้อเสียของแต่ละวิธี?
