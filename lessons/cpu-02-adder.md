# CPU 02: สร้างตัวบวกจากเกต

CPU บวกเลขด้วยวงจรเล็ก ๆ ที่มีแค่ **AND, OR, XOR**

```
#import <stdlib>
using stdlib;

fnv main() {
    int a = 13;
    int b = 11;
    int result = 0;
    int carry = 0;
    for i in 0..8 {                        // บวกทีละบิตจากขวา เหมือนบวกเลขบนกระดาษ
        int x = (a >> i) & 1;
        int y = (b >> i) & 1;
        int sum = x xor y xor carry;
        carry = (x & y) | (carry & (x xor y));
        result = result | (sum << i);
        jout << "บิต " << i << ": " << x << " + " << y << " ได้ " << sum << " ทด " << carry << "\n";
    }
    jout << a << " + " << b << " = " << result << "\n";
}
```

## เข้าใจ
* `sum` คือผลของหลักนั้น `carry` คือตัวทด
* วงจรจริงทำ 64 หลักแบบนี้ในพริบตา

## ฝึก
1. เปลี่ยนเป็น 200 + 100 ทำไมได้ไม่ถึง 300 (คำตอบ: เก็บได้แค่ 8 บิต เรียกว่า overflow)
2. ทำตัวลบ: บวกกับ `(b xor 255) + 1`
