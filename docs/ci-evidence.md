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

### Green run

- Commit: `eb58954` (latest `main`; Jenkinsfile change อยู่ใน `2467b69`)
- Local: `headlesschrome`, 17/17 passed (2026-12-15 11:25), report: `C:\qa-evidence\local-headless\report.html`
- CI: build **#7**, `headlesschrome`, 17/17 passed
- Console: `COMBINED TOTAL: pass=17 fail=0 skip=0`
- Artifact: `http://localhost:8080/job/robot-qa-demo/7/artifact/results/combined/report.html`
- Combined XML: `http://localhost:8080/job/robot-qa-demo/7/artifact/results/combined/output.xml`
- Match: yes

### Red run (intentional assertion failure)

- Commit: `41c3084`
- การแก้: เปลี่ยน expected ของ `TC-UI-03` จาก `Title must be 80 characters or fewer` เป็น `Title must be 80 characters or less`
- Local: `headlesschrome`, 16/17 passed (2026-12-15 11:28), failed: `TC-UI-03 Over-Limit 81-Character Title Is Rejected`
- Local report: `C:\qa-evidence\local-red\report.html`
- CI: build **#8**, `headlesschrome`, 16/17 passed, failed test เดียวกัน
- Console: `COMBINED TOTAL: pass=16 fail=1 skip=0`
- Failed test: `Api & Basics & Ui.Ui.Tickets.TC-UI-03 Over-Limit 81-Character Title Is Rejected`
- Artifact: `http://localhost:8080/job/robot-qa-demo/8/artifact/results/ui/report.html`
- Combined XML: `http://localhost:8080/job/robot-qa-demo/8/artifact/results/combined/output.xml`
- Match: yes

### Revert run

- Commit: `3b8c0c7`
- Local: `headlesschrome`, 17/17 passed (2026-12-15 11:31), report: `C:\qa-evidence\local-headless\report.html`
- CI: build **#9**, `headlesschrome`, 17/17 passed
- Console: `COMBINED TOTAL: pass=17 fail=0 skip=0`
- Artifact: `http://localhost:8080/job/robot-qa-demo/9/artifact/results/combined/report.html`
- Combined XML: `http://localhost:8080/job/robot-qa-demo/9/artifact/results/combined/output.xml`
- Match: yes

## ลำดับที่รันจริง

1. แก้ Jenkinsfile ให้ default เป็น `headlesschrome` + `rebot --output` + summary script
2. build **#7** → เขียว 17/17, local headless 17/17
3. แก้ expected ของ `TC-UI-03` เป็น `less` (commit `41c3084`)
4. รัน local → 16/17, build **#8** → แดง 16/17 fail `TC-UI-03` และ artifact ครบ
5. revert กลับเป็น `fewer` (commit `3b8c0c7`)
6. รัน local → 17/17, build **#9** → เขียว 17/17

## ตารางสรุป

| สถานะ | Local (headlesschrome) | CI (headlesschrome) | Match |
|---|---|---|---|
| Green run | 17/17 (11:25) | build #7: 17/17 | yes |
| Red run | 16/17, fail TC-UI-03 (11:28) | build #8: 16/17, fail TC-UI-03 | yes |
| หลัง revert | 17/17 (11:31) | build #9: 17/17 | yes |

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
