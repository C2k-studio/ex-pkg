# Language 01: คอมพิวเตอร์อ่านโค้ดยังไง (ตัดคำ)

ขั้นแรกของคอมไพเลอร์คือแบ่งตัวหนังสือเป็น **token** (คำ ตัวเลข เครื่องหมาย)

```
#import <stdlib>
using stdlib;

bool is_digit(char c) { return c >= '0' && c <= '9'; }
bool is_letter(char c) { return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_'; }

fnv main() {
    String src = "gold = 12 + seed * 3;";
    int i = 0;
    while i < src.len {
        char c = src[i];
        if c == ' ' { i += 1; continue; }
        String word = "";
        if is_digit(c) {
            while i < src.len && is_digit(src[i]) { word.push(src[i]); i += 1; }
            jout << "number " << word << "\n";
        } else if is_letter(c) {
            while i < src.len && is_letter(src[i]) { word.push(src[i]); i += 1; }
            jout << "name   " << word << "\n";
        } else {
            word.push(c);
            i += 1;
            jout << "sign   " << word << "\n";
        }
    }
}
```

## เข้าใจ
ขั้นต่อไป: จัด token เป็นโครงสร้าง (`12 + (seed * 3)`) แล้วสร้างคำสั่งเครื่อง
คอมไพเลอร์ของเราทำสิ่งเดียวกันใน `Jcmp/jcmp/jc_lex.j`

## ฝึก
1. ให้อ่าน `==` เป็นเครื่องหมายเดียว
2. ให้ชื่อมีตัวเลขได้ เช่น `crop2`
