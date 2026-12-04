# Capstone Report — QA Lab · Ticket Desk

วันที่รัน: 2 ธันวาคม 2026
สภาพแวดล้อม: Windows, Python 3.13.4 (ใน `.venv`), Robot Framework 7.5.1, Google Chrome
Server: `http://127.0.0.1:8271` (รันค้างไว้ ไม่ได้ restart ระหว่างการทดสอบ)

## 1. สรุปผล

| รายการ | ผล |
| :--- | :--- |
| Test cases ทั้งหมด | **17 tests** |
| Full suite รอบที่ 1 (ไม่ restart server) | **17 passed, 0 failed** |
| Full suite รอบที่ 2 (ไม่ restart server) | **17 passed, 0 failed** |
| Headless Chrome (จำลอง CI บนเครื่อง) | **17 passed, 0 failed** |
| Intentional Fail | **1 failed** ตามที่ตั้งใจ |
| หลังแก้และรันซ้ำ | **1 passed** |

ชุดเริ่มต้น 10 เคส + เคส 81 ตัวที่มีอยู่เดิม 1 เคส + เคสใหม่ 6 เคส = 17 เคส

## 2. เคสใหม่ 6 เคส

| ID | Test case | ช่องทาง | สิ่งที่ตรวจ |
| :--- | :--- | :--- | :--- |
| TC-UI-01 | Minimum 1-Character Title Is Accepted | UI | ชื่อ 1 ตัวสร้างสำเร็จ, จำนวนแถว +1, แถวล่าสุดตรง `#id · A · open` |
| TC-UI-02 | Maximum 80-Character Title Is Accepted | UI | ชื่อ 80 ตัวสร้างสำเร็จ, ข้อความไม่ถูกตัด, จำนวนแถว +1 |
| TC-UI-03 | Over-Limit 81-Character Title Is Rejected | UI | error ข้อความยาวเกิน และจำนวนแถวไม่เพิ่ม |
| TC-4-api | Whitespace Title Is Rejected | API | title เป็นช่องว่างล้วน → 400 `Title is required` |
| TC-5-api | Wrong Password Login Is Rejected | API | password ผิด → 401 และไม่มี `token` |
| TC-6-api | Token After Logout Is Rejected | API | token เดิมหลัง logout → 401 `Unauthorized` |

> หมายเหตุ: `Title Longer Than Limit Is Rejected` ใน `tests/ui/tickets.robot` ทดสอบพฤติกรรม 81 ตัวซ้ำกับ `TC-UI-03` ควรเก็บไว้เพียงเคสเดียวหรือแยกเจตนาการตรวจให้ชัดเจน

## 3. คำสั่งที่ใช้และหลักฐาน Repeatability

รันจากโฟลเดอร์ `robot-qa-starter` โดยไม่หยุด/เริ่ม server ใหม่ระหว่างสองรอบ:

```powershell
.\.venv\Scripts\python.exe -m robot --outputdir results/capstone-run1 tests
.\.venv\Scripts\python.exe -m robot --outputdir results/capstone-run2 tests
.\.venv\Scripts\python.exe -m robot --variable BROWSER:headlesschrome --outputdir results/ci-local tests
```

หลักฐาน:

- `results/capstone-run1/report.html`, `log.html`, `output.xml`
- `results/capstone-run2/report.html`, `log.html`, `output.xml`
- `results/ci-local/report.html`, `log.html`, `output.xml`

## 4. Intentional Fail → Root Cause → Fix

### Fail Evidence

แก้ข้อความ expected ของ `TC-UI-03` ชั่วคราวจาก:

```robotframework
Title must be 80 characters or fewer
```

เป็น:

```robotframework
Title must be 80 characters or less
```

แล้วรัน:

```powershell
.\.venv\Scripts\python.exe -m robot --test "TC-UI-03 Over-Limit 81-Character Title Is Rejected" --outputdir results/intentional-fail tests/ui/tickets.robot
```

ผลที่ได้:

```text
Element 'css:[data-testid="ticket-error"]' did not get text
'Title must be 80 characters or less' in 5 seconds.
1 test, 0 passed, 1 failed
```

หลักฐาน: `results/intentional-fail/report.html`, `log.html`, `selenium-screenshot-1.png`

### Root Cause

ไม่ใช่ defect ของระบบ — ระบบแสดงข้อความตาม contract ว่า
`Title must be 80 characters or fewer` แต่ฝั่งเทสต์แก้ expected เป็นข้อความอื่น
จึงเป็น **test defect (assertion/expected ไม่ตรง requirement)**

### Fix & Re-verify

คืนข้อความ expected ให้ตรง contract แล้วรันเฉพาะเคสอีกครั้ง:

```powershell
.\.venv\Scripts\python.exe -m robot --test "TC-UI-03 Over-Limit 81-Character Title Is Rejected" --outputdir results/capstone-fixed tests/ui/tickets.robot
```

ผล: `1 test, 1 passed, 0 failed`
หลักฐาน: `results/capstone-fixed/report.html`, `log.html`, `output.xml`

## 5. สถานะ CI / PR

- ในโฟลเดอร์นี้ยัง **ไม่มี `.git`** และยังไม่ได้เชื่อม repository/remote จึงยังไม่ได้รัน GitHub Actions จริง
- มี `.github/workflows/robot.yml` พร้อมใช้งาน และได้รัน headless บนเครื่องแล้วเพื่อยืนยันว่าคำสั่งหลักทำงาน
- ขั้น CI บน GitHub (Actions run + artifact `robot-results`) ต้องถือเป็น **ยังไม่ได้ประเมิน** จนกว่าจะ push ขึ้น repository ของทีม

## 6. ช่องว่างที่ควรทำต่อ

1. แยก locator ออกเป็น `resources/locators.resource` และแยก API keyword เป็น `resources/api.resource` ตามที่ `test-plan.md` ระบุ
2. ลบหรือรวมเคส 81 ตัวที่ซ้ำกัน (`Title Longer Than Limit Is Rejected` กับ `TC-UI-03`)
3. เพิ่ม wait ที่ผูกกับจำนวนแถว/ข้อความแถวล่าสุดใน `TC-UI-01` และ `TC-UI-02` เพื่อลดโอกาส flaky จาก race ระหว่าง `ticket-status` กับ `ticket-list`
4. พิจารณาใช้ชื่อ 80 ตัวที่มี timestamp เพื่อพิสูจน์ทั้งความยาวครบและความไม่ซ้ำ
5. อัปเดต `README.md` ให้มีคำสั่งรันเคสเดียว รันตาม tag และคำสั่ง capstone
6. บันทึกส่วนต่าง Python 3.13.4 ที่ใช้จริงเทียบกับ baseline 3.12 ในคู่มือ

## 7. คำสั่งสำหรับสาธิต 10 นาที

```powershell
# รันเคสเดียว
.\.venv\Scripts\python.exe -m robot -t "TC-UI-01 Minimum 1-Character Title Is Accepted" --outputdir results/demo-single tests/ui/tickets.robot

# รันตาม tag
.\.venv\Scripts\python.exe -m robot --include boundary --outputdir results/demo-tag tests
.\.venv\Scripts\python.exe -m robot --include smoke --outputdir results/demo-smoke tests
```

จุดที่ต้องอธิบาย: locator ที่เลือก, เหตุผลที่ใช้ wait แทน Sleep, assertion ที่จับผลธุรกิจและผลข้างเคียง, วิธีทำให้ข้อมูลรันซ้ำได้โดยไม่ล้าง server

## 8. Checklist เทียบ Rubric

| ด้าน | สถานะ |
| :--- | :--- |
| Test design (25) | ผ่าน — มี happy / negative / boundary ครบ |
| Assertions (25) | ผ่าน — จับ fail ที่ตั้งใจได้ และตรวจผลข้างเคียง |
| Repeatability (20) | ผ่าน — รัน 2 รอบติดกันโดยไม่ restart server |
| Maintainability (15) | บางส่วน — ยังไม่ได้แยก locator/API resource |
| Evidence / Handoff (15) | บางส่วน — มีหลักฐาน fail → fix แล้ว แต่ยังไม่มี PR/CI บน remote |
