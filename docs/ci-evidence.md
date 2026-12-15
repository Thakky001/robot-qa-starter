# CI Evidence — เทียบผล Local กับ Jenkins

เอกสารนี้ใช้เก็บหลักฐานว่ผลบน CI ตรงกับผลบนเครื่องตัวเอง ทั้งรอบเขียวและรอบแดง

## สภาพแวดล้อม

- Repository: `https://github.com/Thakky001/robot-qa-starter.git`
- Branch: `main`
- Jenkins job: `robot-qa-demo`
- OS: Windows
- Browser ที่ใช้เทียบ: `headlesschrome`

## ผลก่อนแก้ไข (baseline)

| Run | Browser | Total | Pass | Fail | หมายเหตุ |
|---|---|---:|---:|---:|---|
| CI build #6 | `edge` | 17 | 17 | 0 | เขียว แต่ไม่ได้ใช้ headlesschrome |
| CI build #4 | `chrome` | 17 | 16 | 1 | fail เพราะ `SessionNotCreatedException: chrome not reachable` |
| Local headless (re-run 2026-12-15) | `headlesschrome` | 17 | 17 | 0 | รันใน clone แยก |

ข้อสรุป baseline:

- รอบเขียวจำนวนผลตรงกัน (17/17)
- แต่ CI ยังไม่เคยรันด้วย `headlesschrome`
- รอบแดงของ CI เป็น browser crash ไม่ใช่ test assertion failure
- build #4 ยังพิสูจน์ได้ว่า pipeline เก็บ artifact ตอน fail (มี `results/ui/report.html`, `log.html`, `output.xml`, `server*.log`)

## หลักฐานหลังแก้ไข

> อัปเดตเลข build และ URL หลังรันจริงบน Jenkins

### Green run

- Commit: `2467b69` (ci: run UI tests headless and keep comparable reports)
- Local: `headlesschrome`, 17/17 passed (2026-12-15 11:25, commit `bc05e03`), report: `C:\qa-evidence\local-headless\report.html`
- CI: build `#<green-build>`, `headlesschrome`, 17/17 passed
- Artifact: `http://localhost:8080/job/robot-qa-demo/<green-build>/artifact/results/combined/report.html`
- Match: yes

### Red run (intentional assertion failure)

- Commit: `<red-commit-sha>`
- การแก้: เปลี่ยน expected ของ `TC-UI-03` จาก `Title must be 80 characters or fewer` เป็น `Title must be 80 characters or less`
- Local: `headlesschrome`, 16/17 passed, failed: `TC-UI-03 Over-Limit 81-Character Title Is Rejected`
- CI: build `#<red-build>`, `headlesschrome`, 16/17 passed, failed test เดียวกัน
- Artifact: `http://localhost:8080/job/robot-qa-demo/<red-build>/artifact/results/ui/report.html`
- Match: yes

### Revert run

- Commit: `<revert-commit-sha>`
- Local: `headlesschrome`, 17/17 passed
- CI: build `#<revert-build>`, `headlesschrome`, 17/17 passed
- Match: yes

## ลำดับการรันหลังแก้ไข

1. Jenkins → `Build with Parameters` → เลือก `BROWSER = headlesschrome`
2. ตรวจ console ว่ามี `-v BROWSER:headlesschrome` และ `COMBINED TOTAL: pass=17 fail=0 skip=0`
3. เก็บเลข build และ artifact ไว้ในช่อง `<green-build>`
4. ทำ red commit (แก้ expected ของ `TC-UI-03`) แล้ว build อีกครั้ง → ต้องได้ `pass=16 fail=1`
5. รัน local บน red commit เดียวกัน → ต้องได้ 16/17 fail เคสเดียวกัน
6. revert แล้ว build อีกครั้ง → กลับมา 17/17

## ตารางสรุป

| สถานะ | Local (headlesschrome) | CI (headlesschrome) | Match |
|---|---|---|---|
| Green commit | 17/17 | build #<green-build>: 17/17 | yes |
| Red commit | 16/17, fail TC-UI-03 | build #<red-build>: 16/17, fail TC-UI-03 | yes |
| หลัง revert | 17/17 | build #<revert-build>: 17/17 | yes |

## วิธีรัน local

```powershell
cd C:\qa\robot-qa-starter
.\.venv\Scripts\python.exe -m robot `
  --variable BROWSER:headlesschrome `
  --outputdir results\ci-local tests
```

เก็บ `report.html`, `log.html`, `output.xml` ไว้ที่ `C:\qa-evidence\local-headless\`
เพื่อไม่ให้ Jenkins ลบหลักฐานตอน stage Setup ทำงาน

## หมายเหตุ

- build #4 ใช้เป็นหลักฐานว่า pipeline เก็บผลตอน fail ได้ แต่ไม่ควรใช้เป็นหลักฐานรอบแดงของ test failure
- รอบแดงที่ใช้เทียบควรมาจาก assertion failure จริง และต้องรัน local บน commit เดียวกันด้วย
