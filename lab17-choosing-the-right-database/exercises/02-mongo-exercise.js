// ============================================================
// Lab 17: Choosing the Right Database
// Exercise 2: MongoDB - Product Catalog
// ============================================================
// MongoDB ใช้สำหรับข้อมูลที่ต้องการ:
//   - Flexible schema (โครงสร้างยืดหยุ่น)
//   - Nested/embedded documents (ข้อมูลซ้อนกัน)
//   - Different shapes per document (แต่ละ document ต่างกันได้)
//   - Rich queries on diverse structures
// ============================================================

// เชื่อมต่อ: mongosh -u workshop -p workshop --authenticationDatabase admin

use workshop;

// =====================================================
// Exercise 2.1: ค้นหาสินค้าด้วย keyword (Text Search)
// Search products by keyword
// =====================================================

// TODO: ค้นหาสินค้าที่มีคำว่า "apple" หรือ "premium"
// (ใช้ $text search ที่สร้าง index ไว้แล้ว)

db.products.find(
    { $text: { $search: "apple premium" } },
    { score: { $meta: "textScore" }, name: 1, price: 1, category: 1 }
).sort({ score: { $meta: "textScore" } });


// TODO: ค้นหาสินค้าที่ชื่อมีคำว่า "Nike" (regex search)

db.products.find(
    { name: { $regex: /Nike/i } },
    { name: 1, price: 1, category: 1 }
);


// =====================================================
// Exercise 2.2: กรองตาม category + ช่วงราคา
// Filter by category and price range
// =====================================================

// TODO: หาสินค้า Electronics ที่ราคา 10,000 - 40,000 บาท

db.products.find(
    {
        category: "Electronics",
        price: { $gte: 10000, $lte: 40000 }
    },
    { name: 1, price: 1, subcategory: 1, "rating.average": 1 }
).sort({ price: 1 });


// TODO: หาสินค้าที่มี rating >= 4.5 และ isActive == true

db.products.find(
    {
        "rating.average": { $gte: 4.5 },
        isActive: true
    },
    { name: 1, price: 1, category: 1, "rating.average": 1 }
).sort({ "rating.average": -1 });


// =====================================================
// Exercise 2.3: Aggregation - คะแนนเฉลี่ยต่อหมวดหมู่
// Average rating per category
// =====================================================

// TODO: หาคะแนนเฉลี่ย, ราคาเฉลี่ย, จำนวนสินค้า ในแต่ละ category

db.products.aggregate([
    { $match: { isActive: true } },
    {
        $group: {
            _id: "$category",
            avgRating: { $avg: "$rating.average" },
            avgPrice: { $avg: "$price" },
            productCount: { $sum: 1 },
            totalReviews: { $sum: "$rating.count" }
        }
    },
    {
        $project: {
            _id: 0,
            category: "$_id",
            avgRating: { $round: ["$avgRating", 2] },
            avgPrice: { $round: ["$avgPrice", 0] },
            productCount: 1,
            totalReviews: 1
        }
    },
    { $sort: { avgRating: -1 } }
]);


// =====================================================
// Exercise 2.4: ค้นหาสินค้าที่มี variant เฉพาะ (Nested Query)
// Find products with specific variant
// =====================================================

// TODO: หาสินค้าที่มี variant สี "Black" และ stock > 10

db.products.find(
    {
        "variants": {
            $elemMatch: {
                color: { $regex: /Black/i },
                stock: { $gt: 10 }
            }
        }
    },
    {
        name: 1,
        price: 1,
        "variants.$": 1
    }
);


// TODO: หาสินค้า Fashion ที่มี size "M" หรือ "L"
// (สังเกตว่า Fashion ใช้ field 'sizes' แทน 'variants')

db.products.find(
    {
        category: "Fashion",
        "sizes.size": { $in: ["M", "L"] }
    },
    { name: 1, price: 1, sizes: 1 }
);


// =====================================================
// Exercise 2.5: รีวิวที่มีรูปภาพ + pros/cons
// Find reviews with specific structures
// =====================================================

// TODO: หารีวิวที่มีรูปภาพ (images field exists and not empty)

db.reviews.find(
    {
        images: { $exists: true, $ne: [] }
    },
    { productId: 1, username: 1, title: 1, images: 1 }
);


// TODO: หารีวิวที่มี pros/cons (flexible schema - ไม่ใช่ทุก review จะมี)

db.reviews.find(
    {
        pros: { $exists: true },
        cons: { $exists: true }
    },
    { productId: 1, username: 1, rating: 1, pros: 1, cons: 1 }
);


// =====================================================
// Exercise 2.6: สินค้ายอดนิยมจากรีวิว (Aggregation Pipeline)
// Most reviewed products with review stats
// =====================================================

// TODO: Aggregate reviews เพื่อหาสินค้าที่ได้รับรีวิวมากที่สุด

db.reviews.aggregate([
    {
        $group: {
            _id: "$productId",
            avgRating: { $avg: "$rating" },
            reviewCount: { $sum: 1 },
            totalHelpful: { $sum: "$helpful.yes" }
        }
    },
    {
        $lookup: {
            from: "products",
            localField: "_id",
            foreignField: "_id",
            as: "product"
        }
    },
    { $unwind: "$product" },
    {
        $project: {
            _id: 0,
            productId: "$_id",
            productName: "$product.name",
            avgRating: { $round: ["$avgRating", 1] },
            reviewCount: 1,
            totalHelpful: 1
        }
    },
    { $sort: { reviewCount: -1 } }
]);


// =====================================================
// คำถามชวนคิด (Think About It)
// =====================================================
// ทำไมข้อมูลสินค้าถึงอยู่ใน MongoDB?
//
// 1. Flexible Schema:
//    - Electronics มี specifications, variants
//    - Fashion มี sizes, colors, materials, careInstructions
//    - Books มี bookDetails (ISBN, author, pages)
//    - Home มี dimensions, weight, features
//    -> ถ้าอยู่ใน SQL จะต้องสร้างตารางแยกเยอะมาก
//       หรือมี NULL columns เยอะมาก
//
// 2. Nested/Embedded Documents:
//    - variants อยู่ใน product เลย (ไม่ต้อง JOIN)
//    - specifications อยู่ใน product เลย
//    - อ่านข้อมูลทั้งหมดของสินค้าได้ใน 1 query
//
// 3. Schema Evolution:
//    - เพิ่ม product type ใหม่ได้ทันที ไม่ต้อง ALTER TABLE
//    - เพิ่ม field ใหม่ได้ทันที (เช่น เพิ่ม "sustainability" score)
//    - แต่ละ product จะมี field ไม่เหมือนกันก็ได้
//
// 4. Rich Queries:
//    - Query nested fields ได้ง่าย ($elemMatch)
//    - Text search built-in
//    - Aggregation pipeline ทรงพลังมาก
