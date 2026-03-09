#!/bin/bash
# Wait for Elasticsearch to be ready
echo "Waiting for Elasticsearch..."
until curl -s http://localhost:9200 > /dev/null 2>&1; do
    sleep 2
done
echo "Elasticsearch is ready!"

# Create index with mapping and Thai/English analyzer settings
curl -X PUT "http://localhost:9200/products" -H 'Content-Type: application/json' -d '{
  "settings": {
    "number_of_shards": 1,
    "number_of_replicas": 0,
    "analysis": {
      "analyzer": {
        "product_analyzer": {
          "type": "custom",
          "tokenizer": "standard",
          "filter": ["lowercase", "trim"]
        }
      }
    }
  },
  "mappings": {
    "properties": {
      "name": { "type": "text", "analyzer": "product_analyzer", "fields": { "keyword": { "type": "keyword" } } },
      "description": { "type": "text", "analyzer": "product_analyzer" },
      "category": { "type": "keyword" },
      "brand": { "type": "keyword" },
      "price": { "type": "float" },
      "rating": { "type": "float" },
      "review_count": { "type": "integer" },
      "tags": { "type": "keyword" },
      "in_stock": { "type": "boolean" },
      "specifications": { "type": "object" },
      "created_at": { "type": "date" }
    }
  }
}'

echo ""
echo "Index 'products' created."

# Bulk insert products
curl -X POST "http://localhost:9200/products/_bulk" -H 'Content-Type: application/json' -d '
{"index":{"_id":"1"}}
{"name":"iPhone 15 Pro Max","description":"สมาร์ทโฟนรุ่นท็อปจาก Apple พร้อมชิป A17 Pro กล้อง 48MP ระบบ ProMotion display จอ 6.7 นิ้ว","category":"Electronics","brand":"Apple","price":48900,"rating":4.7,"review_count":1250,"tags":["smartphone","5g","premium","camera"],"in_stock":true,"specifications":{"storage":"256GB","color":"Natural Titanium","screen_size":"6.7 inch"},"created_at":"2024-01-15"}
{"index":{"_id":"2"}}
{"name":"Samsung Galaxy S24 Ultra","description":"มือถือ Samsung รุ่นเรือธง พร้อม Galaxy AI ปากกา S Pen กล้อง 200MP จอ Dynamic AMOLED","category":"Electronics","brand":"Samsung","price":44900,"rating":4.6,"review_count":980,"tags":["smartphone","5g","premium","ai","camera"],"in_stock":true,"specifications":{"storage":"256GB","color":"Titanium Gray","screen_size":"6.8 inch"},"created_at":"2024-02-01"}
{"index":{"_id":"3"}}
{"name":"AirPods Pro 2nd Generation","description":"หูฟังไร้สายจาก Apple ตัดเสียงรบกวน Active Noise Cancellation เสียงใส ชัดเจน","category":"Electronics","brand":"Apple","price":8990,"rating":4.8,"review_count":2100,"tags":["audio","wireless","noise-cancelling","premium"],"in_stock":true,"specifications":{"type":"In-ear","battery":"6 hours","chip":"H2"},"created_at":"2024-01-10"}
{"index":{"_id":"4"}}
{"name":"MacBook Air M3","description":"โน้ตบุ๊ค Apple ชิป M3 เร็วแรง แบตอึด 18 ชั่วโมง จอ Liquid Retina 13.6 นิ้ว เบาเพียง 1.24 กก.","category":"Electronics","brand":"Apple","price":42900,"rating":4.9,"review_count":850,"tags":["laptop","lightweight","premium"],"in_stock":true,"specifications":{"ram":"8GB","storage":"256GB SSD","screen_size":"13.6 inch"},"created_at":"2024-03-01"}
{"index":{"_id":"5"}}
{"name":"Sony WH-1000XM5","description":"หูฟังครอบหู ตัดเสียงดีที่สุดในโลก เสียงระดับ Hi-Res Audio เชื่อมต่อ Bluetooth 5.2","category":"Electronics","brand":"Sony","price":11990,"rating":4.7,"review_count":1500,"tags":["audio","wireless","noise-cancelling","bluetooth"],"in_stock":true,"specifications":{"type":"Over-ear","battery":"30 hours","driver":"30mm"},"created_at":"2024-01-20"}
{"index":{"_id":"6"}}
{"name":"เสื้อยืดคอกลม Uniqlo U","description":"เสื้อยืดผ้าคอตตอน 100% ทรงสวย ใส่สบาย เนื้อผ้าหนาพอดี ไม่บาง","category":"Fashion","brand":"Uniqlo","price":590,"rating":4.3,"review_count":3200,"tags":["t-shirt","cotton","casual","basic"],"in_stock":true,"specifications":{"material":"100% Cotton","sizes":["S","M","L","XL"]},"created_at":"2024-02-15"}
{"index":{"_id":"7"}}
{"name":"กางเกงยีนส์ Levi s 501","description":"กางเกงยีนส์ทรงตรง Original Fit คลาสสิค ผ้าดีมาก ทนทาน สวมใส่สบาย","category":"Fashion","brand":"Levis","price":2990,"rating":4.5,"review_count":1800,"tags":["jeans","denim","classic","casual"],"in_stock":true,"specifications":{"material":"99% Cotton, 1% Elastane","fit":"Original Fit"},"created_at":"2024-01-25"}
{"index":{"_id":"8"}}
{"name":"รองเท้าวิ่ง Nike Air Zoom Pegasus 40","description":"รองเท้าวิ่งยอดนิยม พื้นนุ่ม Zoom Air รองรับการวิ่งระยะไกล เบาสบาย","category":"Sports","brand":"Nike","price":4490,"rating":4.6,"review_count":2500,"tags":["running","shoes","cushion","lightweight"],"in_stock":true,"specifications":{"weight":"272g","drop":"10mm","type":"Road Running"},"created_at":"2024-02-10"}
{"index":{"_id":"9"}}
{"name":"Clean Code by Robert C. Martin","description":"หนังสือสอนการเขียนโค้ดที่สะอาด อ่านง่าย เข้าใจหลักการ software craftsmanship","category":"Books","brand":"Pearson","price":890,"rating":4.8,"review_count":5000,"tags":["programming","software","best-seller","education"],"in_stock":true,"specifications":{"pages":464,"language":"English","format":"Paperback"},"created_at":"2024-01-05"}
{"index":{"_id":"10"}}
{"name":"กระทะเหล็กหล่อ Lodge 10.25 นิ้ว","description":"กระทะเหล็กหล่อคุณภาพสูง ทนความร้อน ใช้ได้ทุกเตา รวมถึงเตาอบ","category":"Home","brand":"Lodge","price":1290,"rating":4.4,"review_count":900,"tags":["cookware","cast-iron","kitchen","durable"],"in_stock":true,"specifications":{"size":"10.25 inch","material":"Cast Iron","weight":"2.27 kg"},"created_at":"2024-03-05"}
{"index":{"_id":"11"}}
{"name":"เมาส์ไร้สาย Logitech MX Master 3S","description":"เมาส์ไร้สายระดับพรีเมียม เงียบ แม่นยำ 8000 DPI เชื่อมต่อได้ 3 อุปกรณ์พร้อมกัน","category":"Electronics","brand":"Logitech","price":3490,"rating":4.7,"review_count":1100,"tags":["mouse","wireless","ergonomic","premium"],"in_stock":true,"specifications":{"dpi":"8000","battery":"70 days","connectivity":"Bluetooth + USB"},"created_at":"2024-02-20"}
{"index":{"_id":"12"}}
{"name":"คีย์บอร์ด Mechanical Keychron K2","description":"คีย์บอร์ดแมคานิคอล 75% ไร้สาย Bluetooth สวิตช์ Gateron ไฟ RGB พิมพ์สนุก","category":"Electronics","brand":"Keychron","price":2890,"rating":4.5,"review_count":750,"tags":["keyboard","mechanical","wireless","rgb"],"in_stock":true,"specifications":{"layout":"75%","switch":"Gateron Brown","connectivity":"Bluetooth + USB-C"},"created_at":"2024-01-30"}
{"index":{"_id":"13"}}
{"name":"กระเป๋าเป้ Fjallraven Kanken","description":"กระเป๋าเป้สไตล์สวีเดน ทนทาน กันน้ำได้ ดีไซน์คลาสสิค ใส่โน้ตบุ๊คได้","category":"Fashion","brand":"Fjallraven","price":3290,"rating":4.4,"review_count":600,"tags":["backpack","waterproof","classic","travel"],"in_stock":false,"specifications":{"volume":"16L","material":"Vinylon F","laptop":"13 inch"},"created_at":"2024-02-28"}
{"index":{"_id":"14"}}
{"name":"แผ่นโยคะ Manduka PRO","description":"แผ่นโยคะระดับมืออาชีพ หนา 6mm กันลื่นดีเยี่ยม ทนทานใช้ได้นาน","category":"Sports","brand":"Manduka","price":3590,"rating":4.6,"review_count":400,"tags":["yoga","mat","fitness","non-slip"],"in_stock":true,"specifications":{"thickness":"6mm","length":"180cm","material":"PVC"},"created_at":"2024-03-10"}
{"index":{"_id":"15"}}
{"name":"หม้อหุงข้าว Zojirushi NP-HLH10","description":"หม้อหุงข้าวไฟฟ้าระบบ IH Pressure จากญี่ปุ่น หุงข้าวอร่อย นุ่ม เหนียว","category":"Home","brand":"Zojirushi","price":8990,"rating":4.9,"review_count":350,"tags":["rice-cooker","kitchen","japanese","premium"],"in_stock":true,"specifications":{"capacity":"1.0L","technology":"IH Pressure","made_in":"Japan"},"created_at":"2024-02-05"}
{"index":{"_id":"16"}}
{"name":"หนังสือ Database Design for Mere Mortals","description":"หนังสือสอนออกแบบฐานข้อมูลสำหรับผู้เริ่มต้น เข้าใจง่าย มีตัวอย่างจริง","category":"Books","brand":"Pearson","price":1490,"rating":4.5,"review_count":280,"tags":["database","programming","education","beginner"],"in_stock":true,"specifications":{"pages":654,"language":"English","edition":"3rd"},"created_at":"2024-01-12"}
{"index":{"_id":"17"}}
{"name":"เสื้อกันหนาว The North Face 1996 Nuptse","description":"เสื้อขนเป็ด 700 fill goose down อุ่นมาก ทนลมทนฝน สไตล์คลาสสิค","category":"Fashion","brand":"The North Face","price":8900,"rating":4.7,"review_count":520,"tags":["jacket","winter","down","outdoor"],"in_stock":true,"specifications":{"fill":"700 Fill Goose Down","material":"Nylon","water_resistant":true},"created_at":"2024-03-15"}
{"index":{"_id":"18"}}
{"name":"ลำโพง Bluetooth JBL Charge 5","description":"ลำโพงพกพา เสียงดัง ทรงพลัง กันน้ำ IP67 แบตอึด 20 ชั่วโมง","category":"Electronics","brand":"JBL","price":5490,"rating":4.5,"review_count":1300,"tags":["speaker","bluetooth","waterproof","portable"],"in_stock":true,"specifications":{"battery":"20 hours","waterproof":"IP67","driver":"Dual"},"created_at":"2024-02-12"}
{"index":{"_id":"19"}}
{"name":"ดัมเบล ปรับน้ำหนักได้ Bowflex SelectTech","description":"ดัมเบลปรับน้ำหนักได้ตั้งแต่ 5-52.5 ปอนด์ ประหยัดพื้นที่ ปรับง่ายหมุนเดียว","category":"Sports","brand":"Bowflex","price":15900,"rating":4.3,"review_count":200,"tags":["dumbbell","adjustable","home-gym","strength"],"in_stock":false,"specifications":{"weight_range":"5-52.5 lbs","increments":"2.5 lbs"},"created_at":"2024-03-20"}
{"index":{"_id":"20"}}
{"name":"ที่นอนยางพารา Lunio Gen3","description":"ที่นอนยางพารา 100% รองรับสรีระ ระบายอากาศดี ไม่ร้อนหลัง ลดอาการปวดหลัง","category":"Home","brand":"Lunio","price":15900,"rating":4.6,"review_count":450,"tags":["mattress","latex","ergonomic","sleep"],"in_stock":true,"specifications":{"thickness":"10 inch","material":"Natural Latex","size":"Queen"},"created_at":"2024-01-08"}
'

echo ""
echo "Products indexed successfully!"
echo "Total products: 20"
