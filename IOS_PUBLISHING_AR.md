# نشر تطبيق شابكين على App Store

## وش اللي جاهز
- مشروع Flutter كامل، وحذف الحساب موجود داخل التطبيق (شرط من Apple).
- `setup.sh` صار يجهّز iOS: اسم التطبيق «شابكين»، إعلان التشفير (حتى ما يسألك Apple كل مرة)، والتطبيق iPhone فقط (ما تحتاج لقطات iPad).
- Workflow جديد على GitHub: `.github/workflows/build-ios.yml` يبني التطبيق على ماك سحابي ويرفعه مباشرة إلى TestFlight. **ما تحتاج جهاز ماك.**
- ملاحظة: الـ workflow ما جرّبته فعلياً (ما عندي ماك ولا حساب Apple)، فإذا طلع فيه خطأ أرسل لي سجل الـ Actions وأصلحه.

## وش اللي لازم تسويه أنت (ما أقدر أسويه عنك)

### 1) حساب Apple Developer
- https://developer.apple.com/programs/ — 99$ سنوياً.
- الأفضل **حساب شركة (Organization)** عشان يظهر اسم الشركة كناشر. يحتاج رقم D-U-N-S وقد ياخذ أياماً. الحساب الفردي أسرع لكن يظهر اسمك الشخصي.

### 2) إنشاء التطبيق في App Store Connect
- https://appstoreconnect.apple.com → Apps → ➕ New App
- Platform: iOS · Name: شابكين (أو Shabekin) · Primary language: Arabic
- Bundle ID: `net.shabekin.app` (سجّله أولاً من Certificates, Identifiers & Profiles → Identifiers). **ما ينغيّر بعد النشر.**
- SKU: أي نص مثل `shabekin-ios`

### 3) مفتاح API
App Store Connect → Users and Access → Integrations → App Store Connect API → Team Keys → Generate
- الصلاحية: **Admin** (أو App Manager على الأقل)
- حمّل ملف `AuthKey_XXXX.p8` (يتحمّل مرة وحدة فقط!) وانسخ Key ID وIssuer ID من نفس الصفحة.

### 4) أسرار GitHub
في الـ repo: Settings → Secrets and variables → Actions → New repository secret

| الاسم | القيمة |
|---|---|
| `APPLE_TEAM_ID` | Team ID (10 خانات) من developer.apple.com → Membership details |
| `ASC_KEY_ID` | Key ID من الخطوة 3 |
| `ASC_ISSUER_ID` | Issuer ID من الخطوة 3 |
| `ASC_KEY_P8` | كل محتوى ملف .p8 بما فيه سطري BEGIN/END |

### 5) ارفع أول نسخة
Actions → **Build iOS and upload to TestFlight** → Run workflow. ياخذ 10–20 دقيقة.
بعدها تظهر النسخة في App Store Connect → TestFlight (بعد معالجة Apple لها، غالباً 10–30 دقيقة).
كل تشغيل يرفع رقم build تلقائياً، ورقم النسخة (1.0.0) من `pubspec.yaml`.

### 6) جرّب على جوالك
نزّل تطبيق TestFlight على الآيفون، أضف نفسك Internal Tester، وجرّب: تسجيل → طلب → عرض → قبول → حذف الحساب.

### 7) صفحة التطبيق (قبل الإرسال للمراجعة)
- **لقطات الشاشة:** iPhone 6.9" (1320×2868) — 3 إلى 10 لقطات. (التطبيق iPhone فقط.)
- **الوصف، الكلمات المفتاحية، الفئة (Business أو Travel/Navigation)، العمر.**
- **Privacy Policy URL:** رابط سياسة الخصوصية العامة من الموقع (Settings → Privacy في ووردبرس).
- **Support URL:** رابط الموقع أو صفحة تواصل.
- **App Privacy (تسميات الخصوصية):** البيانات اللي يجمعها التطبيق وتربط بالمستخدم: الاسم، البريد، رقم الهاتف، ملفات (السجل التجاري/الرخصة)، ومعرّفات الحساب. الاستخدام: وظائف التطبيق فقط. ما فيه تتبع إعلاني (No tracking).
- **Export compliance:** تم الرد عليه تلقائياً (لا تشفير مخصص).
- **App Review Information:** لازم تحط حسابين شغالين (عميل + مزوّد خدمة **معتمد** من لوحة ووردبرس)، وهذا نص جاهز:

```
The app is a transport & logistics marketplace (Oman/GCC). Customers post requests, approved providers send offers.
Customer account:  email: ____  password: ____
Provider account (already approved): email: ____  password: ____
Account deletion: Account tab → Delete account.
No in-app purchases; payment is arranged directly between the parties outside the app.
```

### 8) الإرسال
اختر الـ build في صفحة النسخة → **Add for Review** → Submit. المراجعة عادةً 1–3 أيام.

## أشياء تسبب رفض عادةً — راجعها قبل الإرسال
1. حسابات المراجعة ما تشتغل أو المزوّد غير معتمد. اختبرها قبل الإرسال.
2. رابط سياسة الخصوصية ما يفتح أو غير موجود.
3. لقطات شاشة فيها محتوى ما يطابق التطبيق الفعلي.
4. الموقع (`shabekin.net`) واقف أو API محجوب بإضافة أمان — المراجع لازم يشوف بيانات حقيقية.
5. الخدمات والعملة: الباكند الحالي يعرض الأسعار بالريال العماني (ر.ع.)، وهذا ما يحتاج أي تعديل بالتطبيق.

## إذا فشل الـ workflow
- `No profiles for 'net.shabekin.app'` أو مشكلة شهادات: تأكد أن الـ Bundle ID مسجّل وأن صلاحية المفتاح Admin.
- `Invalid API key`: تأكد أن `ASC_KEY_P8` منسوخ كاملاً بدون تعديل.
- لو ما نفع: أسهل بديل بدون كود هو **Codemagic** (يربط GitHub + نفس مفتاح API ويدير التوقيع تلقائياً)، أو ماك فيه Xcode مع الأمر `flutter build ipa`.

## ملاحظات
- النسخ القادمة: غيّر `version:` في `pubspec.yaml` (مثلاً 1.0.1+1) ثم شغّل الـ workflow.
- تأكد أن إضافة ووردبرس المنشورة على الموقع هي النسخة الأخيرة (1.14.x) لأن ملف PUBLISHING.md القديم يذكر 1.5.0.

## بديل Codemagic (مستخدم)
الملف `codemagic.yaml` في جذر المشروع جاهز. اسم تكامل مفتاح Apple في Codemagic لازم يكون **Shabekin** بالضبط.
