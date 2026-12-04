# แผนทดสอบ: Ticket Desk Release Quality (Capstone)

**ระบบที่ทดสอบ:** QA Lab · Ticket Desk — `http://127.0.0.1:8271`
**บัญชีทดสอบ:** `qa@example.test` / `RobotQA123!`
**อ้างอิง Contract:** `README.md`, `demo/server.py`, `demo/index.html`

> **สรุปสั้น**
>
> - **เป้าหมาย:** ตรวจคุณภาพระบบก่อนปล่อยงาน 1 รอบ ครอบคลุม Happy Path, Negative, Boundary และ Security
> - **ชุดทดสอบ:** 17 เคส = Baseline 10 + Capstone ที่เขียนเอง 6 + เคส 81 ตัวอักษรเดิมอีก 1
> - **สถานะล่าสุด (3 ธ.ค. 2026):** รันซ้ำ 2 รอบโดยไม่ restart server ผ่าน **17/17**
> - **งานค้าง:** แยก `resources/locators.resource` และ `resources/api.resource`, ยุบเคส 81 ตัวที่ซ้ำ, อัปเดต `README.md`
>
> **หมายเหตุ:** การรันแค่ 10 เคสเริ่มต้น **ไม่ถือว่างาน Capstone เสร็จสมบูรณ์** ต้องมีเคสที่ออกแบบเองอย่างน้อย 6 เคส, มีหลักฐาน Intentional Fail → Root Cause → Fix และพร้อมสาธิต/ส่งมอบ

---

## 1. Contract ที่ต้องทดสอบ

| รหัส | ช่องทาง | ข้อกำหนด |
| :--- | :--- | :--- |
| **REQ-AUTH-01** | API / UI | `POST /api/login` รับ JSON `email`, `password` → สำเร็จได้ `200` พร้อม `token`; ข้อมูลผิดได้ `401` (`Invalid email or password`) และไม่มี `token` |
| **REQ-AUTH-02** | API | `/api/tickets` และ `/api/logout` ต้องมี `Authorization: Bearer <token>`; ถ้าไม่มีหรือ token ถูกเพิกถอนแล้วต้องได้ `401` (`Unauthorized`) |
| **REQ-AUTH-03** | API / UI | `POST /api/logout` ด้วย token ที่ใช้ได้ → `200` (`logged out`) และเพิกถอน token ทันที ใช้ token เดิมต่อไม่ได้ |
| **REQ-TKT-01** | API / UI | `POST /api/tickets` รับ `title` ที่ `trim()` แล้วยาว **1–80 ตัวอักษร**; สำเร็จได้ `201` (`id`, `title`, `status: "open"`) และแสดงในรายการ |
| **REQ-TKT-02** | API / UI | `title` ว่างหรือเป็นช่องว่างล้วนหลัง `trim()` → `400` (`Title is required`) และไม่สร้างรายการเพิ่ม |
| **REQ-TKT-03** | API / UI | `title` หลัง `trim()` ยาวเกิน 80 ตัวอักษร (เช่น 81 ตัว) → `400` (`Title must be 80 characters or fewer`) และไม่สร้างรายการเพิ่ม |
| **REQ-UI-01** | UI | สร้าง Ticket สำเร็จแล้ว `ticket-list` ต้องแสดง `#<id> · <title> · open` โดยไม่ตัดข้อความ และ `ticket-status` แสดง `Ticket created` |

---

## 2. ภาพรวม Test Cases

### 2.1 ตารางสรุป

| กลุ่ม | ไฟล์ | จำนวน | ประกอบด้วย |
| :--- | :--- | ---: | :--- |
| Basics | `tests/basics/hello.robot` | 1 | `First Robot Test` |
| UI Login | `tests/ui/login.robot` | 3 | Valid login, Wrong password, Invalid accounts (data-driven 2 แถว นับเป็น 1 เคส) |
| UI Tickets | `tests/ui/tickets.robot` | 6 | Baseline 2 + Capstone 3 + เคส 81 ตัวเดิม 1 |
| API Tickets | `tests/api/tickets.robot` | 7 | Baseline 4 + Capstone 3 |
| **รวม** |  | **17** |  |

### 2.2 Baseline 10 เคส

ชุดนี้ต้องผ่านทั้งหมด และ **ห้ามแก้ให้ Assertion อ่อนลง**

| กลุ่ม | Test Case | ไฟล์ |
| :--- | :--- | :--- |
| Basics | `First Robot Test` | `tests/basics/hello.robot` |
| UI Login | `Valid User Can Login And Logout` | `tests/ui/login.robot` |
| UI Login | `Wrong Password Is Rejected` | `tests/ui/login.robot` |
| UI Login | `Invalid Accounts Are Rejected` | `tests/ui/login.robot` |
| UI Tickets | `User Can Create A Ticket` | `tests/ui/tickets.robot` |
| UI Tickets | `Empty Title Is Rejected` | `tests/ui/tickets.robot` |
| API | `Service Is Healthy` | `tests/api/tickets.robot` |
| API | `Authenticated User Can Create Ticket` | `tests/api/tickets.robot` |
| API | `Unauthenticated Request Is Rejected` | `tests/api/tickets.robot` |
| API | `Authenticated Empty Title Is Rejected` | `tests/api/tickets.robot` |

### 2.3 Capstone 6 เคส (ออกแบบและเขียนเอง)

| ID | Test Case | ช่องทาง | ประเภท | Requirement |
| :--- | :--- | :--- | :--- | :--- |
| **TC-UI-01** | ชื่อ 1 ตัวอักษร (Min Valid) | UI | Boundary | REQ-TKT-01, REQ-UI-01 |
| **TC-UI-02** | ชื่อ 80 ตัวอักษร (Max Valid) | UI | Boundary | REQ-TKT-01, REQ-UI-01 |
| **TC-UI-03** | ชื่อ 81 ตัวอักษร (Invalid) | UI | Boundary | REQ-TKT-03 |
| **TC-API-01** | ชื่อช่องว่างล้วน | API | Negative | REQ-TKT-02 |
| **TC-API-02** | ล็อกอินด้วยรหัสผ่านผิด | API | Negative | REQ-AUTH-01 |
| **TC-API-03** | ใช้ Token เดิมหลัง Logout | API | Security | REQ-AUTH-02, REQ-AUTH-03 |

#### TC-UI-01 · ชื่อ 1 ตัวอักษร (Boundary — ค่าต่ำสุดที่ถูกต้อง)

- **ชื่อในโค้ด:** `TC-UI-01 Minimum 1-Character Title Is Accepted`
- **ข้อมูลทดสอบ:** `title = "A"` (ยาว 1 ตัวอักษร)
- **ขั้นตอน:**
  1. Login เข้า Dashboard
  2. นับจำนวนแถว `[data-testid="ticket-row"]` ก่อนสร้าง เก็บเป็น `${before}`
  3. กรอก `"A"` แล้วกดสร้าง
  4. ตรวจแถวล่าสุด (`:last-child`)
- **ผลที่คาดหวัง:**
  - `ticket-status` แสดง `Ticket created`
  - `ticket-error` ถูกซ่อน
  - จำนวนแถวเพิ่มเป็น `${before} + 1`
  - แถวล่าสุดมีข้อความตรงกับ `#${before + 1} · A · open`
- **จุดที่ต้องระวัง:** ชื่อ `"A"` มีโอกาสซ้ำกับรอบก่อน จึงห้ามตรวจแค่ข้อความใน `ticket-list` ต้องยืนยันด้วยจำนวนแถว + แถวล่าสุด

#### TC-UI-02 · ชื่อ 80 ตัวอักษร (Boundary — ค่าสูงสุดที่ถูกต้อง)

- **ชื่อในโค้ด:** `TC-UI-02 Maximum 80-Character Title Is Accepted`
- **ข้อมูลทดสอบ:** ปัจจุบันใช้ `"A" * 80` (ยาว 80 พอดี)
  - แนวทางปรับปรุง: เติม timestamp/suffix ให้ครบ 80 ตัว เพื่อพิสูจน์ความไม่ซ้ำ
- **ขั้นตอน:**
  1. Login เข้า Dashboard
  2. นับจำนวนแถว `${before}`
  3. กรอกชื่อ 80 ตัว แล้วกดสร้าง
  4. ตรวจข้อความแถวล่าสุดแบบ Exact Match
- **ผลที่คาดหวัง:**
  - `ticket-status` แสดง `Ticket created`
  - จำนวนแถวเพิ่มเป็น `${before} + 1`
  - แถวล่าสุดตรงกับ `#${before + 1} · ${title} · open` ครบทั้ง 80 ตัว ไม่ถูกตัด

#### TC-UI-03 · ชื่อ 81 ตัวอักษร (Boundary — ค่าเกินที่ต้องปฏิเสธ)

- **ชื่อในโค้ด:** `TC-UI-03 Over-Limit 81-Character Title Is Rejected`
- **ข้อมูลทดสอบ:** สตริงยาว 81 ตัวอักษร (`"A" * 81`)
- **ขั้นตอน:**
  1. Login เข้า Dashboard
  2. นับจำนวนแถว `${before}`
  3. กรอกชื่อ 81 ตัว แล้วกดสร้าง
  4. ตรวจ error message และนับจำนวนแถวอีกครั้ง
- **ผลที่คาดหวัง:**
  - `ticket-error` แสดง `Title must be 80 characters or fewer`
  - `ticket-status` ไม่แสดง
  - จำนวนแถวเท่ากับ `${before}` (ไม่เพิ่ม)

#### TC-API-01 · ชื่อช่องว่างล้วน (Negative)

- **ชื่อในโค้ด:** `TC-4-api Whitespace Title Is Rejected`
- **ข้อมูลทดสอบ:** JSON `{"title": "     "}` (5 spaces)
- **ขั้นตอน:**
  1. `POST /api/login` เพื่อขอ token
  2. นับจำนวน ticket เดิมจาก `GET /api/tickets`
  3. `POST /api/tickets` ด้วยช่องว่างล้วน
  4. ตรวจ `GET /api/tickets` อีกครั้ง
- **ผลที่คาดหวัง:**
  - `POST /api/tickets` ได้ HTTP `400`
  - JSON `error` เท่ากับ `Title is required`
  - จำนวน ticket ในระบบไม่เพิ่ม

#### TC-API-02 · ล็อกอินด้วยรหัสผ่านผิด (Negative)

- **ชื่อในโค้ด:** `TC-5-api Wrong Password Login Is Rejected`
- **ข้อมูลทดสอบ:** `{"email": "qa@example.test", "password": "WrongPassword123!"}`
- **ขั้นตอน:**
  1. ยิง `POST /api/login` ด้วย email ถูกแต่ password ผิด
  2. ตรวจ status code และ keys ใน response JSON
- **ผลที่คาดหวัง:**
  - ได้ HTTP `401`
  - JSON `error` เท่ากับ `Invalid email or password`
  - Response **ไม่มี key `token`**

#### TC-API-03 · ใช้ Token เดิมหลัง Logout (Security)

- **ชื่อในโค้ด:** `TC-6-api Token After Logout Is Rejected`
- **ข้อมูลทดสอบ:** token จาก `POST /api/login` ที่ถูกเพิกถอนผ่าน `POST /api/logout`
- **ขั้นตอน:**
  1. `POST /api/login` เก็บ `${token}`
  2. ยิง `POST /api/logout` ด้วย token นั้น (คาดหวัง `200`)
  3. นำ token เดิมยิง `GET /api/tickets` (และ/หรือ `POST /api/tickets`)
- **ผลที่คาดหวัง:**
  - `POST /api/logout` ได้ `200` (`logged out`)
  - คำขอถัดไปด้วย token เดิมได้ HTTP `401`
  - JSON `error` เท่ากับ `Unauthorized`

### 2.4 กลยุทธ์รันซ้ำโดยไม่ล้างข้อมูล (Repeatability)

- **เคสชื่อ 1 ตัวอักษร:** ห้ามใช้แค่ `Wait Until Element Contains  ticket-list  A` เพราะอาจจับรายการเก่า ต้องใช้จำนวนแถวก่อนสร้าง (`${before}`) + id ที่คาด (`${before} + 1`) + ตรวจแถวสุดท้ายแบบ Exact Match
- **เคสชื่อ 80 ตัวอักษร:** ใส่ timestamp/ตัวเลขสุ่มแล้วเติมให้ครบ 80 ตัว ร่วมกับตรวจจำนวนแถว `+1` และ Exact Match แถวล่าสุด
- **ห้ามใช้ Fixed `Sleep`:** ใช้ Explicit Wait เช่น `Wait Until Element Is Visible`, `Wait Until Element Contains`, `Wait Until Keyword Succeeds` และ `Get Element Count`
- **เหตุผล:** server เก็บข้อมูลในหน่วยความจำและไม่ถูกล้างระหว่างรันซ้ำ ข้อมูลจึงชนกันได้ถ้า Assertion อ่อนเกินไป

### 2.5 สถานะล่าสุดและงานค้าง

| รายการ | สถานะ |
| :--- | :--- |
| รัน 2 รอบติดกันโดยไม่ restart server | ✅ ผ่าน 17/17 |
| แยก locator เป็น `resources/locators.resource` | ⬜ ยังไม่ทำ |
| แยก API keyword เป็น `resources/api.resource` | ⬜ ยังไม่ทำ |
| ยุบ/แยกเคส 81 ตัวที่ซ้ำ (`Title Longer Than Limit Is Rejected` กับ `TC-UI-03`) | ⬜ ยังไม่ทำ |
| อัปเดต `README.md` ให้รันได้ทุกเครื่อง | ⬜ ต้องอัปเดต |

---

## 3. สิ่งที่ยังไม่ทดสอบ (Out of Scope)

| หัวข้อ | สถานะ / เหตุผล |
| :--- | :--- |
| Performance / Concurrency / Load | ยังไม่ทดสอบ request พร้อมกันหรือ race condition ของ `TOKENS` / `TICKETS` เพราะชุดเทสต์ออกแบบให้รันแบบลำดับ |
| Responsive / Cross-Browser | ทดสอบเฉพาะ Chrome / Headless Chrome ขนาด `1280x900` บน Desktop ยังไม่ครอบคลุม Safari, Firefox หรือมือถือ |
| Multi-User / RBAC | ระบบมีบัญชีเดียว (`qa@example.test`) จึงยังไม่ทดสอบสิทธิ์ข้ามบัญชีหรือบทบาท |
| Input Validation ขั้นสูง | ยังไม่ทดสอบ XSS, Unicode/Emoji/ภาษาไทย, HTTP method ที่ไม่อนุญาต (`PUT`/`DELETE`) หรือ payload เกิน 16KB (`413`) |
| Data Persistence | ข้อมูลอยู่ในหน่วยความจำ (`demo/server.py`) จึงหายเมื่อ restart และยังไม่ทดสอบ persistence |
| CI / PR บน remote | `.github/workflows/robot.yml` มีอยู่ แต่ถ้ายังไม่มีสิทธิ์ push/runner จะระบุเป็นช่องว่างและใช้ผลรัน headless บนเครื่องแทน |

---

## 4. โครงสร้างไฟล์ที่ต้องการ (Maintainability)

แยก Config, Locators, Reusable Keywords และ Test Cases ให้ชัดเจน

| ไฟล์ | หน้าที่ | สถานะ |
| :--- | :--- | :--- |
| `data/env.py` | ค่าคอนฟิกและข้อมูลทดสอบ (`BASE_URL`, `BROWSER`, `DEMO_USER`, `DEMO_PASSWORD`, `WAIT`) — **ห้ามใส่ข้อมูลลับจริง** | มีแล้ว |
| `resources/locators.resource` | รวม `data-testid` locator ทั้งหมด | ต้องแยกเพิ่ม |
| `resources/web.resource` | UI keywords (เปิดเบราว์เซอร์, Login, Create Ticket, Count Rows, Verify Row, Close Browser) | มีแล้ว |
| `resources/api.resource` | API keywords (สร้าง Session, Login รับ Token, Logout, Create/Get Tickets) | ต้องแยกเพิ่ม |
| `tests/basics/hello.robot` | Test case พื้นฐาน | มีแล้ว |
| `tests/ui/login.robot` | UI Login cases | มีแล้ว |
| `tests/ui/tickets.robot` | UI Ticket cases | มีแล้ว |
| `tests/api/tickets.robot` | API Ticket cases | มีแล้ว |
| `README.md` | คำสั่งรันสำหรับ Windows / macOS / Linux, รันทั้งหมด, รันตาม Tag, รันเคสเดียว, รันแบบ Headless | ต้องอัปเดต |

**Tag ที่ใช้:** `smoke`, `regression`, `ui`, `api`, `boundary`, `negative`, `security`

---

## 5. แผนรันและเก็บหลักฐาน

### 5.1 รันครบชุด 2 รอบ (ไม่ล้างข้อมูล)

1. สตาร์ตเซิร์ฟเวอร์ครั้งเดียว

   ```powershell
   .\.venv\Scripts\python.exe demo/server.py
   ```

2. รันรอบที่ 1

   ```powershell
   .\.venv\Scripts\python.exe -m robot --outputdir results/capstone-run1 tests
   ```

3. รันรอบที่ 2 โดยไม่ restart และไม่ล้างข้อมูล

   ```powershell
   .\.venv\Scripts\python.exe -m robot --outputdir results/capstone-run2 tests
   ```

**ผลที่ต้องได้:** ผ่าน 17/17 ทั้งสองรอบ และข้อมูลไม่ชนกัน

### 5.2 หลักฐาน Intentional Fail → Root Cause → Fix

จำลองจุดผิดพลาด 1 จุด เพื่อพิสูจน์ว่า Assertion จับบั๊กได้จริง (ไม่ใช่ตรวจแค่ HTTP 200 หรือเปิดหน้าได้)

| ขั้น | สิ่งที่ทำ | หลักฐานที่เก็บ |
| :--- | :--- | :--- |
| 1. Fail | แก้ `expected_status` / ข้อความ error / `demo/server.py` ชั่วคราว เช่น ปิดการ trim หรือแก้ข้อความ error แล้วรันเคสที่เกี่ยวข้อง | คำสั่งที่รัน, error ใน `log.html` / `report.html`, screenshot กรณี UI → `results/intentional-fail/` |
| 2. Analyze | ระบุจาก log ว่าเกิดจากจุดใดในระบบหรือในโค้ดทดสอบ | สรุป Root Cause |
| 3. Fix | แก้กลับให้ถูกต้องแล้วรันซ้ำ | ผล PASS → `results/capstone-fixed/` |

### 5.3 PR / CI Artifact

- **ถ้ามีสิทธิ์ GitHub + Actions runner:** สร้าง branch → push → เปิด PR → แนบผลรันและ artifact `robot-results` จาก `.github/workflows/robot.yml`
- **ถ้ายังไม่มีสิทธิ์/runner:** ระบุในรายงานว่ายังไม่ได้ประเมิน CI บน remote และแนบผลรัน local แทน

  ```powershell
  .\.venv\Scripts\python.exe -m robot --variable BROWSER:headlesschrome --outputdir results/ci-local tests
  ```

---

## 6. แผนสาธิต 10 นาที (Demo Script)

| นาที | สิ่งที่ทำ |
| :--- | :--- |
| 0–2 | อธิบายระบบ, Scope, Contract และจำนวนเคส |
| 2–4 | รันเคสเดียว แล้วเปิด `log.html` อธิบายขั้นตอน |
| 4–6 | รันตาม Tag (`boundary`, `smoke`) |
| 6–9 | ไล่โค้ด 4 ส่วน: Locator, Wait, Assertion, Test Data & Repeatability |
| 9–10 | สรุปผล 17/17, งานค้าง และหลักฐาน Intentional Fail |

### 6.1 รันเคสเดียว

```powershell
.\.venv\Scripts\python.exe -m robot -t "TC-UI-01 Minimum 1-Character Title Is Accepted" --outputdir results/demo-single tests/ui/tickets.robot
```

ผลที่ควรเห็น: `1 test, 1 passed, 0 failed` แล้วเปิด `results/demo-single/log.html`

### 6.2 รันตาม Tag

```powershell
.\.venv\Scripts\python.exe -m robot --include boundary --outputdir results/demo-tag tests
```

ควรได้ 4 tests: `Title Longer Than Limit Is Rejected`, `TC-UI-01`, `TC-UI-02`, `TC-UI-03`

```powershell
.\.venv\Scripts\python.exe -m robot --include smoke --outputdir results/demo-smoke tests
```

ควรได้ 5 tests: basics 1, login 1, UI tickets 1, API 2

### 6.3 สิ่งที่อธิบายใน `log.html`

- **Locator:** ทำไมใช้ `css:[data-testid="..."]` แทน XPath ที่ผูกกับโครงสร้าง DOM และชี้ว่า locator ถูกใช้ซ้ำผ่าน `resources/web.resource` (สถานะปัจจุบันยังไม่ได้แยกเป็น `resources/locators.resource` — ระบุเป็นงานปรับปรุง)
- **Wait:** ทำไมใช้ `Wait Until Element Is Visible` / `Wait Until Element Contains` / นับจำนวนแถว แทน `Sleep`
- **Assertion:** วิธีจับพฤติกรรมผิดพลาด — เทียบจำนวนแถวก่อน/หลัง, ตรวจ exact text ของแถวล่าสุด `#id · title · open`, ตรวจว่าไม่มี `token`, ตรวจ HTTP status + error body
- **Test Data & Repeatability:** วิธีสร้างข้อมูลให้รันซ้ำได้โดยไม่ล้างเซิร์ฟเวอร์ — `User Can Create A Ticket` ใช้ timestamp, เคส 1/80 ตัวใช้ `${before}` ร่วมกับ id ที่คาดและ `:last-child` และเหตุผลที่ไม่เก็บความลับจริงใน repo

---

## 7. Checklist เทียบเกณฑ์ประเมิน (Rubric 100 คะแนน — ผ่าน ≥ 80)

- [ ] **Test Design (25):** ครอบคลุม Happy / Negative / Boundary (1, 80, 81 ตัว, ช่องว่างล้วน, รหัสผิด, Token หลัง Logout) และระบุ Out of Scope ชัดเจน
- [ ] **Assertions (25):** ตรวจผลลัพธ์เชิงพฤติกรรมจริง และพิสูจน์ได้ว่าจับ Intentional Fail ได้
- [ ] **Repeatability (20):** รันซ้ำ 2 รอบติดกันโดยไม่ restart เซิร์ฟเวอร์แล้วผ่านทั้งหมด และไม่มี Fixed `Sleep`
- [ ] **Maintainability (15):** ชื่ออ่านรู้เรื่อง แยก `locators` / `resources` / `data` และ `README.md` รันตามได้จากเครื่องอื่น
- [ ] **Evidence / Handoff (15):** มีหลักฐาน Fail → วิเคราะห์ → Fix จาก `log.html`, ไม่มีข้อมูลลับใน repo และระบุสถานะ CI/PR ตามจริง

---

**เอกสารที่เกี่ยวข้อง:** `README.md`, `CAPSTONE-REPORT.md`
