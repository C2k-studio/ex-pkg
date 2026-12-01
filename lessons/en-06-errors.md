# English 06: อ่านข้อความผิดพลาดของคอมไพเลอร์

รูปแบบ: `file:line:column: error: ข้อความ` แล้วมี `help:` บอกวิธีแก้

| ข้อความ | ความหมาย |
|---|---|
| unknown name 'x' | ไม่รู้จักชื่อ x (ยังไม่ได้ประกาศ หรือพิมพ์ผิด) |
| expected ';' | ตรงนี้ต้องมี ; |
| a variable name was expected | ตรงนี้ต้องเป็นชื่อตัวแปร |
| unknown function | ไม่มีฟังก์ชันชื่อนี้ |
| is declared but never used | ประกาศไว้แต่ไม่ได้ใช้ (warning ไม่ใช่ error) |
| did you mean 'a'? | คุณหมายถึง a หรือเปล่า |

**คำ:** expected (คาดว่าจะเจอ), declared (ประกาศ), unknown (ไม่รู้จัก), missing (ขาด)

**ฝึก:** ลบ `;` ออกหนึ่งตัวในโปรแกรมของคุณ อ่านข้อความ แปลเอง แล้วแก้
