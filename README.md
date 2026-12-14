# BigQuery SQL Analysis — Day 1 Homework (GSP072)

การบ้านต่อยอดจาก Lab **GSP072 (BigQuery: Qwik Start)** เพื่อฝึกการวิเคราะห์ข้อมูลด้วย SQL บน Google Cloud BigQuery และการเชื่อมต่อผ่าน Python Client (`google-cloud-bigquery`) โดยใช้ข้อมูล 2 ชุด ได้แก่:
1. **`babynames.names_2014`** (และ **`babynames.names_2015`** สำหรับโจทย์เสริม) — ชุดข้อมูลชื่อเด็กแรกเกิดในสหรัฐฯ จาก SSA
2. **`bigquery-public-data.samples.natality`** — ชุดข้อมูลสาธารณะเกี่ยวกับสถิติการเกิดในสหรัฐฯ

---

## โครงสร้างไฟล์ใน Repository

```text
.
├── .env.example          # ตัวอย่างการตั้งค่า Environment Variables (ไม่มี API Key / Credentials)
├── .gitignore            # ป้องกันการ commit ไฟล์ .env, credentials และไฟล์ชั่วคราว
├── README.md             # เอกสารสรุปโจทย์ SQL ผลลัพธ์ คำอธิบาย และการใช้งาน AI
├── analyze.py            # สคริปต์ Python รัน Query ผ่าน BigQuery Client
├── queries.sql           # รวมคำสั่ง SQL ครบทุกข้อ (ข้อ 1–5 และโจทย์เสริม)
├── requirements.txt      # รายการ Python packages ที่ต้องติดตั้ง
└── screenshots/          # ภาพแคปหน้าจอผลลัพธ์จากการรันบน BigQuery Studio
```

---

## โจทย์ SQL และผลลัพธ์

### ข้อ 1: ชื่อผู้หญิง (`gender = 'F'`) ยอดนิยม 10 อันดับแรก พร้อมจำนวน

```sql
SELECT
  name,
  count
FROM `babynames.names_2014`
WHERE gender = 'F'
ORDER BY count DESC
LIMIT 10;
```

**คำอธิบาย:** กรองข้อมูลเฉพาะเพศหญิงด้วย `WHERE gender = 'F'` จากนั้นเรียงลำดับตามจำนวนเด็กเกิด (`count`) จากมากไปน้อย (`DESC`) และดึงมาแสดงเฉพาะ 10 อันดับแรกด้วย `LIMIT 10`

**ผลลัพธ์:**
![ผลลัพธ์ข้อ 1](screenshots/1.png)

---

### ข้อ 2: แต่ละเพศมีกี่ชื่อ และยอด count รวมเท่าไร (`GROUP BY gender`)

```sql
SELECT
  gender,
  COUNT(DISTINCT name) AS unique_names,
  SUM(count) AS total_count
FROM `babynames.names_2014`
GROUP BY gender
ORDER BY gender;
```

**คำอธิบาย:** จัดกลุ่มข้อมูลตามเพศ (`GROUP BY gender`) แล้วนับจำนวนชื่อที่ไม่ซ้ำกันด้วย `COUNT(DISTINCT name)` และหาผลรวมจำนวนเด็กเกิดทั้งหมดของแต่ละเพศด้วย `SUM(count)`

**ผลลัพธ์:**
![ผลลัพธ์ข้อ 2](screenshots/2.png)

---

### ข้อ 3: หาชื่อ Unisex — ชื่อที่มีทั้งเพศ M และ F

```sql
SELECT
  name,
  SUM(IF(gender = 'F', count, 0)) AS female_count,
  SUM(IF(gender = 'M', count, 0)) AS male_count,
  SUM(count) AS total_count
FROM `babynames.names_2014`
GROUP BY name
HAVING COUNT(DISTINCT gender) = 2
ORDER BY total_count DESC
LIMIT 20;
```

**คำอธิบาย:** จัดกลุ่มข้อมูลตามชื่อ (`GROUP BY name`) แล้วใช้เงื่อนไข `HAVING COUNT(DISTINCT gender) = 2` เพื่อคัดเฉพาะชื่อที่ปรากฏครบทั้ง 2 เพศ พร้อมใช้ `SUM(IF(...))` แยกจำนวนของเพศหญิงและเพศชายให้เปรียบเทียบได้ชัดเจน

**ผลลัพธ์:**
![ผลลัพธ์ข้อ 3](screenshots/3.png)

---

### ข้อ 4: น้ำหนักแรกเกิดเฉลี่ย (`weight_pounds`) แยกตามปี (`year`)

```sql
SELECT
  year,
  ROUND(AVG(weight_pounds), 4) AS avg_weight_pounds,
  COUNT(weight_pounds) AS valid_records
FROM `bigquery-public-data.samples.natality`
WHERE weight_pounds IS NOT NULL
GROUP BY year
ORDER BY year ASC;
```

**คำอธิบาย:** กรองแถวที่ไม่มีค่าน้ำหนักออก (`WHERE weight_pounds IS NOT NULL`) จากนั้นจัดกลุ่มตามปี (`GROUP BY year`) เพื่อหาค่าเฉลี่ยน้ำหนักแรกเกิดด้วย `AVG(weight_pounds)` ปัดเศษทศนิยม 4 ตำแหน่ง และเรียงตามปีจากน้อยไปมาก

**ผลลัพธ์:**
![ผลลัพธ์ข้อ 4 ส่วนที่ 1](screenshots/4-1.png)
![ผลลัพธ์ข้อ 4 ส่วนที่ 2](screenshots/4-2.png)

---

### ข้อ 5: 10 รัฐ (`state`) ที่มีจำนวนบันทึกมากที่สุด (`WHERE state IS NOT NULL`)

```sql
SELECT
  state,
  COUNT(*) AS total_records
FROM `bigquery-public-data.samples.natality`
WHERE state IS NOT NULL
GROUP BY state
ORDER BY total_records DESC
LIMIT 10;
```

**คำอธิบาย:** ตัดข้อมูลที่ไม่ได้ระบุชื่อรัฐออกด้วย `WHERE state IS NOT NULL` จัดกลุ่มตามรัฐ (`GROUP BY state`) นับจำนวนบันทึกทั้งหมดด้วย `COUNT(*)` แล้วเรียงจากมากไปน้อยเพื่อแสดง 10 อันดับแรก

**ผลลัพธ์:**
![ผลลัพธ์ข้อ 5](screenshots/5.png)

---

### โจทย์เสริม (Bonus): โหลด `yob2015.txt` เป็น `names_2015` แล้วเทียบชื่ออันดับ 1 ของปี 2014 กับ 2015

ทำการดาวน์โหลดและอัปโหลดไฟล์ `yob2015.txt` เข้าสู่ Dataset `babynames` เป็นตาราง `names_2015` ด้วย Schema เดียวกับปี 2014 (`name:string,gender:string,count:integer`) จากนั้นเขียน Query เปรียบเทียบดังนี้:

```sql
WITH ranked_2014 AS (
  SELECT
    gender,
    name,
    count,
    ROW_NUMBER() OVER (PARTITION BY gender ORDER BY count DESC) AS rn
  FROM `babynames.names_2014`
),
ranked_2015 AS (
  SELECT
    gender,
    name,
    count,
    ROW_NUMBER() OVER (PARTITION BY gender ORDER BY count DESC) AS rn
  FROM `babynames.names_2015`
)
SELECT
  y14.gender,
  y14.name AS top1_name_2014,
  y14.count AS count_2014,
  y15.name AS top1_name_2015,
  y15.count AS count_2015,
  (y15.count - y14.count) AS count_diff,
  ROUND(SAFE_DIVIDE(y15.count - y14.count, y14.count) * 100, 2) AS pct_change
FROM ranked_2014 AS y14
INNER JOIN ranked_2015 AS y15
  ON y14.gender = y15.gender
WHERE y14.rn = 1
  AND y15.rn = 1
ORDER BY y14.gender;
```

**คำอธิบาย:** ใช้ CTE ร่วมกับ Window Function `ROW_NUMBER() OVER (PARTITION BY gender ORDER BY count DESC)` เพื่อจัดอันดับชื่อยอดนิยมของแต่ละเพศในทั้งสองปี แล้วกรองเอาเฉพาะอันดับที่ 1 (`rn = 1`) มา `INNER JOIN` กันตามเพศ เพื่อเปรียบเทียบชื่อ ส่วนต่างจำนวน (`count_diff`) และเปอร์เซ็นต์การเปลี่ยนแปลง (`pct_change`)

**ผลลัพธ์:**
![ผลลัพธ์โจทย์เสริม](screenshots/6.png)

---

## การรัน Python BigQuery Client (`analyze.py`)

สคริปต์ `analyze.py` ใช้เชื่อมต่อกับ BigQuery ผ่านไลบรารี `google-cloud-bigquery` โดยอ่านค่า Project ID จากไฟล์ `.env` (ไม่มีการเก็บ API Key หรือ Credentials ไว้ใน Repository)

### วิธีติดตั้งและรัน

```bash
# 1. สร้างและเปิดใช้งาน Virtual Environment
python3 -m venv .venv
source .venv/bin/activate  # สำหรับ Windows: .venv\Scripts\activate

# 2. ติดตั้ง Dependencies
pip install -r requirements.txt

# 3. สร้างไฟล์ .env จากไฟล์ตัวอย่าง แล้วใส่ GCP_PROJECT_ID ของคุณ
cp .env.example .env

# 4. ยืนยันตัวตนกับ Google Cloud (หากรันบน Cloud Shell สามารถข้ามขั้นตอนนี้ได้)
gcloud auth application-default login

# 5. รันสคริปต์
python analyze.py
```

---

## การใช้งาน AI (AI Usage Disclosure)

- **การตั้งค่าสภาพแวดล้อมและการโหลดข้อมูล:** ใช้ AI ช่วยแนะนำขั้นตอนการใช้งาน BigQuery Sandbox, การแก้ปัญหาการดาวน์โหลดไฟล์ `names.zip` บน Cloud Shell และคำสั่ง `bq load` สำหรับสร้างตาราง `names_2014` และ `names_2015`
- **การเขียนและปรับปรุง SQL:** ใช้ AI ช่วยทบทวนโครงสร้าง `HAVING COUNT(DISTINCT gender) = 2` สำหรับโจทย์หาชื่อ Unisex และการใช้ CTE ร่วมกับ `ROW_NUMBER()` และ `SAFE_DIVIDE()` สำหรับโจทย์เสริมเทียบปี 2014 กับ 2015
- **Python Client และเอกสาร:** ใช้ AI ช่วยร่างโครงสร้างสคริปต์ `analyze.py` สำหรับเชื่อมต่อ BigQuery API และช่วยจัดรูปแบบเอกสาร `README.md`
- **การตรวจสอบจริง:** ดำเนินการสร้างโปรเจกต์ โหลดตาราง รันคำสั่ง SQL ทุกข้อ ตรวจสอบผลลัพธ์จริงบน BigQuery Studio และบันทึกภาพหน้าจอด้วยตนเองทั้งหมด