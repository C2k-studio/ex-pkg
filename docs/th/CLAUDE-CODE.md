# Claude Code ใน exshell (ไม่ต้องใช้ proot)

Claude Code เป็นโปรแกรมของ Anthropic ใช้ใน exshell ได้ด้วยแพ็กเกจของ `ex` ต้องมีบัญชีหรือ API key ของ Anthropic เอง

## ติดตั้ง (ครั้งเดียว)
```
ex update                      # ต้องได้ jsh 0.16.2 และ ex 0.16.2 ขึ้นไป
ex install nodejs              # node และ npm
ex install bash                # Claude Code ต้องมี bash หรือ zsh (ใช้ jsh แทนไม่ได้)
mkdir -p $PREFIX/tmp
npm install -g @anthropic-ai/claude-code@2.1.112
```
ถ้าติดตั้ง `nodejs` ไว้ก่อน `ex` 0.16.2 ต้องติดตั้งใหม่: `ex update` หรือ `ex unstall nodejs` แล้ว `ex install nodejs`
(`ex` รุ่นเก่าตัดชื่อไฟล์ยาว ทำให้ npm ขึ้น `Cannot find module 'npm-bundled'`)

## ตั้งค่า
ใส่บรรทัดเหล่านี้ใน `~/.jshrc` (`nano ~/.jshrc`) แล้วพิมพ์ `ex restart`:
```
export TMPDIR=$PREFIX/tmp
export CLAUDE_CODE_TMPDIR=$PREFIX/tmp
export SHELL=$PREFIX/bin/bash
export CLAUDE_CODE_SHELL=$PREFIX/bin/bash
export DISABLE_AUTOUPDATER=1
```
| บรรทัด | ใช้ทำอะไร |
|---|---|
| `TMPDIR`, `CLAUDE_CODE_TMPDIR` | Android ไม่มี `/tmp` และ Claude Code อ่าน `CLAUDE_CODE_TMPDIR` ก่อน จึงไม่ต้องใช้ proot |
| `SHELL`, `CLAUDE_CODE_SHELL` | shell ที่ Claude Code ใช้รันคำสั่ง |
| `DISABLE_AUTOUPDATER` | รุ่นใหม่กว่านี้รันบน Android ไม่ได้ ถ้าอัปเดตเองจะพัง |

## เปิดใช้
```
claude
```
ครั้งแรกจะให้ล็อกอิน ส่วน `jsh` หา `node` ให้เอง (ไฟล์โปรแกรมขึ้นต้นด้วย `#!/usr/bin/env node`)

## ทำไมต้องรุ่น 2.1.112
ตั้งแต่ 2.1.113 Claude Code เป็นโปรแกรมที่สร้างเฉพาะระบบ และไม่มีของ Android
(ตัวติดตั้งแจ้งว่า `Native binaries for linux-arm64-android are not available`) รุ่น 2.1.112 เป็นรุ่นสุดท้ายที่เป็น JavaScript ล้วน จึงรันบน `node` ได้
ข้อเสียคือจะไม่ได้ของใหม่และการแก้บั๊กของรุ่นหลัง

## เมื่อมีปัญหา
| ข้อความ | วิธีแก้ |
|---|---|
| `claude: command not found` | `ex update` (ให้ได้ jsh 0.16.2) หรือ `node $PREFIX/lib/node_modules/@anthropic-ai/claude-code/cli.js` |
| `No suitable shell found` | `ex install bash` และใส่ 2 บรรทัดเรื่อง shell ข้างบน |
| ค้นหาไฟล์ไม่ได้ | `export USE_BUILTIN_RIPGREP=0` (ตัวที่มากับแพ็กเกจเป็นของ Linux ทั่วไป) แล้วต้องมี `rg` ของระบบ |
| `unable to get local issuer certificate` | `export SSL_CERT_FILE=$PREFIX/etc/tls/cert.pem` (ปกติ jsh ตั้งให้) |
| error เรื่อง `/tmp` | ตรวจ 2 บรรทัดเรื่องโฟลเดอร์ชั่วคราว: `echo $CLAUDE_CODE_TMPDIR` |

## ใช้ใน Termux
ตัวแปรเดียวกันใช้แทน proot ได้: `export CLAUDE_CODE_TMPDIR=$PREFIX/tmp`

## สิ่งที่ตรวจแล้ว (2026-12-01)
ตรวจแล้ว: npm ติดตั้ง 2.1.112 ได้ และ `claude --version` รันผ่าน `jsh`; แพ็กเกจ `bash` ติดตั้งและรันได้
**ยังไม่ได้ตรวจ:** การล็อกอินและใช้งานจริงในแอพ และการค้นหาไฟล์

---
ติดปัญหา: **jaomiwai@gmail.com** หรือ **xinhe1212@gmail.com** ([ควรส่งอะไร](ERRORS.md#แจ้งปัญหา))
