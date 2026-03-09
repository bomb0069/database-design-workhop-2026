db = db.getSiblingDB('workshop');

// ============================================================
// Pattern 1: Embedding (comments embedded in posts)
// ============================================================
// เหมาะสำหรับข้อมูลที่อ่านพร้อมกันเสมอ (read together)
// ข้อดี: อ่านครั้งเดียวได้ข้อมูลครบ (single query)
// ข้อเสีย: document อาจใหญ่เกินไป, data duplication

db.posts_embedded.insertMany([
    {
        title: "เริ่มต้นเรียนรู้ MongoDB",
        content: "MongoDB เป็น Document Database ที่ได้รับความนิยมสูงสุด เหมาะสำหรับการเก็บข้อมูลที่มีโครงสร้างยืดหยุ่น ไม่ต้องกำหนด schema ล่วงหน้าเหมือน relational database",
        author: { name: "สมชาย", email: "somchai@example.com" },
        tags: ["mongodb", "database", "beginner"],
        comments: [
            { user: "สมหญิง", text: "บทความดีมากครับ อธิบายได้ชัดเจน", createdAt: new Date("2024-01-15") },
            { user: "วิชัย", text: "อธิบายเข้าใจง่าย เหมาะสำหรับมือใหม่", createdAt: new Date("2024-01-16") },
            { user: "อรุณ", text: "ขอบคุณสำหรับบทความครับ", createdAt: new Date("2024-01-17") }
        ],
        likes: 42,
        createdAt: new Date("2024-01-14"),
        updatedAt: new Date("2024-01-17")
    },
    {
        title: "MongoDB Aggregation Pipeline คืออะไร",
        content: "Aggregation Pipeline เป็นเครื่องมือที่ทรงพลังของ MongoDB สำหรับการประมวลผลข้อมูลแบบ pipeline โดยข้อมูลจะถูกส่งผ่านหลาย stage ตามลำดับ",
        author: { name: "สมชาย", email: "somchai@example.com" },
        tags: ["mongodb", "aggregation", "advanced"],
        comments: [
            { user: "พิมพ์", text: "เนื้อหาเข้มข้นดีค่ะ", createdAt: new Date("2024-02-11") },
            { user: "ธนา", text: "ขอตัวอย่างเพิ่มได้ไหมครับ", createdAt: new Date("2024-02-12") }
        ],
        likes: 35,
        createdAt: new Date("2024-02-10"),
        updatedAt: new Date("2024-02-12")
    },
    {
        title: "เปรียบเทียบ SQL vs NoSQL",
        content: "การเลือกใช้ SQL หรือ NoSQL ขึ้นอยู่กับลักษณะของข้อมูลและ use case ที่ต้องการ ไม่มีฐานข้อมูลใดดีที่สุดสำหรับทุกงาน",
        author: { name: "วิภา", email: "wipa@example.com" },
        tags: ["database", "nosql", "tutorial"],
        comments: [
            { user: "สมชาย", text: "เปรียบเทียบได้ครบถ้วนมาก", createdAt: new Date("2024-03-02") },
            { user: "กมล", text: "ช่วยให้ตัดสินใจเลือกได้ง่ายขึ้นครับ", createdAt: new Date("2024-03-03") },
            { user: "สมหญิง", text: "อยากได้ benchmark เปรียบเทียบด้วยค่ะ", createdAt: new Date("2024-03-04") }
        ],
        likes: 58,
        createdAt: new Date("2024-03-01"),
        updatedAt: new Date("2024-03-04")
    },
    {
        title: "Schema Design Patterns ใน MongoDB",
        content: "การออกแบบ schema ใน MongoDB แตกต่างจาก relational database อย่างมาก ต้องคิดถึง access pattern เป็นหลัก ไม่ใช่แค่ normalization",
        author: { name: "ธนา", email: "thana@example.com" },
        tags: ["mongodb", "database", "advanced", "tutorial"],
        comments: [
            { user: "วิภา", text: "เป็นเรื่องที่สำคัญมากค่ะ", createdAt: new Date("2024-03-16") },
            { user: "อรุณ", text: "ใช้ได้จริงในงานเลยครับ", createdAt: new Date("2024-03-17") }
        ],
        likes: 31,
        createdAt: new Date("2024-03-15"),
        updatedAt: new Date("2024-03-17")
    },
    {
        title: "การใช้ Index ใน MongoDB อย่างมีประสิทธิภาพ",
        content: "Index เป็นสิ่งสำคัญที่ช่วยเพิ่มความเร็วในการ query ข้อมูล แต่การสร้าง index มากเกินไปก็ส่งผลเสียต่อ write performance",
        author: { name: "กมล", email: "kamon@example.com" },
        tags: ["mongodb", "beginner", "tutorial"],
        comments: [
            { user: "สมชาย", text: "เรื่อง compound index อธิบายได้ดีมาก", createdAt: new Date("2024-04-06") },
            { user: "พิมพ์", text: "เข้าใจเรื่อง index ชัดเจนขึ้นเลยค่ะ", createdAt: new Date("2024-04-07") },
            { user: "ธนา", text: "ควรเพิ่มเรื่อง text index ด้วยครับ", createdAt: new Date("2024-04-08") }
        ],
        likes: 27,
        createdAt: new Date("2024-04-05"),
        updatedAt: new Date("2024-04-08")
    },
    {
        title: "Python กับ MongoDB: PyMongo เบื้องต้น",
        content: "PyMongo เป็น official driver สำหรับเชื่อมต่อ Python กับ MongoDB รองรับทุก feature ของ MongoDB ตั้งแต่ CRUD จนถึง aggregation",
        author: { name: "วิภา", email: "wipa@example.com" },
        tags: ["mongodb", "python", "beginner"],
        comments: [
            { user: "กมล", text: "ใช้ได้จริง ทำตามแล้วรันได้เลย", createdAt: new Date("2024-04-21") }
        ],
        likes: 19,
        createdAt: new Date("2024-04-20"),
        updatedAt: new Date("2024-04-21")
    },
    {
        title: "JavaScript กับ MongoDB: ใช้ Mongoose ODM",
        content: "Mongoose เป็น ODM (Object Document Mapper) ที่ช่วยให้การทำงานกับ MongoDB ใน Node.js ง่ายขึ้น มี schema validation, middleware, และ plugin system",
        author: { name: "อรุณ", email: "arun@example.com" },
        tags: ["mongodb", "javascript", "nosql", "tutorial"],
        comments: [
            { user: "สมชาย", text: "Mongoose ช่วยได้เยอะเลยครับ", createdAt: new Date("2024-05-02") },
            { user: "วิภา", text: "อยากได้ตัวอย่าง middleware เพิ่มค่ะ", createdAt: new Date("2024-05-03") }
        ],
        likes: 24,
        createdAt: new Date("2024-05-01"),
        updatedAt: new Date("2024-05-03")
    }
]);

print("Inserted posts_embedded: " + db.posts_embedded.countDocuments() + " documents");

// ============================================================
// Pattern 2: Referencing (comments as separate collection)
// ============================================================
// เหมาะสำหรับข้อมูลที่เปลี่ยนแปลงบ่อย หรือมีขนาดใหญ่
// ข้อดี: ไม่มี data duplication, document ไม่บวม
// ข้อเสีย: ต้อง query หลายครั้ง หรือใช้ $lookup

db.authors.insertMany([
    { name: "สมชาย", email: "somchai@example.com", bio: "นักพัฒนาซอฟต์แวร์ full-stack ประสบการณ์ 8 ปี ชอบเขียนบทความแบ่งปันความรู้", joinedAt: new Date("2023-06-01") },
    { name: "วิภา", email: "wipa@example.com", bio: "Data Engineer ที่หลงใหลเรื่อง database design และ data pipeline", joinedAt: new Date("2023-07-15") },
    { name: "ธนา", email: "thana@example.com", bio: "DevOps Engineer สนใจเรื่อง infrastructure และ database optimization", joinedAt: new Date("2023-08-20") },
    { name: "กมล", email: "kamon@example.com", bio: "Backend Developer เชี่ยวชาญ Node.js และ MongoDB", joinedAt: new Date("2023-09-10") },
    { name: "อรุณ", email: "arun@example.com", bio: "Software Architect สนใจเรื่อง system design และ scalability", joinedAt: new Date("2023-10-05") }
]);

print("Inserted authors: " + db.authors.countDocuments() + " documents");

// Get author IDs for referencing
var authors = db.authors.find().toArray();

var authorMap = {};
authors.forEach(function(a) {
    authorMap[a.name] = a._id;
});

db.posts_referenced.insertMany([
    {
        title: "เริ่มต้นเรียนรู้ MongoDB",
        content: "MongoDB เป็น Document Database ที่ได้รับความนิยมสูงสุด เหมาะสำหรับการเก็บข้อมูลที่มีโครงสร้างยืดหยุ่น ไม่ต้องกำหนด schema ล่วงหน้าเหมือน relational database",
        authorId: authorMap["สมชาย"],
        tags: ["mongodb", "database", "beginner"],
        commentCount: 3,
        likes: 42,
        createdAt: new Date("2024-01-14")
    },
    {
        title: "MongoDB Aggregation Pipeline คืออะไร",
        content: "Aggregation Pipeline เป็นเครื่องมือที่ทรงพลังของ MongoDB สำหรับการประมวลผลข้อมูลแบบ pipeline โดยข้อมูลจะถูกส่งผ่านหลาย stage ตามลำดับ",
        authorId: authorMap["สมชาย"],
        tags: ["mongodb", "aggregation", "advanced"],
        commentCount: 2,
        likes: 35,
        createdAt: new Date("2024-02-10")
    },
    {
        title: "เปรียบเทียบ SQL vs NoSQL",
        content: "การเลือกใช้ SQL หรือ NoSQL ขึ้นอยู่กับลักษณะของข้อมูลและ use case ที่ต้องการ ไม่มีฐานข้อมูลใดดีที่สุดสำหรับทุกงาน",
        authorId: authorMap["วิภา"],
        tags: ["database", "nosql", "tutorial"],
        commentCount: 3,
        likes: 58,
        createdAt: new Date("2024-03-01")
    },
    {
        title: "Schema Design Patterns ใน MongoDB",
        content: "การออกแบบ schema ใน MongoDB แตกต่างจาก relational database อย่างมาก ต้องคิดถึง access pattern เป็นหลัก ไม่ใช่แค่ normalization",
        authorId: authorMap["ธนา"],
        tags: ["mongodb", "database", "advanced", "tutorial"],
        commentCount: 2,
        likes: 31,
        createdAt: new Date("2024-03-15")
    },
    {
        title: "การใช้ Index ใน MongoDB อย่างมีประสิทธิภาพ",
        content: "Index เป็นสิ่งสำคัญที่ช่วยเพิ่มความเร็วในการ query ข้อมูล แต่การสร้าง index มากเกินไปก็ส่งผลเสียต่อ write performance",
        authorId: authorMap["กมล"],
        tags: ["mongodb", "beginner", "tutorial"],
        commentCount: 3,
        likes: 27,
        createdAt: new Date("2024-04-05")
    },
    {
        title: "Python กับ MongoDB: PyMongo เบื้องต้น",
        content: "PyMongo เป็น official driver สำหรับเชื่อมต่อ Python กับ MongoDB รองรับทุก feature ของ MongoDB ตั้งแต่ CRUD จนถึง aggregation",
        authorId: authorMap["วิภา"],
        tags: ["mongodb", "python", "beginner"],
        commentCount: 1,
        likes: 19,
        createdAt: new Date("2024-04-20")
    },
    {
        title: "JavaScript กับ MongoDB: ใช้ Mongoose ODM",
        content: "Mongoose เป็น ODM (Object Document Mapper) ที่ช่วยให้การทำงานกับ MongoDB ใน Node.js ง่ายขึ้น มี schema validation, middleware, และ plugin system",
        authorId: authorMap["อรุณ"],
        tags: ["mongodb", "javascript", "nosql", "tutorial"],
        commentCount: 2,
        likes: 24,
        createdAt: new Date("2024-05-01")
    }
]);

print("Inserted posts_referenced: " + db.posts_referenced.countDocuments() + " documents");

// Comments collection (referenced pattern)
db.comments.insertMany([
    // Comments for "เริ่มต้นเรียนรู้ MongoDB"
    { postTitle: "เริ่มต้นเรียนรู้ MongoDB", user: "สมหญิง", text: "บทความดีมากครับ อธิบายได้ชัดเจน", createdAt: new Date("2024-01-15") },
    { postTitle: "เริ่มต้นเรียนรู้ MongoDB", user: "วิชัย", text: "อธิบายเข้าใจง่าย เหมาะสำหรับมือใหม่", createdAt: new Date("2024-01-16") },
    { postTitle: "เริ่มต้นเรียนรู้ MongoDB", user: "อรุณ", text: "ขอบคุณสำหรับบทความครับ", createdAt: new Date("2024-01-17") },

    // Comments for "MongoDB Aggregation Pipeline คืออะไร"
    { postTitle: "MongoDB Aggregation Pipeline คืออะไร", user: "พิมพ์", text: "เนื้อหาเข้มข้นดีค่ะ", createdAt: new Date("2024-02-11") },
    { postTitle: "MongoDB Aggregation Pipeline คืออะไร", user: "ธนา", text: "ขอตัวอย่างเพิ่มได้ไหมครับ", createdAt: new Date("2024-02-12") },

    // Comments for "เปรียบเทียบ SQL vs NoSQL"
    { postTitle: "เปรียบเทียบ SQL vs NoSQL", user: "สมชาย", text: "เปรียบเทียบได้ครบถ้วนมาก", createdAt: new Date("2024-03-02") },
    { postTitle: "เปรียบเทียบ SQL vs NoSQL", user: "กมล", text: "ช่วยให้ตัดสินใจเลือกได้ง่ายขึ้นครับ", createdAt: new Date("2024-03-03") },
    { postTitle: "เปรียบเทียบ SQL vs NoSQL", user: "สมหญิง", text: "อยากได้ benchmark เปรียบเทียบด้วยค่ะ", createdAt: new Date("2024-03-04") },

    // Comments for "Schema Design Patterns ใน MongoDB"
    { postTitle: "Schema Design Patterns ใน MongoDB", user: "วิภา", text: "เป็นเรื่องที่สำคัญมากค่ะ", createdAt: new Date("2024-03-16") },
    { postTitle: "Schema Design Patterns ใน MongoDB", user: "อรุณ", text: "ใช้ได้จริงในงานเลยครับ", createdAt: new Date("2024-03-17") },

    // Comments for "การใช้ Index ใน MongoDB อย่างมีประสิทธิภาพ"
    { postTitle: "การใช้ Index ใน MongoDB อย่างมีประสิทธิภาพ", user: "สมชาย", text: "เรื่อง compound index อธิบายได้ดีมาก", createdAt: new Date("2024-04-06") },
    { postTitle: "การใช้ Index ใน MongoDB อย่างมีประสิทธิภาพ", user: "พิมพ์", text: "เข้าใจเรื่อง index ชัดเจนขึ้นเลยค่ะ", createdAt: new Date("2024-04-07") },
    { postTitle: "การใช้ Index ใน MongoDB อย่างมีประสิทธิภาพ", user: "ธนา", text: "ควรเพิ่มเรื่อง text index ด้วยครับ", createdAt: new Date("2024-04-08") },

    // Comments for "Python กับ MongoDB: PyMongo เบื้องต้น"
    { postTitle: "Python กับ MongoDB: PyMongo เบื้องต้น", user: "กมล", text: "ใช้ได้จริง ทำตามแล้วรันได้เลย", createdAt: new Date("2024-04-21") },

    // Comments for "JavaScript กับ MongoDB: ใช้ Mongoose ODM"
    { postTitle: "JavaScript กับ MongoDB: ใช้ Mongoose ODM", user: "สมชาย", text: "Mongoose ช่วยได้เยอะเลยครับ", createdAt: new Date("2024-05-02") },
    { postTitle: "JavaScript กับ MongoDB: ใช้ Mongoose ODM", user: "วิภา", text: "อยากได้ตัวอย่าง middleware เพิ่มค่ะ", createdAt: new Date("2024-05-03") }
]);

print("Inserted comments: " + db.comments.countDocuments() + " documents");

// ============================================================
// Pattern 3: Many-to-Many with arrays
// ============================================================
// ใช้ array ของ references เพื่อแสดงความสัมพันธ์แบบ many-to-many
// ใน relational DB ต้องสร้าง junction table แต่ใน MongoDB ใช้ array ได้เลย

db.tags_collection.insertMany([
    { name: "mongodb", postCount: 6, description: "เนื้อหาเกี่ยวกับ MongoDB" },
    { name: "database", postCount: 3, description: "เนื้อหาเกี่ยวกับฐานข้อมูลทั่วไป" },
    { name: "beginner", postCount: 3, description: "เนื้อหาสำหรับผู้เริ่มต้น" },
    { name: "advanced", postCount: 2, description: "เนื้อหาขั้นสูง" },
    { name: "tutorial", postCount: 4, description: "บทเรียนแบบ step-by-step" },
    { name: "nosql", postCount: 2, description: "เนื้อหาเกี่ยวกับ NoSQL database" },
    { name: "javascript", postCount: 1, description: "เนื้อหาเกี่ยวกับ JavaScript" },
    { name: "python", postCount: 1, description: "เนื้อหาเกี่ยวกับ Python" },
    { name: "aggregation", postCount: 1, description: "เนื้อหาเกี่ยวกับ Aggregation Pipeline" }
]);

print("Inserted tags_collection: " + db.tags_collection.countDocuments() + " documents");

print("");
print("=== Seed data loaded successfully! ===");
print("Collections created:");
print("  - posts_embedded   : " + db.posts_embedded.countDocuments() + " posts (with embedded comments)");
print("  - authors           : " + db.authors.countDocuments() + " authors");
print("  - posts_referenced  : " + db.posts_referenced.countDocuments() + " posts (with author references)");
print("  - comments          : " + db.comments.countDocuments() + " comments (separate collection)");
print("  - tags_collection   : " + db.tags_collection.countDocuments() + " tags");
