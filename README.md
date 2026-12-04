# Robot QA lab

คู่มือ HTML ภาษาไทยเป็นเอกสารหลัก ชุดนี้เป็นโปรเจกต์ฝึกที่แตก ZIP แล้วรันได้
ใช้ Python 3.12 และ Google Chrome; ติดตั้งแพ็กเกจและดาวน์โหลด driver ครั้งแรกต้องใช้อินเทอร์เน็ต

## Windows / PowerShell

เปิด Terminal ในโฟลเดอร์นี้ (ต้องเห็น requirements.txt)

```powershell
py -3.12 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe -m robot --version
.\.venv\Scripts\python.exe demo/server.py
```

เปิด PowerShell อีกหน้าต่างในโฟลเดอร์เดิม โดยคงหน้าต่าง server ไว้

```powershell
.\.venv\Scripts\python.exe -m robot --outputdir results tests
```

## macOS / Linux

ติดตั้ง Python 3.12 ตามระบบปฏิบัติการก่อน แล้วเปิด Terminal ในโฟลเดอร์นี้

```bash
python3.12 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
python -m robot --version
python demo/server.py
```

เปิด Terminal อีกหน้าต่างในโฟลเดอร์เดิม

```bash
source .venv/bin/activate
python -m robot --outputdir results tests
```

## Commands (macOS/Linux after activation; Windows replace python with .\.venv\Scripts\python.exe)

```bash
python -m robot --outputdir results/basics tests/basics
python -m robot --outputdir results/ui tests/ui
python -m robot --outputdir results/api tests/api
python -m robot --include smoke --outputdir results/smoke tests
python -m robot --variable BROWSER:headlesschrome --outputdir results/headless tests
python -m robot --dryrun --outputdir results/dryrun tests
```

ผลเริ่มต้น: 10 test cases (1 basics, 5 UI, 4 API) ทั้งหมดควรผ่าน
กรณี data-driven มีข้อมูล 2 แถวใน test case เดียว จึงนับเป็น 1 test case
เปิด results/report.html เพื่อดูภาพรวม และ results/log.html เพื่อดูแต่ละ keyword
SeleniumLibrary จะเก็บภาพเมื่อ keyword ล้มเหลว ภาพอยู่ในโฟลเดอร์ results ที่ใช้รัน
--dryrun ตรวจโครงสร้างและการจับคู่ keyword โดยไม่เปิด browser หรือเรียก API จึงไม่ยืนยัน behavior จริง

## Demo contract

- URL: http://127.0.0.1:8271
- Account: qa@example.test / RobotQA123! (ข้อมูลสมมติ)
- POST /api/login JSON: email, password → 200 token; ผิด → 401
- GET /api/health → 200 {"status":"ok"}
- GET /api/tickets + Authorization: Bearer <token> → 200 list
- POST /api/tickets + token, JSON title → 201 id/title/status
- title หลัง trim ต้องยาว 1–80 อักขระ; ว่าง → 400; ยาวเกิน → 400
- ไม่มี token → 401; POST /api/logout + token → 200 และเพิกถอน token
- UI ใช้ data-testid; ข้อมูลเก็บในหน่วยความจำและหายเมื่อ restart server
- รันเทสต์แบบลำดับก่อน ชุดนี้ไม่ออกแบบมาสำหรับ parallel execution
- ใช้ localhost และข้อมูลฝึกเท่านั้น; ห้ามใช้ server นี้เป็นระบบ production

## CI

ไฟล์ .github/workflows/robot.yml เป็นตัวอย่างสำหรับ GitHub.com
push โปรเจกต์ที่ root repository แล้วเปิด Actions; ต้องเปิดใช้ Actions และ runner ต้องเข้าถึงเครือข่าย
workflow เริ่ม server, รอ health check, รัน headless Chrome แล้ว upload results แม้เทสต์ fail
ยังต้องตรวจ workflow จริงบน repository ของทีม เพราะนโยบาย/runner อาจต่างกัน

## ทำงานกับทีม

สร้าง branch, เพิ่ม test พร้อม requirement/expected result, รันเฉพาะไฟล์ที่แก้และ smoke,
แนบคำสั่ง ผล และข้อจำกัดใน PR; ไม่ commit .venv, results หรือข้อมูลลับ
เวอร์ชันหลักถูกกำหนดใน requirements.txt; ถ้าต้องการซ้ำทั้ง dependency graph ให้ทีมสร้าง
requirements-lock.txt จาก environment ใหม่ด้วย python -m pip freeze > requirements-lock.txt

ตรวจบทเรียน/แพ็กเกจ: 1 ธันวาคม 2026
"# robot-qa-starter" 
