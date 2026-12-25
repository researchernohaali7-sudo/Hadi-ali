# أثَر | عالم اللغة العربية

موقع تفاعلي بمناسبة اليوم العالمي للغة العربية — إعداد الطالب **هادي علي هادي علي** (الثاني المتوسط – الشعبة ٣).

- واجهة: HTML5 + CSS3 + JavaScript (بدون مكتبات خارجية، والخطوط مستضافة محليًا)
- خادم: Cloudflare Pages Functions (مجلد `functions/`)
- قاعدة بيانات: Cloudflare D1 (جدار «بصمة حرف» + اقتراحات الزوار)

## هيكل المشروع

```
public/            ← يُنشر كما هو (index.html، css، js، fonts، admin.html)
functions/api/     ← واجهة API: messages / like / stats / suggestions / admin/*
functions/_lib/    ← أدوات التحقق والحماية
schema.sql         ← جداول D1 + ٨ رسائل تجريبية (موسومة «مثال»)
wrangler.toml      ← إعدادات Pages وربط قاعدة البيانات
```

## النشر على Cloudflare Pages (الطريقة الموصى بها)

تحتاج: حساب Cloudflare مجاني، وNode.js 18 أو أحدث على حاسوبك.

```bash
# 1) داخل مجلد المشروع
npm install
npx wrangler login

# 2) أنشئ قاعدة البيانات، وانسخ database_id الذي يظهر في النتيجة
npx wrangler d1 create athar-db
#    ثم ضعه في wrangler.toml مكان 0000-0000-...

# 3) أنشئ الجداول والرسائل التجريبية في القاعدة الحقيقية
npx wrangler d1 execute athar-db --remote --file=./schema.sql

# 4) أنشئ المشروع وانشره
npx wrangler pages project create athar --production-branch=main
npx wrangler pages deploy public --project-name=athar

# 5) رمز لوحة المراجعة (سري — يُحفظ في Cloudflare فقط، لا في الكود)
npx wrangler pages secret put ADMIN_TOKEN --project-name=athar
#    اكتب نصًا عشوائيًا طويلًا (١٢ حرفًا على الأقل)
npx wrangler pages secret put HASH_SALT --project-name=athar   # اختياري
```

بعد الخطوة ٤ سيعمل الموقع على `https://athar.pages.dev` (أو اسم قريب منه إن كان محجوزًا).
إن غيّرتَ شيئًا لاحقًا كرّر أمر `pages deploy` فقط.

### بديل: النشر عبر لوحة Cloudflare + GitHub

1. ارفع المشروع إلى مستودع GitHub (الملف `.gitignore` يمنع رفع الملفات السرية).
2. Workers & Pages ← Create ← Pages ← Connect to Git ← اختر المستودع.
3. Build command: اتركه فارغًا · Build output directory: `public`.
4. نفّذ الخطوتين ٢ و٣ أعلاه (إنشاء القاعدة وتنفيذ `schema.sql`) من الطرفية، أو من لوحة D1 ← Console بلصق محتوى `schema.sql`.
5. تأكد أن `database_id` في `wrangler.toml` صحيح (الربط يُقرأ منه)، أو أضفه يدويًا من Settings ← Bindings ← D1 database باسم المتغير `DB`.
6. Settings ← Variables and Secrets ← أضف السر `ADMIN_TOKEN`.

## ربط الدومين الخاص

1. من مشروع Pages: **Custom domains ← Set up a custom domain** واكتب الدومين (مثل `athar-arabic.com` أو `www.athar-arabic.com`).
2. إن كان الدومين على Cloudflare DNS تُضاف السجلات تلقائيًا.
3. إن كان عند مسجّل آخر: للنطاق الفرعي `www` أضف سجل **CNAME** يشير إلى `athar.pages.dev`. أما الدومين الأساسي (بدون www) فيتطلب نقل الـ Nameservers إلى Cloudflare.
4. انتظر دقائق حتى تصبح الحالة **Active** ويصدر شهادة HTTPS تلقائيًا.

## لوحة المراجعة

افتح `https://دومينك/admin.html` وأدخل `ADMIN_TOKEN`:
- **الرسائل:** إخفاء أو نشر أو حذف أي رسالة (مفيد لحذف الرسائل التجريبية لاحقًا أيضًا).
- **الاقتراحات:** اعتماد أو رفض اقتراحات الزوار. المعتمدة فقط تظهر في الموقع.

لجعل **كل رسالة جديدة** تنتظر موافقتك قبل ظهورها: فكّ التعليق عن `[vars] MODERATE_MESSAGES = "true"` في `wrangler.toml` ثم أعد النشر.

## الحماية المدمجة

التحقق من الأطوال (الاسم ٢–٤٠، العنوان ٢–٨٠، الرسالة ١٠–٦٠٠) والتصنيف واللون · إزالة وسوم HTML · منع الروابط والتكرار المفرط والرسائل المكررة · فخ الروبوتات (حقل مخفي + زمن كتابة) · حدّ ٣ رسائل كل ١٠ دقائق و١٢ يوميًا لكل زائر (يُخزَّن بصمةً مجزّأة لا عنوان IP) · إعجاب واحد لكل زائر · رفض الطلبات القادمة من مواقع أخرى · عرض النصوص كنص خالص (لا HTML) · ترويسات أمان وCSP في `public/_headers` · لا مفاتيح سرية في الواجهة.

## التشغيل المحلي للتجربة

```bash
npm install
cp .dev.vars.example .dev.vars        # عدّل الرمز
npm run db:local
npm run dev                           # http://localhost:8788
```

## ملاحظات

- إن فُتحت الصفحة بدون قاعدة بيانات تظهر رسائل تجريبية محلية مع تنبيه واضح، ولا يظهر عدّاد الرسائل.
- مصدر الاقتباسات مذكور تحت كل اقتباس؛ وما نُسب بالتداول وُسم بـ«يُنسب إلى». يُستحسن مراجعتها مع معلّم اللغة العربية قبل التسليم.
- الخطوط: Tajawal وAmiri وReem Kufi وAref Ruqaa وNoto Naskh/Nastaliq (رخصة OFL).
