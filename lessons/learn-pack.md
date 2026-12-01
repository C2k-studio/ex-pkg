# ชุดเรียน: วาด pixel, อนิเมชัน, ตรรกะเกม, ภาษาอังกฤษ

รวบรวมวันที่ 2026-12-01 (เพิ่มเติมรอบ 2) ลิงก์ได้จากการค้นเว็บ (ยังไม่ได้เปิดอ่านครบทุกหน้า) ส่วนใหญ่เป็นภาษาอังกฤษ ใช้ฝึกอังกฤษไปด้วย

## วิธีใช้ (วันละ 45–60 นาที)
| นาที | ทำอะไร |
|---|---|
| 10 | อังกฤษ: ดู/ฟัง 1 คลิปสั้น จดคำใหม่ 5 คำ |
| 20 | วาด: ทำแบบฝึก 1 ข้อ |
| 20 | โค้ด: 1 บทใน lessons พิมพ์เอง ทายผลก่อนรัน |
| 5 | จดว่าวันนี้ติดอะไร |

---

## 1. พื้นฐานการวาด pixel
- [Lospec: Where to Start](https://lospec.com/pixel-art-where-to-start) จุดเริ่มต้น
- [Lospec: คลังบทเรียน](https://lospec.com/pixel-art-tutorials/tags/dithering) ค้นตามหัวข้อ (ลิงก์นี้คือหัวข้อ dithering)
- [Derek Yu: Pixel Art Tutorial](https://derekyu.com/makegames/pixelart.html) วาดออร์คทีละขั้น
- [Saint11: บทเรียนภาพสั้น](https://saint11.art/blog/pixel-art-tutorials/) ผู้ทำภาพเกม Celeste
- [Saint11: ร่างด้วยกลุ่มพิกเซล](https://saint11.art/pixel_art_articles/article2/) · [แสงเงา](https://saint11.art/pixel_art_articles/article4/) · [ขอบนุ่มและ banding](https://saint11.art/pixel_art_articles/article5/)
- [Clip Studio: สอนวาด pixel art (ไทย)](https://www.clipstudio.net/drawing-tips/archives/172954)
- YouTube: [AdamCYounis, Pixel Art Class](https://www.youtube.com/playlist?list=PLLdxW--S_0h4dlWUpl-TzBp-ulqK3NiM_) · [Brandon James Greer](https://www.youtube.com/@BJGpixel)

## 2. สีและการไล่สี (color ramp)
**หลักจำ:** ไล่สีไม่ใช่แค่ใส่ขาวหรือดำ ให้ "เลื่อนเฉดสี" ด้วย: ส่วนสว่างอุ่นขึ้น (เข้าหาเหลือง) ส่วนเงาเย็นลง (เข้าหาน้ำเงิน) แล้วเชื่อตาตัวเอง

ตัวอย่างหญ้า 4 ระดับ (R G B): เงาลึก 40 72 72 · เงา 64 112 64 · กลาง 104 160 64 · สว่าง 176 200 80

- [Slynyrd: Color Palettes](https://www.slynyrd.com/blog/2018/1/10/pixelblog-1-color-palettes)
- [How to start making pixel art #6 (สี)](https://medium.com/pixel-grimoire/how-to-start-making-pixel-art-6-a74f562a4056)
- [GameDev.net: Color Palettes](https://www.gamedev.net/articles/visual-arts/color-palettes-r4964/)
- [เครื่องสร้าง ramp](https://ziva.sh/tools/pixel-art-palette-generator)

**ฝึก:** ใบไม้ 1 ใบ ด้วย 4 สีข้างบน แสงจากซ้ายบน แล้ววาดซ้ำตอนเย็นโดยเปลี่ยนแค่สี

## 3. อนิเมชันและการเคลื่อนไหวสมจริง
**หลักการ 12 ข้อ** (เรียนก่อน สำคัญสุด: squash & stretch, anticipation, slow in/slow out, arcs, timing)
- [Alan Becker: เพลย์ลิสต์อนิเมชัน](https://www.youtube.com/playlist?list=PLG3XcoZIAPdrCX6cNm0bdt2j_dkV1NHkC)
- [คลิปรวม 12 หลักการ](https://www.youtube.com/watch?v=uDqjIdI4bF4)

**การเดินและวิ่ง**
- [Slynyrd: Human Walk Cycle](https://www.slynyrd.com/blog/2024/5/24/pixelblog-50-human-walk-cycle) เริ่มจากหุ่นแยกสีแต่ละส่วน
- [Slynyrd: Motion Cycles](https://slynyrd.com/blog/2020/1/23/pixelblog-25-motion-cycles) · [Intro to Animation](https://slynyrd.com/blog/2018/8/19/pixelblog-8-intro-to-animation)
- [Saint11: อนิเมชันแรก (ลูกบอลเด้ง, กระสอบแป้งเดิน)](https://saint11.art/pixel_art_articles/article3/)
- [Run cycle ใน pixel art](https://medium.com/@thomaspalef/how-to-make-a-run-cycle-in-pixel-art-e72fb9c0b812)
- [Walk cycle ทีละเฟรม](https://itch.io/blog/526535/pixel-art-walk-cycle-animation)

**ตรรกะการเดิน 4 เฟรม**
| เฟรม | ขา | ตัว |
|---|---|---|
| 1 contact | กางสุด เท้าซ้ายหน้า | ต่ำ |
| 2 passing | ชิดกัน ขาขวายกผ่าน | สูงขึ้น 1 px |
| 3 contact | กางสุด เท้าขวาหน้า | ต่ำ |
| 4 passing | ชิดกัน ขาซ้ายยกผ่าน | สูงขึ้น 1 px |

แขนแกว่งสวนกับขา · เท้าที่แตะพื้นต้องไม่ลื่น: ระยะที่ตัวเลื่อนต่อเฟรมต้องเท่ากับระยะที่เท้าถอยในภาพ

**ฝึกตามลำดับ:** ลูกบอลเด้ง → ยืนหายใจ 2 เฟรม → เดิน 4 เฟรม → วิ่ง → ฟันจอบ (ง้าง, ฟัน, ค้าง, คืน)

## 4. ตรรกะของเกม
- [Game Programming Patterns: สารบัญ](https://gameprogrammingpatterns.com/contents.html) หนังสืออ่านฟรี เริ่มที่ [Game Loop](https://gameprogrammingpatterns.com/game-loop.html) แล้ว [Update Method](https://gameprogrammingpatterns.com/update-method.html)
- [Red Blob Games: A* หาทางเดิน](https://www.redblobgames.com/pathfinding/a-star/introduction.html) กดเล่นได้ (ของเรามี lib `astar`)
- [สูตรฟิสิกส์ platformer](https://medium.com/@brazmogu/physics-for-game-dev-a-platformer-physics-cheatsheet-f34b09064558)
- [Raz's Jump: ออกแบบการกระโดด](https://www.doublefine.com/news/devin-article-raz-jump)

**กระโดดให้รู้สึกดี** กำหนดความสูง H และเวลาขึ้นถึงยอด t แล้วคำนวณ:
แรงโน้มถ่วง `g = 2H / (t*t)` · ความเร็วเริ่ม `v = 2H / t`
ขาลงใช้ g มากขึ้นเล็กน้อย และถ้าปล่อยปุ่มเร็วให้ตัดความเร็วขึ้น (กระโดดเตี้ย)

## 5. ภาษาอังกฤษ
- [VOA: Let's Learn English](https://learningenglish.voanews.com/p/5373.html) ระดับเริ่มต้น พูดช้า มีข้อความและเสียง
- BBC Learning English (ค้นชื่อนี้) สำเนียงอังกฤษ มีคำศัพท์และการออกเสียง
- YouTube (ค้นชื่อช่อง): Easy English (บทสนทนาจริง), Learn English with Tom (คำใช้บ่อย)

**วิธีจำ:** วันละ 5 คำจากสิ่งที่ทำในเกม แต่งประโยคสั้น เช่น The farmer plants a seed.
บทของเรา: `lessons/en-01-words.md`, `lessons/en-02-actions.md`

## 6. เครื่องมือวาดและทำอนิเมชัน
| เครื่องมือ | ใช้บน | จุดเด่น |
|---|---|---|
| [Pixel Studio](https://play.google.com/store/apps/details?id=com.PixelStudio) | Android | มีเฟรมและ onion skin (เห็นเฟรมก่อนหน้า) ส่งออก GIF/PNG มีรุ่นเสียเงิน |
| [Piskel](https://piskelapp.com) | เบราว์เซอร์ | ฟรี โอเพนซอร์ส ง่าย ส่งออก GIF และ sprite sheet |
| LibreSprite (ค้นชื่อนี้) | คอมพิวเตอร์ | ฟรี คล้าย Aseprite |
| `imgj` ของเรา | exshell | เตรียมภาพให้เกม: ตัดพื้นหลัง ย่อขนาด ตัดชิ้น |

## 7. กระเบื้องฉาก (tileset)
- [Slynyrd: Side View Tiles](https://www.slynyrd.com/blog/2020/5/21/pixelblog-28-side-view-tiles) ตรงกับเกมมุมข้าง
- [Slynyrd: กระเบื้องต่อไร้รอย (มุมบน)](https://www.slynyrd.com/blog/2023/3/26/pixelblog-43-top-down-tiles-part-2)
- [NESdev: วาดพื้นดิน ขอบ มุม กลาง](https://nesdev.org/wiki/Drawing_terrain)
**ฝึก:** กระเบื้องดิน 16x16 ที่ลายต่อกันได้ แล้วเพิ่มชิ้นขอบบนมีหญ้า

## 8. น้ำ ไฟ ควัน และเอฟเฟกต์
- [Slynyrd: น้ำเคลื่อนไหว](https://www.slynyrd.com/blog/2018/10/12/pixelblog-10-water-in-motion) ใช้คลื่น sine เป็นฐาน
- [Kenney: วาดอนุภาค (particle)](https://www.kenney.nl/learn/drawing-particle-effect-sprites)
- [ตัวอย่างไฟและควันไว้ศึกษา](https://opengameart.org/content/fire-smoke-animations)

## 9. ท่าทางของตัวละคร
- [Slynyrd: สารบัญทุกบท](https://slynyrd.com/pixelblog-catalogue)
- [ต่อยและเตะ](https://www.slynyrd.com/blog/2024/11/25/pixelblog-53-punches-and-kicks) ใช้เป็นแนวของการฟันจอบ ฟันขวาน
- [วิ่งและกระโดด มุมข้าง](https://www.slynyrd.com/blog/2026/1/26/side-view-run-n-gun)

## 10. ความลึก แสง และบรรยากาศ
**หลักจำ:** ชั้นไกลเลื่อนช้า สีจางและอมฟ้า ชั้นใกล้เลื่อนเร็ว สีเข้มชัด
- [บันทึกการทำความลึกในโลก pixel 2 มิติ](https://jesseeisenbart.itch.io/return-alpha/devlog/384936/return-devlog-02-creating-visual-depth-in-a-2d-pixel-world)
- [แสง 2 มิติสร้างอารมณ์](https://unity.com/en/how-to/use-2d-lights-unity-set-mood) (ใช้ Unity แต่แนวคิดใช้ได้ทุกที่)
- [แสงบนภาพ pixel ด้วย normal map](https://www.codeandweb.com/spriteilluminator/tutorials/how-to-create-dynamically-lit-2d-scenes-for-unity) (`imgj` สร้าง normal map ได้)

## 11. ระบบเกม
- ชนกำแพงและพื้น: [คู่มือทำ platformer](https://www.gamedev.net/tutorials/programming/general-and-gameplay-programming/the-guide-to-implementing-2d-platformers-r2936/) · [บทเรียน Defold](https://defold.com/tutorials/platformer)
- พืชโต: [ระบบปลูกพืช (Unity)](https://gamedevacademy.org/unity-farm-crop-tutorial/) · [บันทึกการโตของพืชเป็นระยะ](https://currygeygey.itch.io/waned-blesses/devlog/181715/devlog-week-5-crop-growth)

**พืชโตคิดแบบนี้:** เก็บ `วันที่ปลูก`, `วันที่รดน้ำล่าสุด`, `ระยะ` ทุกเช้าตรวจ: รดแล้วจึงได้แต้มโต ครบแต้มก็เลื่อนระยะ

**กิจวัตรชาวบ้าน (จากความรู้ของผม ยังไม่ได้ค้นแหล่ง):** ตารางเวลา → ที่หมาย → เดินด้วย `astar` → ทำท่า เช่น 06:00 ตื่น, 07:00 ไปนา, 12:00 กินข้าว, 18:00 กลับบ้าน

## 12. ข้อมูลอ้างอิงฉากจีนปลายศตวรรษที่ 19
- [ภาพถ่ายจีน ค.ศ. 1870–1880](https://rarehistoricalphotos.com/rare-view-chinas-last-dynasty-1870-1880/)
- [คอลเลกชัน Loewentheil (CNN)](https://amp.cnn.com/cnn/style/article/china-photos-19th-century-loewentheil-collection) มีภาพชนบทและสถาปัตยกรรม
- [Getty: รายชื่อหนังสือและภาพตามหัวข้อ](https://www.getty.edu/research/tools/guides_bibliographies/photography_china/themes.html) มีหัวข้อเครื่องแต่งกาย บ้าน ชีวิตประจำวัน (หลายเล่มเป็นภาพ 1880s ถึง 1949 ตรวจปีก่อนใช้)
**เลือกภูมิภาคก่อน** แล้วค่อยเก็บภาพ: เหนือกับใต้ต่างกันทั้งบ้าน เสื้อผ้า และพืช

## 13. ของฟรีไว้ศึกษา (ภาพและเสียง)
- [Kenney: Platformer Pixel edition](https://opengameart.org/content/platformer-art-pixel-edition) สัญญาอนุญาต CC0
- [เสียงบรรยากาศสวน](https://opengameart.org/content/park-ambiences) CC0
- freesound.org (ค้น rain village, birds) **ตรวจสัญญาอนุญาตทุกไฟล์**
- เกมของคุณควรเป็นงานที่คุณทำเอง ของฟรีใช้ศึกษาหรือเป็นตัวแทนชั่วคราว

## 14. คนทำเกมคนเดียว
- [Eric Barone: "ผมยังเป็นมือสมัครเล่น" (PC Gamer)](https://www.pcgamer.com/games/life-sim/im-a-total-amateur-says-stardew-valley-creator-and-developer-of-one-of-the-most-iconic-farming-sims-of-the-21st-century)
- [NPR: เส้นทางของ Stardew Valley](https://www.npr.org/2025/01/24/g-s1-44510/the-legacy-and-future-of-the-farming-game-stardew-valley)
ตามบทสัมภาษณ์: ตอนเริ่มแทบไม่เคยวาด pixel มาก่อน ฝึกจากงานเล็ก ๆ และทำเองทั้งโค้ด ภาพ เพลง ใช้เวลาราว 4 ปี

## 15. เรียนเพิ่ม: โค้ด อังกฤษ การวาดพื้นฐาน
- [CS50 (Harvard) ฟรี](https://cs50.harvard.edu/x/) พื้นฐานวิทยาการคอมพิวเตอร์ ภาษาอังกฤษ ไม่พบคำบรรยายไทยจากการค้น
- [Oxford 3000](https://www.oxfordlearnersdictionaries.com/about/wordlists/oxford3000-5000) คำสำคัญ 3,000 คำ ระดับ A1–B2 เริ่ม A1 วันละ 5 คำ
- แอปบัตรคำแบบเว้นระยะ เช่น Anki (ทบทวนคำที่ใกล้ลืม)
- drawabox.com ฝึกเส้น กล่อง วงรี มุมมอง (จากความรู้ของผม ยังไม่ได้ตรวจจากการค้น)

## แผน 8 สัปดาห์
| สัปดาห์ | วาด / ขยับ | โค้ด (lessons) |
|---|---|---|
| 1 | รูปทรง 16x16, 4 สี | code-01, art-01 |
| 2 | สีและแสง | code-02, art-02 |
| 3 | ลูกบอลเด้ง, ยืนหายใจ | code-03, art-03 |
| 4 | เดิน 4 เฟรม | game-01, game-02 |
| 5 | ต้นพืช 4 ระยะโต | game-03 |
| 6 | กระเบื้องต่อกันไร้รอย | game-04 |
| 7 | ตัวละคร 32x32 | เซฟเกม (lib `savedata`) |
| 8 | ฉากเล็ก 1 ฉาก ครบทุกอย่าง | รวมเป็นเกมเดิน เก็บของ ปลูกผัก |

กฎ: ทำของเล็กให้เสร็จก่อนของใหญ่ · คัดลอกงานคนอื่นได้เพื่อฝึกเท่านั้น ไม่ใส่ในเกมของตัวเอง
