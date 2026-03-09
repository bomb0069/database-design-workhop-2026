// ============================================================
// Lab 10: Document DB Design Patterns - Exercises
// ============================================================
// เชื่อมต่อ MongoDB ด้วย mongosh:
//   mongosh "mongodb://workshop:workshop@localhost:27017/workshop?authSource=admin"
//
// หรือใช้ Mongo Express: http://localhost:8081 (admin/admin)
// ============================================================

// เลือกใช้ database workshop
// use workshop

// ============================================================
// === ส่วนที่ 1: Embedding vs Referencing ===
// ============================================================

// 1. Embedding: ดึงโพสต์พร้อม comments ทั้งหมด (single query!)
//    ข้อสังเกต: ได้ข้อมูลครบในคำสั่งเดียว ไม่ต้อง join
db.posts_embedded.find({ title: "เริ่มต้นเรียนรู้ MongoDB" }).pretty()

// 2. Referencing: ดึงโพสต์พร้อม comments (ต้องใช้ 2 queries หรือ $lookup)
//    วิธีที่ 1: ใช้ 2 queries
//    var post = db.posts_referenced.findOne({ title: "เริ่มต้นเรียนรู้ MongoDB" })
//    db.comments.find({ postTitle: post.title })

//    วิธีที่ 2: ใช้ $lookup (คล้าย JOIN ใน SQL)
db.posts_referenced.aggregate([
    { $match: { title: "เริ่มต้นเรียนรู้ MongoDB" } },
    { $lookup: {
        from: "comments",
        localField: "title",
        foreignField: "postTitle",
        as: "comments"
    }}
])

// 3. Embedding: เพิ่ม comment ใหม่ในโพสต์
//    ใช้ $push เพื่อเพิ่ม element เข้าไปใน array
db.posts_embedded.updateOne(
    { title: "เริ่มต้นเรียนรู้ MongoDB" },
    { $push: {
        comments: {
            user: "นักเรียนใหม่",
            text: "กำลังศึกษาอยู่ครับ เข้าใจง่ายดี",
            createdAt: new Date()
        }
    }}
)

// 4. Referencing: เพิ่ม comment ใหม่ (insert ใน comments collection + update count)
//    ต้องทำ 2 operations!
db.comments.insertOne({
    postTitle: "เริ่มต้นเรียนรู้ MongoDB",
    user: "นักเรียนใหม่",
    text: "กำลังศึกษาอยู่ครับ เข้าใจง่ายดี",
    createdAt: new Date()
})
db.posts_referenced.updateOne(
    { title: "เริ่มต้นเรียนรู้ MongoDB" },
    { $inc: { commentCount: 1 } }
)

// ============================================================
// === ส่วนที่ 2: Aggregation Pipeline ===
// ============================================================

// 5. นับจำนวน comments ในแต่ละ post (embedded)
//    ใช้ $size เพื่อนับจำนวน elements ใน array
db.posts_embedded.aggregate([
    { $project: {
        title: 1,
        commentCount: { $size: "$comments" }
    }}
])

// 6. หาโพสต์ที่มี likes มากที่สุด 3 อันดับ
db.posts_embedded.find(
    {},
    { title: 1, likes: 1, _id: 0 }
).sort({ likes: -1 }).limit(3)

// 7. Group by tag: นับจำนวนโพสต์ต่อ tag
//    $unwind จะ "แตก" array ออกเป็นหลาย documents
//    เช่น post ที่มี tags: ["a","b"] จะกลายเป็น 2 documents
db.posts_embedded.aggregate([
    { $unwind: "$tags" },
    { $group: {
        _id: "$tags",
        count: { $sum: 1 }
    }},
    { $sort: { count: -1 } }
])

// 8. Aggregate: หายอดรวม likes ของแต่ละ author
db.posts_embedded.aggregate([
    { $group: {
        _id: "$author.name",
        totalLikes: { $sum: "$likes" },
        postCount: { $sum: 1 }
    }},
    { $sort: { totalLikes: -1 } }
])

// 9. $match + $group: โพสต์ที่มี likes > 20 grouped by tag
//    $match ทำหน้าที่เหมือน WHERE ใน SQL
db.posts_embedded.aggregate([
    { $match: { likes: { $gt: 20 } } },
    { $unwind: "$tags" },
    { $group: {
        _id: "$tags",
        count: { $sum: 1 },
        avgLikes: { $avg: "$likes" }
    }},
    { $sort: { count: -1 } }
])

// ============================================================
// === ส่วนที่ 3: Schema Design Challenge ===
// ============================================================

// 10. ออกแบบ schema สำหรับ e-commerce product catalog
//     ลองคิดว่าควรใช้ embedding หรือ referencing สำหรับ:
//
//     a) Product Reviews:
//        - ทางเลือก: embed ใน product document หรือแยก collection?
//        - คิดถึง: reviews อาจมีจำนวนมาก (หลายพัน), มักแสดงแบบ pagination
//        - คำตอบแนะนำ: _______________
//
//     b) Product Categories:
//        - ทางเลือก: embed category info หรือ reference ไป categories collection?
//        - คิดถึง: category เปลี่ยนชื่อบ่อยไหม?, ต้องแสดง category tree ไหม?
//        - คำตอบแนะนำ: _______________
//
//     c) Product Variants (สี, ไซส์):
//        - ทางเลือก: embed variants หรือแยก collection?
//        - คิดถึง: variants มักถูกอ่านพร้อมกับ product เสมอ, จำนวนไม่มาก
//        - คำตอบแนะนำ: _______________
//
//     ตัวอย่าง schema ที่ออกแบบ:
//     db.products.insertOne({
//         name: "เสื้อยืดคอกลม",
//         price: 350,
//         categoryId: ObjectId("..."),        // reference - category อาจเปลี่ยนชื่อ
//         variants: [                          // embed - อ่านพร้อม product, จำนวนน้อย
//             { color: "ดำ", size: "M", stock: 15 },
//             { color: "ขาว", size: "L", stock: 8 }
//         ],
//         recentReviews: [                     // embed เฉพาะ 3 reviews ล่าสุด (subset pattern)
//             { user: "...", rating: 5, text: "...", createdAt: new Date() }
//         ],
//         reviewCount: 42,
//         avgRating: 4.3
//     })

// ============================================================
// === ส่วนที่ 4: เปรียบเทียบ Embedding vs Referencing ===
// ============================================================

// 11. Performance test: อ่านโพสต์พร้อม comments
//     Embedded: ใช้ query เดียว
db.posts_embedded.find({ title: "เริ่มต้นเรียนรู้ MongoDB" }).explain("executionStats")

//     Referenced: ต้อง 2 queries หรือ $lookup
db.posts_referenced.aggregate([
    { $match: { title: "เริ่มต้นเรียนรู้ MongoDB" } },
    { $lookup: {
        from: "comments",
        localField: "title",
        foreignField: "postTitle",
        as: "comments"
    }}
]).explain("executionStats")

// 12. Update challenge: เปลี่ยนชื่อ author "สมชาย" เป็น "สมชาย วงศ์ไพศาล"
//     Embedded: ต้อง update ทุก document ที่มี author นี้ (data duplication!)
db.posts_embedded.updateMany(
    { "author.name": "สมชาย" },
    { $set: { "author.name": "สมชาย วงศ์ไพศาล" } }
)
//     ลองนับว่า update กี่ documents?
//     ปัญหา: ถ้ามี 1 ล้าน posts ของ author คนนี้ ต้อง update ทั้ง 1 ล้าน!

//     Referenced: update ที่เดียวใน authors collection
db.authors.updateOne(
    { name: "สมชาย" },
    { $set: { name: "สมชาย วงศ์ไพศาล" } }
)
//     update แค่ 1 document! ทุก post ที่ reference ไปจะได้ชื่อใหม่อัตโนมัติ

// ============================================================
// === สรุป: เลือก Embedding เมื่อ... ===
// ============================================================
// - ข้อมูลถูกอ่านพร้อมกันเสมอ (read together)
// - ข้อมูลลูกมีจำนวนน้อยและจำกัด (bounded)
// - ข้อมูลไม่ค่อยเปลี่ยนแปลง
// - ต้องการ performance ในการอ่านสูงสุด
//
// === สรุป: เลือก Referencing เมื่อ... ===
// - ข้อมูลลูกมีจำนวนมากหรือเพิ่มขึ้นเรื่อยๆ (unbounded)
// - ข้อมูลถูกเข้าถึงแยกจากกัน (accessed independently)
// - ข้อมูลเปลี่ยนแปลงบ่อย (frequently updated)
// - ต้องการหลีกเลี่ยง data duplication
