# ส่งการ์ดทาง LINE (รูปที่แตะแล้วเปิดการ์ด)

หน้า `send.html` ส่งการ์ดจาก LINE ของคุณเอง แขกจะเห็นรูปหน้าปก แตะรูปหรือปุ่ม "เปิดการ์ดเชิญ" แล้วเปิดการ์ดของตัวเองทันที

ต้องตั้งค่า LIFF ครั้งเดียว ฟรี ใช้เวลาประมาณ 10 นาที

## 1. สร้าง LIFF app

1. เปิด https://developers.line.biz/console/ แล้วเข้าสู่ระบบด้วยบัญชี LINE ของคุณ
2. **Create a new provider** ตั้งชื่ออะไรก็ได้ เช่น `Earn & Arm`
3. ใน provider นั้น กด **Create a new channel** → เลือก **LINE Login**
   - Region: Thailand
   - Channel name: `Earn & Arm Wedding`
   - Channel description: `ส่งการ์ดเชิญงานแต่ง`
   - App types: เลือก **Web app**
   - Email: อีเมลของคุณ
   - อ่านแล้วติ๊กยอมรับเงื่อนไข → **Create**
4. เปิดแท็บ **LIFF** → **Add**
   - LIFF app name: `ส่งการ์ดเชิญ`
   - Size: **Full**
   - Endpoint URL: `https://tanawat09.github.io/arm2027/send.html`
   - Scopes: ติ๊ก **profile** (และ openid ถ้ามี)
   - Bot link feature: **Off**
   - Scan QR: ปิด
   - กด **Add**
5. ในหน้า LIFF เดิม เปิดสวิตช์ **shareTargetPicker** ให้เป็น On
6. คัดลอก **LIFF ID** (หน้าตาแบบ `1234567890-AbCdEfGh`) ส่งให้ผู้ดูแลเว็บ หรือใส่เองใน `dist/line-config.js`

LIFF ID ไม่ใช่รหัสลับ ส่งในแชทได้ ไม่ต้องส่ง Channel secret

ช่องที่ยังเป็นสถานะ Developing ใช้ส่งได้เฉพาะบัญชีผู้ดูแลช่อง (คือคุณ) ซึ่งพอสำหรับการส่งการ์ด ถ้าอยากให้คนอื่นช่วยส่งด้วย ให้กด Publish ช่อง

## 2. ส่งการ์ด

- หน้าแอดมิน → แท็บ "ส่งให้แขก" → พิมพ์ชื่อแขก → กดปุ่มสีเขียว **ส่ง LINE** ข้างชื่อ
- หรือเปิด `https://liff.line.me/<LIFF ID>` ในมือถือ แล้วพิมพ์ชื่อแขกเอง
- กด "เลือกเพื่อนหรือกลุ่ม แล้วส่ง" → เลือกแชท → ส่ง

ส่งจากมือถือที่มีแอป LINE จะง่ายที่สุด ถ้าเปิดบนคอมพิวเตอร์ LINE จะให้เข้าสู่ระบบในเบราว์เซอร์ก่อน

รูปที่ส่งคือ `dist/assets/earn-arm-line-card.jpg` สร้างจาก `share/make-cover-gif.swift` (ไฟล์ปลายทาง .jpg จะได้ภาพนิ่ง)

## ค่าที่สร้างแล้ว (9 ธันวาคม 2569)

- Provider: Earn & Arm
- Channel: Earn & Arm Wedding (LINE Login, Channel ID 2013079509, สถานะ Published ตั้งแต่ 10 ธันวาคม 2569 · ย้อนกลับเป็น Developing ไม่ได้)
- LIFF app: ส่งการ์ดเชิญ · LIFF ID `2013079509-PW1IEwXT` · https://liff.line.me/2013079509-PW1IEwXT
- shareTargetPicker: เปิดแล้ว
