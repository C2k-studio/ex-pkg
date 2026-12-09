# ข้อความผิดพลาดและวิธีแก้

อย่างแรก: `ex update` แล้ว `ex restart` (หรือปิดแอปเปิดใหม่) หลายปัญหาแก้แล้วในรุ่นใหม่ · [English](../ERRORS.md)

| ข้อความที่เห็น | สาเหตุ | วิธีแก้ |
|---|---|---|
| `jsh: ชื่อ: command not found` | ยังไม่ได้ติดตั้งเครื่องมือ | กด Tab รับคำแนะนำ หรือ `ex install ชื่อ` |
| `jsh: claude: command not found` | `jsh` เก่ากว่า 0.16.2 หรือ (ก่อน 0.16.3) `node` หรือตัวโปรแกรมหาย | `ex update` แล้ว `ex restart` จากนั้นอ่านข้อความใหม่ |
| `jsh: ชื่อ: it needs node, which cannot be started here` | ยังไม่มี nodejs (หลังติดตั้งแอพใหม่) | `ex install nodejs` |
| `jsh: ชื่อ: ... is a link to a file that is not there` | โปรแกรมถูกลบแต่ลิงก์ยังอยู่ | ติดตั้งใหม่ (Claude Code: `npm install -g @anthropic-ai/claude-code@2.1.112`) |
| `sh: .../usr/bin/claude: No such file or directory` (จาก `npm exec`) | `npm exec` ใช้ `sh` ของระบบ ซึ่งเปิดสคริปต์แบบนี้ไม่ได้ | พิมพ์ `claude` ตรง ๆ |
| `Cannot find module 'npm-bundled'` | `ex` เก่ากว่า 0.16.2 แตกไฟล์ nodejs ผิด | `ex update` ถ้ายังเป็น: `ex unstall nodejs` แล้ว `ex install nodejs` |
| `ascode: Claude Code is not part of ascode` | ตัด `claudecode` และ `ascode login` ออกแล้ว (ascode 0.7.0) | พิมพ์ `claude` ตรง ๆ ส่วนใน ascode เลือกตัวอื่น: `ascode setup` |
| `No suitable shell found` (Claude Code) | Claude Code ต้องมี bash หรือ zsh | `ex install bash` แล้วตั้งค่าตาม [CLAUDE-CODE.md](CLAUDE-CODE.md) |
| `the library of jcmp was not found` | ชื่อเก่า ตอนนี้คอมไพเลอร์ชื่อ `jexcmp` | `ex update` แล้ว `ex install jexcmp` |
| `curl: inaccessible or not found` ตอน `jexcmp -update` | คอมไพเลอร์รุ่นเก่า | `ex update jexcmp` |
| `library not found` ตอนคอมไพล์ | ยังไม่ได้ดาวน์โหลดไลบรารี | `jex install ชื่อ` (`jex list` ดูรายชื่อ) |
| `a new String cannot be made on the right of && or \|\|` | กฎของคอมไพเลอร์ | เก็บค่าใส่ตัวแปรก่อน |
| `permission denied` กับโปรแกรมใน `u:/` | ที่เก็บไฟล์รวมของ Android รันโปรแกรมไม่ได้ | คัดลอกไป `f:/` แล้วรันที่นั่น |
| `this file is not a program that this phone can run` | โปรแกรมของระบบอื่น | หารุ่น ARM64 หรือรันใน `simucli` |
| `Cannot bind netlink socket` | Android ไม่ให้ใช้ | ใช้ `ip addr` |
| Claude Code: จอกระพริบ (แดง) และเลื่อนเร็ว ๆ ตอนเลื่อนจอหรือแป้นพิมพ์ขึ้น | โปรแกรมวาดบทสนทนาใหม่ทั้งหมด และจอแสดงภาพตอนที่ยังวาดไม่เสร็จ | `ex app update` (0.1.111 ขึ้นไป) ใส่ `export TERM_PROGRAM=contour` ใน `~/.jshrc` แล้ว `ex restart` ถ้ายังเป็นให้พิมพ์ `/tui fullscreen` ใน Claude Code |
| อื่น ๆ | | `ex doctor` แล้วแจ้งมา |

## แจ้งปัญหา
ส่งอีเมลมาที่ **jaomiwai@gmail.com** หรือ **xinhe1212@gmail.com** พร้อม:
1. คำสั่งที่พิมพ์ และข้อความทั้งหมดที่ขึ้น (คัดลอกข้อความ หรือรูปหน้าจอ)
2. ผลของ `ex doctor` และ `ex --version`
3. รุ่นมือถือ และรุ่น Android

**ห้ามส่ง** รหัสผ่าน API key รหัสล็อกอิน หรือ token (ตรวจข้อความที่คัดลอกก่อนส่งเสมอ)
