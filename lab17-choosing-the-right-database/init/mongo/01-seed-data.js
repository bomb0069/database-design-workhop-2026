// ============================================================
// Lab 17: Choosing the Right Database
// MongoDB Seed Data - Product Catalog
// ============================================================
// MongoDB handles data that requires:
//   - Flexible schema (different product types, different attributes)
//   - Nested/embedded documents (specs, variants, reviews)
//   - Rapid iteration on data structure
//   - Rich querying on diverse document shapes
// ============================================================

db = db.getSiblingDB('workshop');

// ========== Products (11 products across 4 categories) ==========
db.products.insertMany([
    // ---- Electronics ----
    {
        _id: "prod_001",
        name: "iPhone 15 Pro",
        description: "สมาร์ทโฟนรุ่นท็อปจาก Apple รองรับ USB-C พร้อมชิป A17 Pro ที่แรงที่สุด",
        category: "Electronics",
        subcategory: "Smartphones",
        price: 42900,
        compareAtPrice: 45900,
        brand: "Apple",
        images: ["/images/iphone15-1.jpg", "/images/iphone15-2.jpg", "/images/iphone15-3.jpg"],
        specifications: {
            storage: "256GB",
            ram: "8GB",
            display: "6.1 inch Super Retina XDR",
            chip: "A17 Pro",
            camera: "48MP + 12MP + 12MP",
            battery: "3274 mAh",
            os: "iOS 17",
            connectivity: ["5G", "Wi-Fi 6E", "Bluetooth 5.3", "NFC"],
            waterResistance: "IP68"
        },
        variants: [
            { sku: "IP15P-256-BLK", storage: "256GB", color: "Black Titanium", stock: 25 },
            { sku: "IP15P-256-WHT", storage: "256GB", color: "White Titanium", stock: 18 },
            { sku: "IP15P-256-BLU", storage: "256GB", color: "Blue Titanium", stock: 12 },
            { sku: "IP15P-512-BLK", storage: "512GB", color: "Black Titanium", stock: 10, priceAdd: 6000 },
            { sku: "IP15P-1TB-BLK", storage: "1TB", color: "Black Titanium", stock: 5, priceAdd: 14000 }
        ],
        tags: ["smartphone", "5g", "premium", "apple", "usb-c", "titanium"],
        rating: { average: 4.7, count: 1250 },
        isActive: true,
        createdAt: new Date("2024-01-15")
    },
    {
        _id: "prod_002",
        name: "Samsung Galaxy S24 Ultra",
        description: "สมาร์ทโฟนเรือธง Samsung พร้อม AI ในตัว รองรับปากกา S Pen กล้อง 200MP",
        category: "Electronics",
        subcategory: "Smartphones",
        price: 34900,
        compareAtPrice: 39900,
        brand: "Samsung",
        images: ["/images/galaxy-s24-1.jpg", "/images/galaxy-s24-2.jpg"],
        specifications: {
            storage: "256GB",
            ram: "12GB",
            display: "6.8 inch Dynamic AMOLED 2X",
            chip: "Snapdragon 8 Gen 3",
            camera: "200MP + 50MP + 12MP + 10MP",
            battery: "5000 mAh",
            os: "Android 14 (One UI 6.1)",
            connectivity: ["5G", "Wi-Fi 7", "Bluetooth 5.3", "NFC", "UWB"],
            waterResistance: "IP68",
            sPen: true
        },
        variants: [
            { sku: "GS24U-256-BLK", storage: "256GB", color: "Titanium Black", stock: 20 },
            { sku: "GS24U-256-GRY", storage: "256GB", color: "Titanium Gray", stock: 15 },
            { sku: "GS24U-512-BLK", storage: "512GB", color: "Titanium Black", stock: 8, priceAdd: 4000 }
        ],
        tags: ["smartphone", "5g", "premium", "samsung", "ai", "s-pen"],
        rating: { average: 4.5, count: 890 },
        isActive: true,
        createdAt: new Date("2024-02-01")
    },
    {
        _id: "prod_003",
        name: "MacBook Air M3",
        description: "โน้ตบุ๊คบางเบาจาก Apple ชิป M3 แรงขึ้น แบตอึดทั้งวัน เหมาะทั้งทำงานและเรียน",
        category: "Electronics",
        subcategory: "Laptops",
        price: 42900,
        compareAtPrice: 44900,
        brand: "Apple",
        images: ["/images/macbook-air-1.jpg", "/images/macbook-air-2.jpg"],
        specifications: {
            processor: "Apple M3",
            ram: "8GB Unified Memory",
            storage: "256GB SSD",
            display: "13.6 inch Liquid Retina",
            battery: "Up to 18 hours",
            weight: "1.24 kg",
            ports: ["MagSafe 3", "Thunderbolt/USB 4 x2", "3.5mm headphone jack"],
            os: "macOS Sonoma"
        },
        variants: [
            { sku: "MBA-M3-256-MID", ram: "8GB", storage: "256GB", color: "Midnight", stock: 15 },
            { sku: "MBA-M3-256-SLV", ram: "8GB", storage: "256GB", color: "Silver", stock: 12 },
            { sku: "MBA-M3-512-MID", ram: "16GB", storage: "512GB", color: "Midnight", stock: 8, priceAdd: 10000 }
        ],
        tags: ["laptop", "apple", "m3", "ultrabook", "student"],
        rating: { average: 4.8, count: 670 },
        isActive: true,
        createdAt: new Date("2024-03-10")
    },
    {
        _id: "prod_004",
        name: "Sony WH-1000XM5",
        description: "หูฟังไร้สายตัดเสียงรบกวนระดับท็อป เสียงดีเยี่ยม ใส่สบายทั้งวัน",
        category: "Electronics",
        subcategory: "Audio",
        price: 12900,
        compareAtPrice: 14900,
        brand: "Sony",
        images: ["/images/sony-xm5-1.jpg", "/images/sony-xm5-2.jpg"],
        specifications: {
            type: "Over-ear wireless",
            driver: "30mm",
            noiseCancelling: "Active (ANC)",
            battery: "30 hours",
            charging: "USB-C (3 min charge = 3 hours playback)",
            bluetooth: "5.2",
            codecs: ["SBC", "AAC", "LDAC"],
            weight: "250g",
            foldable: true
        },
        variants: [
            { sku: "WH1000XM5-BLK", color: "Black", stock: 30 },
            { sku: "WH1000XM5-SLV", color: "Silver", stock: 20 },
            { sku: "WH1000XM5-BLU", color: "Midnight Blue", stock: 10 }
        ],
        tags: ["headphones", "wireless", "anc", "sony", "premium-audio"],
        rating: { average: 4.6, count: 2100 },
        isActive: true,
        createdAt: new Date("2023-09-20")
    },

    // ---- Fashion ----
    {
        _id: "prod_005",
        name: "เสื้อยืด Uniqlo Cotton",
        description: "เสื้อยืดคอกลมผ้าคอตตอน 100% นุ่มสบาย ใส่ได้ทุกวัน สีไม่ตก",
        category: "Fashion",
        subcategory: "Men",
        price: 590,
        brand: "Uniqlo",
        images: ["/images/uniqlo-tee-1.jpg"],
        materials: {
            fabric: "100% Cotton",
            weight: "190 GSM",
            careInstructions: ["ซักเครื่องน้ำเย็น", "ห้ามฟอกขาว", "รีดอุณหภูมิต่ำ", "ห้ามอบ"]
        },
        sizes: [
            { size: "S", chest: "88-92cm", stock: 50 },
            { size: "M", chest: "92-96cm", stock: 80 },
            { size: "L", chest: "96-100cm", stock: 60 },
            { size: "XL", chest: "100-104cm", stock: 40 },
            { size: "XXL", chest: "104-108cm", stock: 20 }
        ],
        colors: ["White", "Black", "Navy", "Gray", "Olive"],
        tags: ["t-shirt", "basic", "cotton", "uniqlo", "everyday"],
        rating: { average: 4.3, count: 5600 },
        isActive: true,
        createdAt: new Date("2024-01-01")
    },
    {
        _id: "prod_006",
        name: "กางเกงยีนส์ Levi's 501",
        description: "กางเกงยีนส์ทรงคลาสสิกตัวจริง Original Fit ใส่ได้ทุกยุคสมัย ผ้าเดนิมแท้",
        category: "Fashion",
        subcategory: "Men",
        price: 3400,
        compareAtPrice: 3990,
        brand: "Levi's",
        images: ["/images/levis-501-1.jpg", "/images/levis-501-2.jpg"],
        materials: {
            fabric: "99% Cotton, 1% Elastane",
            weight: "12.5 oz denim",
            careInstructions: ["ซักเครื่องน้ำเย็น", "กลับด้านก่อนซัก", "ห้ามฟอกขาว", "แขวนตากผึ่งลม"]
        },
        fit: "Original Fit (Straight Leg)",
        rise: "Regular",
        sizes: [
            { waist: 28, length: 30, stock: 10 },
            { waist: 30, length: 30, stock: 25 },
            { waist: 30, length: 32, stock: 20 },
            { waist: 32, length: 30, stock: 30 },
            { waist: 32, length: 32, stock: 25 },
            { waist: 34, length: 32, stock: 15 },
            { waist: 36, length: 32, stock: 10 }
        ],
        colors: ["Dark Indigo", "Medium Stonewash", "Black"],
        tags: ["jeans", "denim", "levis", "classic", "501"],
        rating: { average: 4.5, count: 3200 },
        isActive: true,
        createdAt: new Date("2024-02-15")
    },
    {
        _id: "prod_007",
        name: "รองเท้าวิ่ง Nike Air Max 270",
        description: "รองเท้าวิ่งดีไซน์ล้ำ พื้นรองเท้า Air Max ใหญ่ที่สุดเท่าที่เคยมีมา นุ่มสบาย รับแรงกระแทกดี",
        category: "Fashion",
        subcategory: "Shoes",
        price: 4990,
        compareAtPrice: 5490,
        brand: "Nike",
        images: ["/images/nike-airmax-1.jpg", "/images/nike-airmax-2.jpg", "/images/nike-airmax-3.jpg"],
        materials: {
            upper: "Mesh + Synthetic",
            sole: "Rubber with Air Max unit",
            careInstructions: ["เช็ดด้วยผ้าชุบน้ำหมาดๆ", "ห้ามซักเครื่อง", "ตากในที่ร่ม"]
        },
        sizes: [
            { us: 7, eu: 40, stock: 10 },
            { us: 8, eu: 41, stock: 20 },
            { us: 9, eu: 42, stock: 25 },
            { us: 10, eu: 43, stock: 20 },
            { us: 11, eu: 44, stock: 15 },
            { us: 12, eu: 45, stock: 8 }
        ],
        colors: ["Black/White", "White/University Red", "Navy/Volt"],
        tags: ["shoes", "running", "nike", "air-max", "sport"],
        rating: { average: 4.4, count: 4100 },
        isActive: true,
        createdAt: new Date("2024-03-01")
    },

    // ---- Books ----
    {
        _id: "prod_008",
        name: "Clean Code",
        description: "หนังสือสุดคลาสสิกสำหรับโปรแกรมเมอร์ สอนหลักการเขียนโค้ดที่อ่านง่าย ดูแลง่าย โดย Robert C. Martin",
        category: "Books",
        subcategory: "Programming",
        price: 1250,
        brand: "Prentice Hall",
        images: ["/images/clean-code-1.jpg"],
        bookDetails: {
            author: "Robert C. Martin",
            isbn: "978-0132350884",
            publisher: "Prentice Hall",
            publishDate: new Date("2008-08-01"),
            pages: 464,
            language: "English",
            format: "Paperback",
            edition: "1st Edition"
        },
        tableOfContents: [
            "Clean Code",
            "Meaningful Names",
            "Functions",
            "Comments",
            "Formatting",
            "Objects and Data Structures",
            "Error Handling",
            "Boundaries",
            "Unit Tests",
            "Classes",
            "Systems",
            "Emergence",
            "Concurrency"
        ],
        tags: ["programming", "software-engineering", "best-practices", "classic"],
        rating: { average: 4.6, count: 8500 },
        isActive: true,
        createdAt: new Date("2023-06-01")
    },
    {
        _id: "prod_009",
        name: "Design Patterns",
        description: "หนังสือ Gang of Four (GoF) ต้นตำรับ Design Patterns ที่โปรแกรมเมอร์ทุกคนควรอ่าน อธิบาย 23 patterns พร้อมตัวอย่าง",
        category: "Books",
        subcategory: "Programming",
        price: 1290,
        brand: "Addison-Wesley",
        images: ["/images/design-patterns-1.jpg"],
        bookDetails: {
            author: "Erich Gamma, Richard Helm, Ralph Johnson, John Vlissides",
            isbn: "978-0201633610",
            publisher: "Addison-Wesley Professional",
            publishDate: new Date("1994-10-31"),
            pages: 416,
            language: "English",
            format: "Hardcover",
            edition: "1st Edition"
        },
        tableOfContents: [
            "Introduction",
            "Creational Patterns",
            "Structural Patterns",
            "Behavioral Patterns",
            "A Case Study"
        ],
        tags: ["programming", "design-patterns", "software-architecture", "classic", "gof"],
        rating: { average: 4.4, count: 6200 },
        isActive: true,
        createdAt: new Date("2023-06-15")
    },

    // ---- Home & Living ----
    {
        _id: "prod_010",
        name: "หมอนยางพารา Premium",
        description: "หมอนยางพาราแท้ 100% จากภาคใต้ของไทย นุ่มสบาย รองรับศีรษะได้ดี ระบายอากาศเยี่ยม กันไรฝุ่น",
        category: "Home & Living",
        subcategory: "Bedroom",
        price: 2990,
        compareAtPrice: 3500,
        brand: "Thai Latex",
        images: ["/images/latex-pillow-1.jpg", "/images/latex-pillow-2.jpg"],
        dimensions: {
            width: "40 cm",
            length: "60 cm",
            height: "12 cm",
            weight: "1.2 kg"
        },
        materials: {
            main: "100% Natural Latex",
            cover: "Organic Cotton",
            origin: "Surat Thani, Thailand"
        },
        features: [
            "ยางพาราธรรมชาติ 100%",
            "กันไรฝุ่น กันแบคทีเรีย",
            "ระบายอากาศดีเยี่ยม",
            "รองรับสรีระศีรษะและคอ",
            "ไม่ยุบตัวง่าย อายุการใช้งานยาวนาน"
        ],
        careInstructions: ["ห้ามซัก ห้ามตากแดด", "ใช้ผ้าชุบน้ำเช็ด", "ตากในที่ร่มเท่านั้น"],
        warranty: "3 years",
        tags: ["pillow", "latex", "bedroom", "thai-made", "hypoallergenic"],
        rating: { average: 4.7, count: 3400 },
        isActive: true,
        createdAt: new Date("2024-01-20")
    },
    {
        _id: "prod_011",
        name: "กระทะเหล็กหล่อ Lodge",
        description: "กระทะเหล็กหล่อคุณภาพจาก USA ทนทานใช้ได้ตลอดชีวิต เก็บความร้อนได้ดี ใช้ได้ทั้งเตาแก๊สและเตาอบ",
        category: "Home & Living",
        subcategory: "Kitchen",
        price: 1890,
        brand: "Lodge",
        images: ["/images/lodge-skillet-1.jpg"],
        dimensions: {
            diameter: "30 cm (12 inch)",
            height: "5 cm",
            weight: "3.6 kg"
        },
        materials: {
            main: "Cast Iron",
            seasoning: "Pre-seasoned with vegetable oil",
            handle: "Integral cast iron"
        },
        features: [
            "Pre-seasoned พร้อมใช้งาน",
            "ทนอุณหภูมิสูง ใช้ได้ทั้งเตาแก๊ส เตาไฟฟ้า เตาอบ แคมป์ไฟ",
            "เก็บความร้อนได้ดีเยี่ยม กระจายความร้อนสม่ำเสมอ",
            "ใช้ได้ตลอดชีวิตถ้าดูแลถูกวิธี",
            "Made in USA since 1896"
        ],
        careInstructions: [
            "ล้างด้วยน้ำร้อนและแปรง",
            "ห้ามใช้น้ำยาล้างจาน",
            "เช็ดให้แห้งทันทีหลังล้าง",
            "ทาน้ำมันบางๆ หลังล้างทุกครั้ง"
        ],
        compatibleWith: ["Gas stove", "Electric stove", "Induction", "Oven", "Campfire", "Grill"],
        warranty: "Lifetime",
        tags: ["kitchen", "cookware", "cast-iron", "lodge", "usa-made"],
        rating: { average: 4.8, count: 1800 },
        isActive: true,
        createdAt: new Date("2024-02-10")
    }
]);

// Create text index for product search
db.products.createIndex({ name: "text", description: "text", tags: "text" });
db.products.createIndex({ category: 1, price: 1 });
db.products.createIndex({ "rating.average": -1 });

// ========== Categories ==========
db.categories.insertMany([
    {
        name: "Electronics",
        slug: "electronics",
        description: "อุปกรณ์อิเล็กทรอนิกส์และแกดเจ็ต",
        subcategories: ["Smartphones", "Laptops", "Audio", "Accessories"],
        productCount: 4,
        icon: "laptop",
        featured: true
    },
    {
        name: "Fashion",
        slug: "fashion",
        description: "เสื้อผ้า รองเท้า และเครื่องประดับ",
        subcategories: ["Men", "Women", "Shoes", "Accessories"],
        productCount: 3,
        icon: "shirt",
        featured: true
    },
    {
        name: "Books",
        slug: "books",
        description: "หนังสือ ตำรา และสื่อการเรียนรู้",
        subcategories: ["Programming", "Business", "Fiction", "Self-Help"],
        productCount: 2,
        icon: "book",
        featured: false
    },
    {
        name: "Home & Living",
        slug: "home-living",
        description: "ของใช้ในบ้านและเครื่องครัว",
        subcategories: ["Kitchen", "Bedroom", "Bathroom", "Furniture"],
        productCount: 2,
        icon: "home",
        featured: true
    }
]);

db.categories.createIndex({ slug: 1 }, { unique: true });

// ========== Reviews (18 reviews) ==========
db.reviews.insertMany([
    // Reviews for iPhone 15 Pro
    {
        productId: "prod_001",
        userId: 1,
        username: "somchai",
        rating: 5,
        title: "คุ้มค่ามาก!",
        comment: "เปลี่ยนจาก iPhone 13 มา รู้สึกถึงความแตกต่างเลย กล้องดีมากๆ ชิปเร็วขึ้นอย่างเห็นได้ชัด USB-C สะดวกมาก",
        images: ["/reviews/iphone15-review-1.jpg", "/reviews/iphone15-review-2.jpg"],
        verifiedPurchase: true,
        helpful: { yes: 45, no: 3 },
        createdAt: new Date("2025-01-20")
    },
    {
        productId: "prod_001",
        userId: 3,
        username: "prasit",
        rating: 4,
        title: "ดีแต่แพงไปหน่อย",
        comment: "คุณภาพดีเยี่ยม แต่ราคาสูงไปสำหรับการอัปเกรดจาก iPhone 14 Pro ความแตกต่างไม่มากนัก",
        pros: ["กล้องถ่ายรูปคมชัด", "แบตอึดขึ้น", "USB-C"],
        cons: ["ราคาแพง", "ไม่ต่างจากรุ่นก่อนมาก"],
        verifiedPurchase: true,
        helpful: { yes: 32, no: 5 },
        createdAt: new Date("2025-02-05")
    },
    {
        productId: "prod_001",
        userId: 7,
        username: "thanawat",
        rating: 5,
        title: "เครื่องสวย จอสวย ถ่ายวิดีโอเยี่ยม",
        comment: "ใช้ถ่ายวิดีโอเป็นหลัก คุณภาพระดับโปรเลยครับ Action Mode ลื่นมาก",
        verifiedPurchase: true,
        helpful: { yes: 18, no: 1 },
        createdAt: new Date("2025-01-30")
    },

    // Reviews for Samsung Galaxy S24 Ultra
    {
        productId: "prod_002",
        userId: 2,
        username: "somying",
        rating: 5,
        title: "AI features สุดยอด!",
        comment: "ฟีเจอร์ AI เจ๋งมาก Circle to Search ใช้ง่าย แปลภาษาแบบ real-time ก็ดี จอใหญ่สวย S Pen ใช้จดโน้ตสะดวก",
        images: ["/reviews/galaxy-s24-review-1.jpg"],
        verifiedPurchase: true,
        helpful: { yes: 28, no: 2 },
        createdAt: new Date("2025-02-15")
    },
    {
        productId: "prod_002",
        userId: 5,
        username: "wichai",
        rating: 4,
        title: "ดีครับแต่เครื่องหนัก",
        comment: "สเปคดีมาก กล้อง 200MP ถ่ายได้ละเอียดสุดๆ แต่เครื่องหนักไปหน่อย ถือนานๆ เมื่อย",
        pros: ["กล้อง 200MP คมมาก", "จอสวย 120Hz", "S Pen ฟรี"],
        cons: ["เครื่องหนัก 233g", "ราคาแพง"],
        verifiedPurchase: true,
        helpful: { yes: 15, no: 2 },
        createdAt: new Date("2025-02-20")
    },

    // Reviews for MacBook Air M3
    {
        productId: "prod_003",
        userId: 5,
        username: "wichai",
        rating: 5,
        title: "เบามาก แบตอึดมาก!",
        comment: "ใช้ทำงาน coding + design ได้สบายๆ เครื่องเบา พกไปไหนมาไหนสะดวก แบตใช้ได้ทั้งวันจริงๆ",
        verifiedPurchase: true,
        helpful: { yes: 52, no: 4 },
        createdAt: new Date("2025-03-15")
    },
    {
        productId: "prod_003",
        userId: 8,
        username: "ploy",
        rating: 5,
        title: "เหมาะสำหรับนักศึกษามาก",
        comment: "ซื้อให้ลูกไปใช้ที่มหาลัย เบาดี หน้าจอสวย ใช้ทำงานเรียนได้ดี ไม่มีพัดลมเลยเงียบมาก",
        verifiedPurchase: false,
        helpful: { yes: 20, no: 1 },
        createdAt: new Date("2025-03-20")
    },

    // Reviews for Sony WH-1000XM5
    {
        productId: "prod_004",
        userId: 1,
        username: "somchai",
        rating: 5,
        title: "ตัดเสียงดีที่สุดที่เคยใช้",
        comment: "ใช้บนเครื่องบินและในออฟฟิศ ตัดเสียงรบกวนได้ดีเยี่ยม เสียงเพลงก็ดีมาก ใส่สบาย",
        verifiedPurchase: true,
        helpful: { yes: 38, no: 2 },
        createdAt: new Date("2025-01-25")
    },
    {
        productId: "prod_004",
        userId: 4,
        username: "naree",
        rating: 4,
        title: "เสียงดี แต่พับไม่ได้แบนราบ",
        comment: "คุณภาพเสียงยอดเยี่ยม ANC ดีมาก แต่เสียดายที่พับได้แค่แบน ไม่เหมือนรุ่นก่อนที่พับเข้าหากันได้",
        pros: ["เสียงดีมาก", "ANC เยี่ยม", "เบา 250g", "แบตอึด 30 ชม."],
        cons: ["พับไม่ได้แบบเดิม", "เคสใหญ่ขึ้น"],
        verifiedPurchase: true,
        helpful: { yes: 22, no: 3 },
        createdAt: new Date("2025-02-10")
    },

    // Reviews for Uniqlo Cotton T-shirt
    {
        productId: "prod_005",
        userId: 6,
        username: "kanchana",
        rating: 4,
        title: "ผ้าดีมาก ราคาเหมาะสม",
        comment: "ผ้าคอตตอนนุ่มสบาย ซักหลายรอบสีไม่ตก ทรงดี ใส่ได้ทุกโอกาส ซื้อรวมหลายสี",
        verifiedPurchase: true,
        helpful: { yes: 60, no: 8 },
        createdAt: new Date("2025-01-10")
    },
    {
        productId: "prod_005",
        userId: 3,
        username: "prasit",
        rating: 5,
        title: "ซื้อซ้ำทุกปี",
        comment: "เสื้อยืดที่ดีที่สุดในราคานี้ ผ้าหนาดี ไม่บางจนเห็นข้างใน สีขาวก็ OK พอผ่านไป 2-3 เดือนก็ยังขาวอยู่",
        verifiedPurchase: true,
        helpful: { yes: 45, no: 5 },
        createdAt: new Date("2025-02-28")
    },

    // Reviews for Levi's 501
    {
        productId: "prod_006",
        userId: 7,
        username: "thanawat",
        rating: 5,
        title: "คลาสสิกไม่มีวันตกยุค",
        comment: "ยีนส์ 501 ใส่มาตลอด ทรงสวย ผ้าหนาดี ยิ่งซักยิ่งสวย ได้ feel vintage",
        verifiedPurchase: true,
        helpful: { yes: 30, no: 2 },
        createdAt: new Date("2025-03-05")
    },

    // Reviews for Nike Air Max
    {
        productId: "prod_007",
        userId: 4,
        username: "naree",
        rating: 4,
        title: "สวยมาก นุ่มจริง",
        comment: "ใส่เดินทั้งวันไม่เมื่อยเลย Air unit นุ่มจริงๆ แต่ไซส์อาจจะต้องลองก่อนซื้อ บางคนต้องบวก 0.5",
        images: ["/reviews/nike-airmax-review-1.jpg"],
        verifiedPurchase: true,
        helpful: { yes: 25, no: 4 },
        createdAt: new Date("2025-03-10")
    },

    // Reviews for Clean Code
    {
        productId: "prod_008",
        userId: 5,
        username: "wichai",
        rating: 5,
        title: "ทุกคนที่เขียนโค้ดต้องอ่าน",
        comment: "เปลี่ยนวิธีคิดเรื่องการเขียนโค้ดไปเลย อ่านแล้วรู้สึกว่าโค้ดเก่าๆ ที่เขียนมาน่าจะเขียนใหม่ได้ดีกว่านี้",
        verifiedPurchase: true,
        helpful: { yes: 120, no: 8 },
        createdAt: new Date("2025-01-05")
    },
    {
        productId: "prod_008",
        userId: 2,
        username: "somying",
        rating: 4,
        title: "ดีมาก แต่บางส่วนเก่าไปหน่อย",
        comment: "หลักการดีมากและยังใช้ได้ แต่ตัวอย่างเป็น Java ค่อนข้างเก่า ถ้ามี edition ใหม่จะดีมาก",
        pros: ["หลักการเขียนโค้ดดีมาก", "อ่านง่าย", "ตัวอย่างเยอะ"],
        cons: ["ตัวอย่าง Java ค่อนข้างเก่า", "บางเรื่องอาจไม่ตรงกับภาษาอื่น"],
        verifiedPurchase: true,
        helpful: { yes: 55, no: 10 },
        createdAt: new Date("2025-02-15")
    },

    // Reviews for Design Patterns
    {
        productId: "prod_009",
        userId: 3,
        username: "prasit",
        rating: 4,
        title: "คลาสสิกที่ต้องมีในชั้นหนังสือ",
        comment: "เนื้อหาดีมาก แต่อ่านยากพอสมควรสำหรับมือใหม่ แนะนำให้อ่าน Head First Design Patterns ก่อน แล้วค่อยมาอ่านเล่มนี้",
        verifiedPurchase: true,
        helpful: { yes: 40, no: 6 },
        createdAt: new Date("2025-01-18")
    },

    // Reviews for หมอนยางพารา
    {
        productId: "prod_010",
        userId: 6,
        username: "kanchana",
        rating: 5,
        title: "นอนหลับสบายขึ้นมาก!",
        comment: "เปลี่ยนจากหมอนขนห่าน มานอนหมอนยางพาราไม่กลับไปอีกเลย รองรับคอได้ดี ตื่นมาไม่ปวดคอ ระบายอากาศดีไม่ร้อน",
        images: ["/reviews/latex-pillow-review-1.jpg"],
        verifiedPurchase: true,
        helpful: { yes: 75, no: 5 },
        createdAt: new Date("2025-02-01")
    },

    // Review for กระทะเหล็กหล่อ
    {
        productId: "prod_011",
        userId: 8,
        username: "ploy",
        rating: 5,
        title: "ทำอาหารอร่อยขึ้นมาก!",
        comment: "เก็บความร้อนดีมาก สเต็กผิว sear ได้สวยเหมือนร้านอาหาร ผัดผักก็อร่อย หนักหน่อยแต่คุ้มค่ามาก ใช้ได้ตลอดชีวิตจริงๆ",
        images: ["/reviews/lodge-review-1.jpg", "/reviews/lodge-review-2.jpg"],
        pros: ["เก็บความร้อนดี", "ทนทานมาก", "ยิ่งใช้ยิ่ง non-stick"],
        cons: ["หนัก 3.6 kg", "ต้องดูแลเป็นพิเศษ"],
        verifiedPurchase: true,
        helpful: { yes: 35, no: 2 },
        createdAt: new Date("2025-03-01")
    }
]);

db.reviews.createIndex({ productId: 1 });
db.reviews.createIndex({ userId: 1 });
db.reviews.createIndex({ rating: -1 });

print("=== MongoDB seed data loaded successfully ===");
print("Products: " + db.products.countDocuments());
print("Categories: " + db.categories.countDocuments());
print("Reviews: " + db.reviews.countDocuments());
