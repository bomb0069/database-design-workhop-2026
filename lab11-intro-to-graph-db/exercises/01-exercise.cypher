// === Cypher พื้นฐาน ===

// 1. ดูข้อมูล node ทั้งหมด
// MATCH (n) RETURN n

// 2. ค้นหา Person ทั้งหมด
// MATCH (p:Person) RETURN p.name, p.age, p.city, p.job

// 3. ค้นหาคนที่อยู่ใน กรุงเทพ
// MATCH (p:Person {city: 'กรุงเทพ'}) RETURN p.name

// 4. ค้นหาคนที่อายุมากกว่า 30
// MATCH (p:Person) WHERE p.age > 30 RETURN p.name, p.age

// === ความสัมพันธ์ ===

// 5. หาเพื่อนของ สมชาย
// MATCH (p:Person {name: 'สมชาย'})-[:FRIENDS_WITH]-(friend) RETURN friend.name

// 6. หาคนที่ทำงานที่ TechCorp
// MATCH (p:Person)-[:WORKS_AT]->(c:Company {name: 'TechCorp'}) RETURN p.name, p.job

// 7. หาความสนใจของ สมชาย
// MATCH (p:Person {name: 'สมชาย'})-[:INTERESTED_IN]->(i:Interest) RETURN i.name

// 8. หาคนที่สนใจ Coding
// MATCH (p:Person)-[:INTERESTED_IN]->(i:Interest {name: 'Coding'}) RETURN p.name

// 9. เพื่อนของเพื่อน (Friends of Friends) - ไม่ซ้ำกับตัวเอง
// MATCH (p:Person {name: 'สมชาย'})-[:FRIENDS_WITH]-()-[:FRIENDS_WITH]-(fof)
// WHERE fof <> p
// RETURN DISTINCT fof.name

// 10. หาคนที่มีความสนใจเหมือนกับ สมชาย (recommend friends)
// MATCH (p:Person {name: 'สมชาย'})-[:INTERESTED_IN]->(i)<-[:INTERESTED_IN]-(other)
// WHERE other <> p
// RETURN other.name, COLLECT(i.name) AS sharedInterests

// 11. หาเส้นทางความสัมพันธ์สั้นที่สุดระหว่าง 2 คน
// MATCH path = shortestPath((a:Person {name: 'สมชาย'})-[*]-(b:Person {name: 'พลอย'}))
// RETURN path

// 12. นับจำนวนเพื่อนของแต่ละคน
// MATCH (p:Person)-[:FRIENDS_WITH]-(friend)
// RETURN p.name, COUNT(friend) AS friendCount
// ORDER BY friendCount DESC

// 13. สร้าง node และ relationship ใหม่
// CREATE (newPerson:Person {name: 'ทดสอบ', age: 24, city: 'กรุงเทพ'})

// 14. สร้าง relationship ระหว่าง node ที่มีอยู่
// MATCH (a:Person {name: 'ทดสอบ'}), (b:Person {name: 'สมชาย'})
// CREATE (a)-[:FRIENDS_WITH {since: 2024}]->(b)

// 15. ลบ node (ต้องลบ relationship ก่อน)
// MATCH (p:Person {name: 'ทดสอบ'}) DETACH DELETE p

// === เปรียบเทียบกับ SQL ===
// 16. ลองคิดว่า "เพื่อนของเพื่อน" จะเขียน SQL อย่างไร?
//     (ต้องใช้ self-join หลายชั้น ซึ่งซับซ้อนกว่า Cypher มาก)
