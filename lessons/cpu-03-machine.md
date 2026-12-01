# CPU 03: เครื่องจำลอง CPU ของคุณเอง

CPU วนทำ: **อ่านคำสั่ง → ถอดความ → ทำ → คำสั่งถัดไป**

```
#import <stdlib>
using stdlib;

#define LOAD 1
#define ADD 2
#define SUB 3
#define JNZ 4
#define PRINT 5
#define HALT 0

fnv main() {
    // โปรแกรม: นับถอยหลังจาก 3  แต่ละคำสั่งเป็นเลข 3 ตัว: ทำอะไร, register, ค่า
    int[] code = arr(32);
    code.push(LOAD);  code.push(0); code.push(3);     // r0 = 3
    code.push(PRINT); code.push(0); code.push(0);     // พิมพ์ r0
    code.push(SUB);   code.push(0); code.push(1);     // r0 = r0 - 1
    code.push(JNZ);   code.push(0); code.push(3);     // ถ้า r0 ยังไม่เป็น 0 กระโดดไปช่องที่ 3 ของ code คือคำสั่ง PRINT
    code.push(HALT);  code.push(0); code.push(0);

    int[] r = arr(4);
    for i in 0..4 { r.push(0); }
    int pc = 0;                                       // program counter: ทำถึงไหนแล้ว
    while true {
        int op = code[pc];
        int reg = code[pc + 1];
        int val = code[pc + 2];
        pc += 3;
        if op == HALT { break; }
        if op == LOAD { r[reg] = val; }
        if op == ADD { r[reg] += val; }
        if op == SUB { r[reg] -= val; }
        if op == PRINT { jout << "r" << reg << " = " << r[reg] << "\n"; }
        if op == JNZ { if r[reg] != 0 { pc = val; } }
    }
    jout << "จบ\n";
}
```

## เข้าใจ
* `r` คือ **register** ช่องเก็บค่าในตัว CPU
* `pc` บอกคำสั่งถัดไป การกระโดด (`JNZ`) คือการเปลี่ยน `pc` ลูปและ `if` ของทุกภาษาเกิดจากสิ่งนี้

## ฝึก
1. นับจาก 5
2. เพิ่มคำสั่ง `MUL`
3. เขียนโปรแกรมบวก 1 ถึง 5 ด้วยคำสั่งของคุณ
