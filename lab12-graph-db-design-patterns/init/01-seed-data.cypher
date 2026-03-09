// ============================================
// Lab 12: Graph DB Design Patterns - Seed Data
// Recommendation / E-commerce System Graph
// ============================================

// --- Users ---
CREATE (u1:User {name: 'สมชาย', email: 'somchai@email.com', age: 28})
CREATE (u2:User {name: 'สมหญิง', email: 'somying@email.com', age: 25})
CREATE (u3:User {name: 'วิชัย', email: 'wichai@email.com', age: 32})
CREATE (u4:User {name: 'นิดา', email: 'nida@email.com', age: 27})
CREATE (u5:User {name: 'มานี', email: 'manee@email.com', age: 29})
CREATE (u6:User {name: 'พลอย', email: 'ploy@email.com', age: 26})

// --- Categories ---
CREATE (cat1:Category {name: 'Electronics'})
CREATE (cat2:Category {name: 'Books'})
CREATE (cat3:Category {name: 'Sports'})
CREATE (cat4:Category {name: 'Fashion'})

// --- Products (15 items) ---
CREATE (p1:Product {name: 'iPhone 15', price: 35900, rating: 4.5})
CREATE (p2:Product {name: 'Samsung Galaxy S24', price: 29900, rating: 4.3})
CREATE (p3:Product {name: 'AirPods Pro', price: 8990, rating: 4.7})
CREATE (p4:Product {name: 'iPad Air', price: 22900, rating: 4.6})
CREATE (p5:Product {name: 'MacBook Air', price: 42900, rating: 4.8})
CREATE (p6:Product {name: 'Clean Code', price: 890, rating: 4.9})
CREATE (p7:Product {name: 'Design Patterns', price: 1290, rating: 4.7})
CREATE (p8:Product {name: 'The Pragmatic Programmer', price: 990, rating: 4.8})
CREATE (p9:Product {name: 'Running Shoes Nike', price: 3990, rating: 4.4})
CREATE (p10:Product {name: 'Yoga Mat', price: 890, rating: 4.2})
CREATE (p11:Product {name: 'Basketball', price: 1290, rating: 4.3})
CREATE (p12:Product {name: 'T-Shirt Uniqlo', price: 590, rating: 4.1})
CREATE (p13:Product {name: 'Jeans Levi\'s', price: 2490, rating: 4.4})
CREATE (p14:Product {name: 'Backpack', price: 1990, rating: 4.5})
CREATE (p15:Product {name: 'Galaxy Buds', price: 4990, rating: 4.3})

// --- Product -> Category ---
CREATE (p1)-[:IN_CATEGORY]->(cat1)
CREATE (p2)-[:IN_CATEGORY]->(cat1)
CREATE (p3)-[:IN_CATEGORY]->(cat1)
CREATE (p4)-[:IN_CATEGORY]->(cat1)
CREATE (p5)-[:IN_CATEGORY]->(cat1)
CREATE (p15)-[:IN_CATEGORY]->(cat1)
CREATE (p6)-[:IN_CATEGORY]->(cat2)
CREATE (p7)-[:IN_CATEGORY]->(cat2)
CREATE (p8)-[:IN_CATEGORY]->(cat2)
CREATE (p9)-[:IN_CATEGORY]->(cat3)
CREATE (p10)-[:IN_CATEGORY]->(cat3)
CREATE (p11)-[:IN_CATEGORY]->(cat3)
CREATE (p12)-[:IN_CATEGORY]->(cat4)
CREATE (p13)-[:IN_CATEGORY]->(cat4)
CREATE (p14)-[:IN_CATEGORY]->(cat4)

// --- PURCHASED relationships (with date and quantity) ---
CREATE (u1)-[:PURCHASED {date: '2024-01-15', quantity: 1}]->(p1)
CREATE (u1)-[:PURCHASED {date: '2024-01-20', quantity: 1}]->(p3)
CREATE (u1)-[:PURCHASED {date: '2024-02-10', quantity: 1}]->(p6)
CREATE (u1)-[:PURCHASED {date: '2024-03-05', quantity: 1}]->(p9)
CREATE (u2)-[:PURCHASED {date: '2024-01-18', quantity: 1}]->(p1)
CREATE (u2)-[:PURCHASED {date: '2024-02-14', quantity: 1}]->(p12)
CREATE (u2)-[:PURCHASED {date: '2024-02-20', quantity: 2}]->(p6)
CREATE (u3)-[:PURCHASED {date: '2024-01-25', quantity: 1}]->(p5)
CREATE (u3)-[:PURCHASED {date: '2024-02-01', quantity: 1}]->(p7)
CREATE (u3)-[:PURCHASED {date: '2024-02-15', quantity: 1}]->(p8)
CREATE (u3)-[:PURCHASED {date: '2024-03-01', quantity: 1}]->(p3)
CREATE (u4)-[:PURCHASED {date: '2024-02-05', quantity: 1}]->(p2)
CREATE (u4)-[:PURCHASED {date: '2024-02-10', quantity: 1}]->(p10)
CREATE (u4)-[:PURCHASED {date: '2024-03-01', quantity: 1}]->(p13)
CREATE (u5)-[:PURCHASED {date: '2024-01-30', quantity: 1}]->(p9)
CREATE (u5)-[:PURCHASED {date: '2024-02-20', quantity: 1}]->(p11)
CREATE (u5)-[:PURCHASED {date: '2024-03-10', quantity: 1}]->(p6)
CREATE (u6)-[:PURCHASED {date: '2024-02-14', quantity: 1}]->(p4)
CREATE (u6)-[:PURCHASED {date: '2024-03-01', quantity: 1}]->(p14)
CREATE (u6)-[:PURCHASED {date: '2024-03-05', quantity: 1}]->(p10)

// --- REVIEWED relationships ---
CREATE (u1)-[:REVIEWED {rating: 5, comment: 'สุดยอดมาก!'}]->(p1)
CREATE (u1)-[:REVIEWED {rating: 4, comment: 'เสียงดี'}]->(p3)
CREATE (u2)-[:REVIEWED {rating: 4, comment: 'ดีมาก'}]->(p1)
CREATE (u3)-[:REVIEWED {rating: 5, comment: 'คุ้มค่ามาก'}]->(p5)
CREATE (u3)-[:REVIEWED {rating: 5, comment: 'หนังสือดีมาก'}]->(p7)
CREATE (u4)-[:REVIEWED {rating: 4, comment: 'ใช้ง่าย'}]->(p2)
CREATE (u5)-[:REVIEWED {rating: 4, comment: 'สวมใส่สบาย'}]->(p9)

// --- VIEWED relationships ---
CREATE (u1)-[:VIEWED {timestamp: '2024-03-10'}]->(p5)
CREATE (u1)-[:VIEWED {timestamp: '2024-03-10'}]->(p2)
CREATE (u2)-[:VIEWED {timestamp: '2024-03-11'}]->(p3)
CREATE (u2)-[:VIEWED {timestamp: '2024-03-11'}]->(p9)
CREATE (u4)-[:VIEWED {timestamp: '2024-03-12'}]->(p1)
CREATE (u4)-[:VIEWED {timestamp: '2024-03-12'}]->(p5)
CREATE (u6)-[:VIEWED {timestamp: '2024-03-12'}]->(p6)

// --- SIMILAR_TO relationships between products (for content-based recommendations) ---
CREATE (p1)-[:SIMILAR_TO {score: 0.85}]->(p2)
CREATE (p1)-[:SIMILAR_TO {score: 0.7}]->(p4)
CREATE (p3)-[:SIMILAR_TO {score: 0.8}]->(p15)
CREATE (p6)-[:SIMILAR_TO {score: 0.9}]->(p7)
CREATE (p6)-[:SIMILAR_TO {score: 0.85}]->(p8)
CREATE (p7)-[:SIMILAR_TO {score: 0.88}]->(p8)
CREATE (p9)-[:SIMILAR_TO {score: 0.6}]->(p10)
CREATE (p12)-[:SIMILAR_TO {score: 0.7}]->(p13)
;
