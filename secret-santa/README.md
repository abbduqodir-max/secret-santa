# Secret Santa — Qish mo‘jizasi

O‘zbekcha, mobilga mos, qor animatsiyasi va Qorbobo tasviri bilan Secret Santa veb-sayti. Frontend: bitta HTML (CSS/JS ichida). Backend: Supabase PostgreSQL RPC. Build/npm kerak emas.

## 1. Demo (internetsiz ham)
`site/index.html` faylini brauzerda oching. Demo faqat shu brauzerda saqlanadi. Xona yarating, kodni saqlang, tashkilotchi kalitini nusxalang, chiqib boshqa ismlar bilan qo‘shiling. Har safar ishtirokchi kalitini saqlang. Tashkilotchi kaliti bilan qayta kiring, qur'a tashlang; ishtirokchi kalitlari bilan natijalarni tekshiring. Demo ma’lumotlari jonli rejimga ko‘chmaydi.

## 2. Haqiqiy o‘yin uchun Supabase (majburiy)
1. https://supabase.com/dashboard sahifasiga kiring, yangi loyiha oching (ushbu sayt uchun alohida loyiha tavsiya qilinadi).
2. Dashboard → SQL Editor → New query. ZIP ichidagi `supabase.sql` faylini ochib, butun matnini SQL Editor oynasiga ko‘chiring va Run tugmasini bosing.
3. Loyihaning Connect yoki Settings → API Keys bo‘limidan **Project URL** va **Publishable key** (`sb_publishable_...`) ni nusxalang. Eski `anon` public JWT ham ishlatilishi mumkin.
4. `site/index.html` ni matn muharririda (VS Code, Notepad va hokazo) oching. Quyidagi ikki qatorni toping va qiymatlarni joylashtiring:
   ```js
   const SUPABASE_URL = 'https://YOUR-PROJECT.supabase.co';
   const SUPABASE_PUBLIC_KEY = 'sb_publishable_YOUR_KEY';
   ```
   Hech qachon `service_role`, `sb_secret_...` yoki bazaning parolini HTML ichiga yozmang.
5. Saqlang. Saytning yuqori qismida «Jonli o‘yin» belgisi paydo bo‘ladi. Bu konfiguratsiya borligini bildiradi; xona yaratib ulanishni tekshiring.

## 3. Deploy
**Netlify (eng oddiy):** https://app.netlify.com/drop → `site` papkasini yuklang. Sayt manzilini oling.
**Vercel:** https://vercel.com/drop → `site` papkasini yoki uning ichidagi `index.html` ni yuklang. Agar Git orqali ishlatsangiz, `site` papkasini repo ildiziga joylang, Framework Preset: Other, build command yo‘q, output directory: `.`.
Faqat `site` papkasini deploy qiling. SQL faylini joylashtirish shart emas, u faqat Supabase SQL Editor uchun.

## 4. Guruh bilan ishlash
- Tashkilotchi xona ochadi, budjet (so‘m) va sovg‘a kunini belgilaydi. O‘zi ham ishtirokchi bo‘lishi mumkin.
- «Taklif havolasi»ni nusxalab Telegram guruhiga jo‘natadi. Har kim o‘z telefonida ism-familiya va xohishlarini kiritadi.
- Har kim o‘z maxfiy kirish kalitini alohida saqlashi kerak. Bu parol vazifasini bajaradi, boshqaga yuborilmaydi. Taklif kodi esa umumiy.
- Kamida 3 kishi bo‘lgach, tashkilotchi qur’a tashlaydi. Ro‘yxat muzlatiladi; qayta qur’a tashlash yo‘q. Har kim faqat o‘z sovg‘a oluvchisini va uning wishlistini ko‘radi. Tashkilotchi ham umumiy juftliklarni sayt orqali ko‘ra olmaydi.
- Boshqa qurilmadan kirish: «Maxfiy kalit orqali kirish» → oldin saqlangan kalit.
- Ro‘yxat 5 soniyada yangilanadi; qo‘lda yangilash ham mumkin.

## 5. Chegaralar va xavfsizlik
- Bazada maxfiy jadval, RLS, serverda atomik qur'a, UUID maxfiy kalitlari ishlatiladi. Supabase loyihasining egasi/DB administratori bazani ko‘ra oladi; bu uchidan-uchiga shifrlash emas.
- Ushbu yechim kichik ishonchli guruh uchun (maks. 100 kishi). Taklif havolasi bor shaxs kirishi mumkin; email/telefon orqali identifikatsiya va anti-spam/CAPTCHA yo‘q. Ismni noyob kiriting, tashkilotchi noma’lum odamlarni qur'adan oldin olib tashlasin.
- Maxfiy kalitlar yo‘qolsa, avtomatik tiklash yo‘q. Tashkilotchi o‘z ishtirokchi va admin kalitini alohida saqlaydi. Qur'adan keyin odamni qo‘shish/o‘chirish mumkin emas.
- Jonli Supabase loyihasi sizniki bo‘lishi kerak. Ishlatishdan oldin test xona yaratib, bir nechta mustaqil qurilma yoki private tabda sinang.
- Google Fonts ishlamasa tizim shriftlari ishlaydi. Boshqa tashqi JS kutubxonalar talab qilinmaydi.

Rasmiy hujjatlar: https://supabase.com/docs/guides/database/functions ; https://supabase.com/docs/guides/getting-started/api-keys ; https://docs.netlify.com/deploy/create-deploys/ ; https://vercel.com/drop
