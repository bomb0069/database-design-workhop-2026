db = db.getSiblingDB('workshop');

// ============================================================
// Collection: products
// แสดงความยืดหยุ่นของ Document Model - สินค้าแต่ละประเภท
// มี specifications ที่แตกต่างกันได้โดยไม่ต้องเปลี่ยน schema
// ============================================================

db.products.insertMany([
    // --- Electronics ---
    {
        name: "Wireless Headphones",
        description: "หูฟังไร้สายคุณภาพสูง พร้อมระบบตัดเสียงรบกวน",
        price: 2990,
        category: "Electronics",
        tags: ["wireless", "audio", "bluetooth", "noise-cancelling"],
        specifications: {
            brand: "Sony",
            model: "WH-1000XM5",
            warranty: "2 years",
            weight: "250g",
            dimensions: { w: 19, h: 22, d: 7 }
        },
        stock: 45,
        isActive: true,
        createdAt: new Date("2026-01-15")
    },
    {
        name: "Mechanical Keyboard",
        description: "คีย์บอร์ดเชิงกลสำหรับนักพิมพ์และเกมเมอร์",
        price: 3500,
        category: "Electronics",
        tags: ["keyboard", "mechanical", "gaming", "rgb"],
        specifications: {
            brand: "Keychron",
            model: "Q1 Pro",
            warranty: "1 year",
            weight: "1.7kg",
            dimensions: { w: 33, h: 14, d: 4 },
            switchType: "Gateron Brown",
            connectivity: ["USB-C", "Bluetooth"]
        },
        stock: 30,
        isActive: true,
        createdAt: new Date("2026-01-20")
    },
    {
        name: "USB-C Hub",
        description: "ฮับ USB-C แบบ 7-in-1 สำหรับ Laptop",
        price: 1290,
        category: "Electronics",
        tags: ["usb-c", "hub", "adapter", "laptop"],
        specifications: {
            brand: "Anker",
            model: "PowerExpand 7-in-1",
            warranty: "18 months",
            weight: "120g",
            dimensions: { w: 11, h: 3, d: 1.5 },
            ports: ["HDMI", "USB-A x2", "USB-C", "SD", "microSD", "Ethernet"]
        },
        stock: 80,
        isActive: true,
        createdAt: new Date("2026-02-01")
    },
    {
        name: "Portable Speaker",
        description: "ลำโพงพกพากันน้ำ เสียงดี เบสแน่น",
        price: 1890,
        category: "Electronics",
        tags: ["wireless", "audio", "bluetooth", "waterproof", "portable"],
        specifications: {
            brand: "JBL",
            model: "Flip 6",
            warranty: "1 year",
            weight: "550g",
            dimensions: { w: 17.8, h: 6.8, d: 7.2 },
            batteryLife: "12 hours",
            waterproofRating: "IP67"
        },
        stock: 25,
        isActive: true,
        createdAt: new Date("2026-02-10")
    },

    // --- Food ---
    {
        name: "Organic Green Tea",
        description: "ชาเขียวออร์แกนิกจากเชียงราย คัดเฉพาะยอดอ่อน",
        price: 350,
        category: "Food",
        tags: ["organic", "tea", "healthy", "beverage"],
        specifications: {
            weight: "200g",
            ingredients: ["organic green tea leaves"],
            allergens: [],
            expiryDays: 365,
            origin: "Chiang Rai, Thailand",
            certification: "USDA Organic"
        },
        stock: 200,
        isActive: true,
        createdAt: new Date("2026-02-15")
    },
    {
        name: "Dark Chocolate Bar",
        description: "ช็อกโกแลตดาร์กคราฟท์ 72% โกโก้จากจันทบุรี",
        price: 189,
        category: "Food",
        tags: ["chocolate", "dark", "craft", "snack"],
        specifications: {
            weight: "80g",
            ingredients: ["cacao beans", "cacao butter", "sugar", "vanilla"],
            allergens: ["milk", "soy"],
            expiryDays: 180,
            cocoaPercentage: 72
        },
        stock: 150,
        isActive: true,
        createdAt: new Date("2026-02-18")
    },
    {
        name: "Mixed Nuts Pack",
        description: "ถั่วรวม 5 ชนิด อบไม่ใส่เกลือ",
        price: 259,
        category: "Food",
        tags: ["nuts", "healthy", "snack", "protein"],
        specifications: {
            weight: "400g",
            ingredients: ["almonds", "cashews", "walnuts", "macadamia", "pistachios"],
            allergens: ["tree nuts"],
            expiryDays: 270,
            nutritionPer100g: {
                calories: 607,
                protein: "20g",
                fat: "54g",
                carbohydrates: "18g"
            }
        },
        stock: 100,
        isActive: true,
        createdAt: new Date("2026-03-01")
    },

    // --- Clothing ---
    {
        name: "Cotton T-Shirt",
        description: "เสื้อยืดคอกลม ผ้าฝ้ายออร์แกนิก 100%",
        price: 590,
        category: "Clothing",
        tags: ["cotton", "organic", "casual", "unisex"],
        specifications: {
            size: "M",
            color: "Navy Blue",
            material: "100% Organic Cotton",
            careInstructions: ["Machine wash cold", "Do not bleach", "Tumble dry low", "Iron low heat"]
        },
        stock: 120,
        isActive: true,
        createdAt: new Date("2026-02-20")
    },
    {
        name: "Running Shoes",
        description: "รองเท้าวิ่งน้ำหนักเบา รองรับแรงกระแทกดี",
        price: 3290,
        category: "Clothing",
        tags: ["shoes", "running", "sport", "lightweight"],
        specifications: {
            size: "42",
            color: "Black/Red",
            material: "Mesh upper, EVA sole",
            careInstructions: ["Wipe clean with damp cloth", "Air dry only", "Do not machine wash"],
            weight: "280g",
            dropHeight: "8mm"
        },
        stock: 35,
        isActive: true,
        createdAt: new Date("2026-03-01")
    },
    {
        name: "Denim Jacket",
        description: "แจ็คเก็ตยีนส์ทรง Classic สีฟอกธรรมชาติ",
        price: 1890,
        category: "Clothing",
        tags: ["denim", "jacket", "casual", "classic"],
        specifications: {
            size: "L",
            color: "Light Blue Wash",
            material: "100% Cotton Denim",
            careInstructions: ["Machine wash cold inside out", "Do not bleach", "Hang dry", "Iron medium heat"],
            fit: "Regular",
            pockets: 4
        },
        stock: 20,
        isActive: false,
        createdAt: new Date("2026-01-10")
    }
]);

print("Inserted 10 products successfully.");

// ============================================================
// Collection: customers
// แสดง Embedding Pattern - ฝัง addresses ไว้ใน document เดียวกัน
// แทนที่จะแยก table เหมือนใน Relational DB
// ============================================================

db.customers.insertMany([
    {
        name: "สมชาย ใจดี",
        email: "somchai@example.com",
        phone: "081-234-5678",
        memberSince: new Date("2025-06-15"),
        addresses: [
            {
                label: "home",
                street: "123/45 ซอยสุขุมวิท 55",
                district: "วัฒนา",
                city: "กรุงเทพมหานคร",
                postalCode: "10110",
                isDefault: true
            },
            {
                label: "work",
                street: "999 อาคาร ABC ชั้น 15 ถนนสีลม",
                district: "บางรัก",
                city: "กรุงเทพมหานคร",
                postalCode: "10500",
                isDefault: false
            }
        ],
        preferences: {
            language: "th",
            currency: "THB",
            notifications: { email: true, sms: false }
        }
    },
    {
        name: "วิภา รักเรียน",
        email: "wipa@example.com",
        phone: "089-876-5432",
        memberSince: new Date("2025-08-20"),
        addresses: [
            {
                label: "home",
                street: "88/12 หมู่บ้านพฤกษา ถนนรังสิต-นครนายก",
                district: "ธัญบุรี",
                city: "ปทุมธานี",
                postalCode: "12110",
                isDefault: true
            }
        ],
        preferences: {
            language: "th",
            currency: "THB",
            notifications: { email: true, sms: true }
        }
    },
    {
        name: "John Smith",
        email: "john.smith@example.com",
        phone: "092-111-2222",
        memberSince: new Date("2025-10-01"),
        addresses: [
            {
                label: "home",
                street: "42 Sukhumvit Road Soi 24",
                district: "Khlong Toei",
                city: "Bangkok",
                postalCode: "10110",
                isDefault: true
            },
            {
                label: "vacation",
                street: "55/3 Moo 5 Beach Road",
                district: "Bo Phut",
                city: "Koh Samui",
                postalCode: "84320",
                isDefault: false
            }
        ],
        preferences: {
            language: "en",
            currency: "THB",
            notifications: { email: true, sms: false }
        }
    },
    {
        name: "นภา สว่างจิต",
        email: "napa@example.com",
        phone: "085-333-4444",
        memberSince: new Date("2026-01-05"),
        addresses: [
            {
                label: "home",
                street: "77 ถนนนิมมานเหมินท์ ซอย 9",
                district: "สุเทพ",
                city: "เชียงใหม่",
                postalCode: "50200",
                isDefault: true
            }
        ],
        preferences: {
            language: "th",
            currency: "THB",
            notifications: { email: false, sms: true }
        }
    },
    {
        name: "อรุณ พัฒนา",
        email: "arun@example.com",
        phone: "086-555-6666",
        memberSince: new Date("2026-02-14"),
        addresses: [
            {
                label: "home",
                street: "234/5 ถนนมิตรภาพ",
                district: "เมือง",
                city: "นครราชสีมา",
                postalCode: "30000",
                isDefault: true
            },
            {
                label: "parents",
                street: "12 ซอยลาดพร้าว 71",
                district: "วังทองหลาง",
                city: "กรุงเทพมหานคร",
                postalCode: "10310",
                isDefault: false
            },
            {
                label: "work",
                street: "500 อาคารเทคโนโลยี ถนนสุรนารายณ์",
                district: "เมือง",
                city: "นครราชสีมา",
                postalCode: "30000",
                isDefault: false
            }
        ],
        preferences: {
            language: "th",
            currency: "THB",
            notifications: { email: true, sms: true }
        }
    }
]);

print("Inserted 5 customers successfully.");
print("Seed data loaded. Collections: products (10 docs), customers (5 docs)");
