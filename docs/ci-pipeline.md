# CI Pipeline — อธิบายทีละ Stage

เอกสารนี้อธิบายว่าแต่ละ stage ใน `Jenkinsfile` มีไว้ทำไม และทำไมจึงจัดลำดับแบบนี้
เป้าหมายคือให้ทุก build เริ่มจากสภาพแวดล้อมที่สะอาด รันเทสต์ครบ และเก็บหลักฐานได้แม้เทสต์ fail

## ภาพรวม

```
Setup Environment
      ↓
Start Demo Server
      ↓
Smoke Tests
      ↓
API Tests
      ↓
UI Tests
      ↓
post { always }  → kill server + รวม report + archive artifacts
```

## 1. Setup Environment

**ทำอะไร**

- ลบ `results/` เก่า, `server.pid`, `server.log`
- สร้าง `.venv`
- อัปเกรด `pip`
- ติดตั้ง dependency จาก `requirements.txt`

**ทำไมต้องมี**

- ทำให้ทุก build เริ่มจาก dependency ชุดเดียวกัน ลดปัญหา "เครื่องนี้ผ่าน เครื่องนั้นไม่ผ่าน"
- ลบ report เก่าเพื่อไม่ให้ artifact ของ build ใหม่ปนกับผลของ build ก่อน
- ถ้า dependency ติดตั้งไม่ได้ จะ fail เร็วตั้งแต่ต้น ไม่เสียเวลาไปรันเทสต์

## 2. Start Demo Server

**ทำอะไร**

- เริ่ม `demo/server.py` แบบซ่อนหน้าต่าง
- เก็บ process ID ไว้ใน `server.pid` เพื่อ kill ใน `post`
- รอจน server พร้อมด้วย `demo/wait_ready.py`

**ทำไมต้องมี**

- UI Tests และ API Tests ต้องมี server จริงให้เรียก
- การรอ health check ก่อนเริ่มเทสต์ช่วยลด flaky จาก race condition ที่เทสต์เริ่มก่อน server พร้อม
- `JENKINS_NODE_COOKIE=dontKillMe` ป้องกัน Jenkins kill process ลูกตอนจบ step

## 3. Smoke Tests

**ทำอะไร**

- รัน `tests/basics`

**ทำไมต้องมี**

- เป็นชุดที่เร็วที่สุด ใช้ตรวจว่าโครงหลักยังทำงาน
- ถ้าพื้นฐานพัง จะ fail เร็ว ไม่ต้องรอ UI Tests ที่ใช้เวลานาน

## 4. API Tests

**ทำอะไร**

- รัน `tests/api`

**ทำไมต้องมี**

- ตรวจ contract ของ backend โดยไม่ต้องเปิด browser
- เร็วกว่าและแยกปัญหา API ออกจากปัญหา UI ได้ชัดเจน
- ถ้า API fail แต่ UI ผ่าน จะช่วยชี้ว่าปัญหาอยู่ที่ layer ไหน

## 5. UI Tests

**ทำอะไร**

- รัน `tests/ui`
- ส่งค่า `BROWSER` จาก parameter เข้าไป
- ค่าเริ่มต้นคือ `headlesschrome` และมี fallback เป็น `headlesschrome` หากไม่ได้ส่งค่า

**ทำไมต้องมี**

- ตรวจ behavior จริงผ่าน browser ตั้งแต่ login จนถึงการสร้าง ticket
- การแยก stage ทำให้เห็นชัดว่า failure มาจาก UI ไม่ใช่ API
- CI ใช้ `headlesschrome` เพื่อไม่ต้องพึ่ง desktop session ของเครื่อง Jenkins

## post { always }

**ทำอะไร**

1. kill demo server ที่ค้างอยู่
2. ใช้ `rebot` รวม `output.xml` จาก smoke/API/UI เป็น report เดียว
3. สร้าง `results/combined/output.xml` เพื่อใช้เทียบผลกับ local
4. พิมพ์สรุป `COMBINED TOTAL: pass=... fail=... skip=...` ลง console
5. `archiveArtifacts` เก็บ `results/**` และ `server*.log`

**ทำไมต้องเป็น `post { always }`**

- Jenkins จะข้าม stage ปกติที่เหลือเมื่อ stage ก่อนหน้าล้ม
- ถ้าเอา `archiveArtifacts` ไปไว้ใน stage ปกติ เวลาเทสต์ fail จะไม่มี report ให้เก็บ
- `post { always }` ทำงานทุกกรณี จึงเป็นจุดที่เหมาะที่สุดสำหรับ cleanup และเก็บหลักฐาน

## Artifact ที่ได้

- `results/smoke/report.html`, `log.html`, `output.xml`
- `results/api/report.html`, `log.html`, `output.xml`
- `results/ui/report.html`, `log.html`, `output.xml`
- `results/combined/report.html`, `log.html`, `output.xml`
- `server.log`, `server.err.log`

## การรัน local ให้ตรงกับ CI

รันใน clone แยก ไม่ควรใช้ workspace ของ Jenkins เพราะ stage Setup จะลบ `results` ทุก build

```powershell
.\.venv\Scripts\python.exe -m robot `
  --variable BROWSER:headlesschrome `
  --outputdir results\ci-local tests
```

ผลที่ต้องได้คือ **17 tests, 17 passed, 0 failed** และใช้ `headlesschrome` เหมือน CI
