// ============================================================
// Lab 09 - Introduction to Document Database (MongoDB)
// แบบฝึกหัด: MongoDB CRUD Operations
// ============================================================
//
// วิธีใช้:
// 1. เปิด mongosh ด้วยคำสั่ง:
//    docker exec -it lab09-mongodb mongosh -u workshop -p workshop --authenticationDatabase admin
//
// 2. คัดลอกคำสั่งด้านล่างไปรันทีละคำสั่ง
// 3. สังเกตผลลัพธ์และทำความเข้าใจ
//
// ============================================================

// เชื่อมต่อ database (Connect to database)
use workshop

// ============================================================
// READ Operations (การอ่านข้อมูล)
// ============================================================

// 1. ดูข้อมูลทั้งหมดใน collection products (Find all products)
db.products.find()

// เพิ่มความสวยงามด้วย .pretty() (จะ format JSON ให้อ่านง่าย)
// db.products.find().pretty()

// 2. ค้นหาสินค้าที่มีราคามากกว่า 500 (Find products with price > 500)
// SQL: SELECT * FROM products WHERE price > 500
db.products.find({ price: { $gt: 500 } })

// 3. ค้นหาสินค้าตาม category (Find products by category)
// SQL: SELECT * FROM products WHERE category = 'Electronics'
db.products.find({ category: "Electronics" })

// 4. ค้นหาสินค้าที่มี tag ที่กำหนด - query ใน array (Query array field)
// ไม่มี equivalent ใน SQL แบบง่าย - ต้องใช้ JOIN หรือ JSON column
db.products.find({ tags: "wireless" })

// 5. ค้นหาสินค้าตาม nested field ใน specifications (Query nested object)
// ใช้ dot notation เพื่อเข้าถึง field ที่ซ้อนอยู่
db.products.find({ "specifications.brand": "Sony" })

// 6. Projection - เลือกแสดงเฉพาะบาง field (Select specific fields)
// SQL: SELECT name, price FROM products
db.products.find({}, { name: 1, price: 1, _id: 0 })

// 7. Sort and Limit - เรียงลำดับและจำกัดจำนวน
// SQL: SELECT * FROM products ORDER BY price DESC LIMIT 3
db.products.find().sort({ price: -1 }).limit(3)

// ============================================================
// CREATE Operations (การเพิ่มข้อมูล)
// ============================================================

// 8. Insert document ใหม่ (Insert a new document)
// SQL: INSERT INTO products (name, price, ...) VALUES ('...', 450, ...)
db.products.insertOne({
    name: "Bluetooth Mouse",
    description: "เมาส์ไร้สาย Bluetooth 5.0 ประหยัดถ่าน",
    price: 450,
    category: "Electronics",
    tags: ["wireless", "bluetooth", "mouse", "ergonomic"],
    specifications: {
        brand: "Logitech",
        model: "Pebble 2",
        warranty: "1 year",
        weight: "76g",
        dimensions: { w: 10.7, h: 5.9, d: 2.7 },
        batteryType: "AA",
        batteryLife: "24 months"
    },
    stock: 60,
    isActive: true,
    createdAt: new Date()
})

// ตรวจสอบว่า insert สำเร็จ (Verify the insert)
db.products.find({ name: "Bluetooth Mouse" })

// ============================================================
// UPDATE Operations (การแก้ไขข้อมูล)
// ============================================================

// 9. Update document - เปลี่ยนราคาสินค้า (Update a field)
// SQL: UPDATE products SET price = 399 WHERE name = 'Bluetooth Mouse'
db.products.updateOne(
    { name: "Bluetooth Mouse" },
    { $set: { price: 399 } }
)

// ตรวจสอบการ update (Verify the update)
db.products.find({ name: "Bluetooth Mouse" }, { name: 1, price: 1, _id: 0 })

// 10. เพิ่ม element เข้า array (Push element to array)
// ไม่มี equivalent ตรงๆ ใน SQL - ใน Relational ต้อง INSERT row ใหม่ใน table แยก
db.products.updateOne(
    { name: "Bluetooth Mouse" },
    { $push: { tags: "office" } }
)

// ตรวจสอบ tags หลัง push (Verify tags after push)
db.products.find({ name: "Bluetooth Mouse" }, { name: 1, tags: 1, _id: 0 })

// ============================================================
// DELETE Operations (การลบข้อมูล)
// ============================================================

// 11. Delete document (ลบ document)
// SQL: DELETE FROM products WHERE name = 'Bluetooth Mouse'
db.products.deleteOne({ name: "Bluetooth Mouse" })

// ตรวจสอบว่าลบสำเร็จ (Verify deletion)
db.products.find({ name: "Bluetooth Mouse" })

// ============================================================
// AGGREGATION (การรวมข้อมูล)
// ============================================================

// 12. Aggregate: นับสินค้าในแต่ละ category และหาราคาเฉลี่ย
// SQL: SELECT category, COUNT(*) as count, AVG(price) as avgPrice
//      FROM products GROUP BY category
db.products.aggregate([
    {
        $group: {
            _id: "$category",
            count: { $sum: 1 },
            avgPrice: { $avg: "$price" }
        }
    }
])

// ============================================================
// COMPARISON: SQL vs MongoDB (เปรียบเทียบ SQL กับ MongoDB)
// ============================================================

// 13. เปรียบเทียบกับ SQL - การ query แบบหลายเงื่อนไข
// SQL:   SELECT * FROM products WHERE price > 500 AND category = 'Electronics'
// MongoDB:
db.products.find({ price: { $gt: 500 }, category: "Electronics" })

// SQL:   SELECT * FROM products WHERE category IN ('Food', 'Clothing')
// MongoDB:
db.products.find({ category: { $in: ["Food", "Clothing"] } })

// SQL:   SELECT * FROM products WHERE price BETWEEN 500 AND 2000
// MongoDB:
db.products.find({ price: { $gte: 500, $lte: 2000 } })

// SQL:   SELECT COUNT(*) FROM products WHERE isActive = true
// MongoDB:
db.products.countDocuments({ isActive: true })

// ============================================================
// BONUS: ลองกับ customers collection
// ============================================================

// ดู customers ทั้งหมด (View all customers)
db.customers.find()

// ค้นหา customer ที่มีที่อยู่ใน กรุงเทพมหานคร (Find customers in Bangkok)
db.customers.find({ "addresses.city": "กรุงเทพมหานคร" })

// ค้นหา customer ที่เปิดรับ email notifications (Find customers with email notifications on)
db.customers.find({ "preferences.notifications.email": true })

// นับจำนวน addresses ของแต่ละ customer (Count addresses per customer)
db.customers.aggregate([
    {
        $project: {
            name: 1,
            addressCount: { $size: "$addresses" }
        }
    }
])
