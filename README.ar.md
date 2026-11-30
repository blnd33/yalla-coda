<div dir="rtl">

# يلا كودا (Yalla Coda)

[English](README.md) · **العربية**

لعبة لودو بسيطة لأجهزة Android و iOS (مبنية بـ Flutter)، مع خادم خلفي بلغة PHP وقاعدة بيانات
MySQL، ولوحة تحكم إدارية مباشرة. للعبة يلا كودا اسمها وألوانها وشعارها وشخصياتها ورسوماتها
الخاصة، والشيء الوحيد المأخوذ من اللودو هو قواعد اللعب العامة (الملكية العامة).

---

## 🚀 للمختبِرين: ضغطة مزدوجة واحدة (Windows)

لا تحتاج Flutter ولا Android ولا أي أدوات برمجة. توجد نسخة جاهزة من اللعبة في مجلد `play/`.

1. ثبّت **XAMPP** من <https://www.apachefriends.org/> (اترك المجلد الافتراضي `C:\xampp`).
2. حمّل المشروع: في GitHub اضغط الزر الأخضر **Code** ← **Download ZIP**، ثم فُك الضغط.
   (أو `git clone https://github.com/blnd33/yalla-coda.git`.)
3. اضغط مرتين على **`START-TEST.bat`** داخل مجلد المشروع.
4. افتح **[TEST-REPORT.ar.md](TEST-REPORT.ar.md)** (بالإنجليزية:
   [TEST-REPORT.md](TEST-REPORT.md))، نفّذ الاختبارات، اكتب النتائج وأرسل الملف.

`START-TEST.bat` يقوم بكل شيء عنك:

* يجد XAMPP ويشغّل **MySQL** إذا لم يكن يعمل؛
* ينشئ قاعدة البيانات `yalla_coda` (آمن لتشغيله مرة أخرى: اللاعبون الموجودون يبقون)؛
* يشغّل الخادم في نافذة اسمها **"Yalla Coda server"** (اتركها مفتوحة؛ أغلقها للإيقاف)؛
* يفتح اللعبة على <http://127.0.0.1:8090/play/> ولوحة التحكم على
  <http://127.0.0.1:8090/backend/admin/> (المستخدم **`admin`**، كلمة المرور **`admin123`**).

إذا حدثت مشكلة يعرض سطراً أحمر **[X]** يشرح ما يجب فعله. الحالات الشائعة:

| الرسالة | ماذا تفعل |
|---|---|
| يقول Windows **"Windows protected your PC"** أو يسأل إن كنت تريد تشغيل الملف | هذا طبيعي لملف من ZIP محمّل. اضغط **More info ← Run anyway** (أو **Run**). |
| `XAMPP was not found` | ثبّت XAMPP. إذا لم يكن في `C:\` أو `D:\` أو `E:\xampp`، افتح `START-TEST.bat` في Notepad وضع مجلد XAMPP في السطر `set "XAMPP="`. |
| `MySQL did not start` | افتح XAMPP Control Panel، اضغط **Start** بجانب MySQL، ثم شغّل `START-TEST.bat` مجدداً. |
| `Could not create the database` | مستخدم MySQL ‏`root` لديه كلمة مرور. ضعها في `backend\config\db.php` (`DB_PASS`) واستورد `backend\schema.sql` من phpMyAdmin. |
| صفحة اللعبة تبقى فارغة | استخدم إصداراً حديثاً من Chrome أو Edge، وتأكد أن نافذة "Yalla Coda server" ما زالت مفتوحة. |

---

## 🛠 للمطوّرين: التشغيل من الكود في المتصفح (Windows)

استخدم هذا عندما تعدّل كود Flutter. يشغّل اللعبة عبر Flutter بدلاً من النسخة الجاهزة في
`play/`. يستغرق حوالي 10 دقائق في المرة الأولى.

### 1. ثبّت هذه الأدوات مرة واحدة

| الأداة | ملاحظات |
|---|---|
| [XAMPP](https://www.apachefriends.org/) | نستخدم منه **MySQL** و **PHP** فقط. |
| [Flutter](https://docs.flutter.dev/get-started/install/windows) **3.47 أو أحدث** | تحقق بالأمر `flutter --version`. الإصدارات الأقدم تفشل برسالة `material_ui not found`. |
| [Git](https://git-scm.com/) | لتحميل المشروع. |
| Google Chrome أو Microsoft Edge | تعمل اللعبة داخله. |

### 2. حمّل المشروع

</div>

```powershell
git clone https://github.com/blnd33/yalla-coda.git
cd yalla-coda
```

<div dir="rtl">

### 3. أنشئ قاعدة البيانات

افتح **XAMPP Control Panel** واضغط **Start** بجانب **MySQL**. ثم داخل مجلد `yalla-coda`:

</div>

```powershell
cmd /c "C:\xampp\mysql\bin\mysql.exe -u root < backend\schema.sql"
```

<div dir="rtl">

هذا ينشئ قاعدة البيانات `yalla_coda` وحساب المشرف الافتراضي. (يمكنك بدلاً من ذلك استيراد
`backend\schema.sql` من phpMyAdmin؛ انظر القسم 2.)

### 4. شغّل الخادم (اترك هذه النافذة مفتوحة)

داخل مجلد `yalla-coda`:

</div>

```powershell
C:\xampp\php\php.exe -S 127.0.0.1:8090 -t .
```

<div dir="rtl">

للتحقق: افتح <http://127.0.0.1:8090/backend/api/profile.php>. يجب أن ترى
`{"ok":false,"error":"Missing auth token"}`. هذا يعني أن PHP وقاعدة البيانات يعملان.

### 5. شغّل اللعبة (في نافذة ثانية)

</div>

```powershell
cd yalla-coda\flutter_app
```

```powershell
flutter pub get
```

```powershell
flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8090/backend
```

<div dir="rtl">

يفتح Chrome وفيه اللعبة. أول تشغيل يستغرق دقيقة أو دقيقتين. تعرض شاشة الدخول في الأسفل
`Server: http://127.0.0.1:8090/backend`. استخدم `-d edge` لمتصفح Edge.

### 6. افتح لوحة التحكم

<http://127.0.0.1:8090/backend/admin/>. سجّل الدخول بـ **`admin` / `admin123`**.

### 7. ماذا تختبر

استخدم قائمة الاختبارات في [TEST-REPORT.ar.md](TEST-REPORT.ar.md). للإيقاف، اضغط
**Ctrl+C** في النافذتين.

> خادم PHP المدمج أعلاه للاختبار المحلي فقط. فهو يتجاهل ملفات `.htaccess`، فلا تجعله متاحاً
> على أي شبكة. لإعداد Apache الكامل وللهواتف، انظر الأقسام التالية.

### تحديث النسخة الجاهزة في `play/`

مجلد `play/` هو نسخة release مبنية من `flutter_app`. بعد تعديل كود Flutter، أعد بناءها حتى
يحصل المختبِرون على النسخة الجديدة (نفّذ داخل `flutter_app` في PowerShell):

</div>

```powershell
flutter build web --release --base-href /play/ --no-web-resources-cdn --no-source-maps --dart-define=API_BASE_URL=http://127.0.0.1:8090/backend
```

<div dir="rtl">

ثم استبدل محتويات `play/` بمحتويات `flutter_app\build\web`، مع حذف ملفات `*.symbols`،
و `flutter.js.map`، و `.last_build_id`، وملفات `canvaskit\skwasm*` و `canvaskit\wimp*`
و `canvaskit\webparagraph` غير المستخدمة، ثم اعمل commit.

---

## هيكل المشروع

</div>

```
yalla-coda/
├── START-TEST.bat           اضغط مرتين للاختبار (يحتاج XAMPP فقط)
├── TEST-REPORT.md           قائمة الاختبارات للتعبئة (بالعربية: TEST-REPORT.ar.md)
├── play/                    نسخة ويب جاهزة من اللعبة (لا تحتاج Flutter)
├── backend/                 → انسخه إلى C:\xampp\htdocs\yalla-coda\backend
│   ├── schema.sql           → استورده في phpMyAdmin (ينشئ قاعدة البيانات yalla_coda)
│   ├── config/
│   │   ├── db.php           اتصال PDO، دوال JSON، منحنى المستويات، الحدود
│   │   ├── cors.php         CORS مفتوح + طلبات OPTIONS (لواجهة اللعبة فقط)
│   │   └── auth.php         دوال رمز الدخول (Bearer token)
│   ├── api/                 واجهة اللعبة (JSON)
│   │   ├── register.php     POST username, email?, password
│   │   ├── login.php        POST username (أو email), password
│   │   ├── profile.php      GET  (Bearer token) – مباشرة من قاعدة البيانات
│   │   ├── game_result.php  POST won, stake (Bearer token)
│   │   └── avatar.php       POST avatar (Bearer token) – اختيار الشخصية
│   └── admin/               لوحة التحكم الإدارية
│       ├── index.php        تسجيل الدخول (جلسة)
│       ├── dashboard.php    جدول اللاعبين المباشر، يتحدّث كل 3 ثوانٍ
│       ├── users.php        GET  ?q= بحث          (JSON)
│       ├── update_user.php  POST id, field, value (JSON)
│       ├── grant.php        POST id, currency, amount (JSON، عملية ذرّية)
│       ├── log.php          GET  آخر إجراءات المشرف (JSON)
│       └── logout.php
└── flutter_app/             مشروع Flutter (Android + iOS + الويب)
    ├── assets/fonts/        خط Fredoka (رخصة SIL Open Font License، ملف OFL.txt)
    ├── web/                 غلاف الويب، لتشغيل اللعبة في المتصفح أيضاً
    └── lib/
        ├── config.dart              ← هنا عنوان الخادم (API base URL)
        ├── theme.dart               الألوان، الخطوط، انتقالات الصفحات
        ├── characters/              فريق كودا (مرسومون بالكود، بدون صور)
        │   ├── crew.dart            الأسماء، الألوان، العبارات
        │   ├── character_painter.dart
        │   └── character_view.dart  ويدجت الرمش / التمايل / الاحتفال
        ├── services/api_service.dart
        ├── services/payment_service.dart  (دوال TODO فارغة فقط)
        ├── game/ludo_game.dart      قواعد اللودو (مع اختبارات وحدة)
        ├── game/board_geometry.dart
        ├── widgets/                 اللوحة، النرد ثلاثي الأبعاد، الأزرار، الخلفية، المؤثرات
        └── screens/                 المقدمة، الدخول، التسجيل، الرئيسية، الفريق، اللودو، المتجر
```

<div dir="rtl">

---

## 1. المتطلبات

| الأداة | الإصدار |
|---|---|
| XAMPP (Apache + MySQL/MariaDB + PHP) | PHP **8.0 أو أحدث** (إصدار PHP 8.2 الحالي في XAMPP مناسب) |
| Flutter | **3.47 أو أحدث** (تم البناء والاختبار على 3.50.1 stable) |
| Android Studio (المحاكي/SDK) و/أو Xcode (لـ iOS، على macOS فقط) | الإصدار الحالي |
| JDK (لبناء Android) | **17 أو أحدث** (يأتي مع Android Studio) |
| مساحة فارغة على القرص | حوالي **10 GB** لبناء Android مع المحاكي (انظر أدناه) |

> **لماذا Flutter 3.47 أو أحدث؟** نقلت إصدارات Flutter الحديثة عناصر Material إلى حزمة
> `material_ui`، وأصبح `package:flutter/material.dart` قديماً (deprecated)، لذلك يستورد
> التطبيق `package:material_ui/material_ui.dart`. على إصدار أقدم من Flutter، احذف سطر
> `material_ui` من `pubspec.yaml` واستبدل كل
> `import 'package:material_ui/material_ui.dart';` بـ
> `import 'package:flutter/material.dart';`.

> **Android: ما الذي يحمّله أول بناء.** أول `flutter run` أو `flutter build apk` يحمّل
> Gradle، وإضافة Android Gradle، و**Android SDK Build-Tools 36.0.0**، و**Android NDK
> 28.2.13676358** (حوالي 3 GB إجمالاً). ويحتاج محاكي Android 36 أيضاً إلى حوالي **7.3 GB**
> فارغة على القرص الذي يحتوي مجلد AVD. ثبّت **أدوات سطر الأوامر** الخاصة بـ SDK
> (Android Studio ← SDK Manager ← SDK Tools) حتى تُثبَّت هذه التحميلات تلقائياً، وشغّل
> `flutter doctor --android-licenses` مرة واحدة.

---

## 2. قاعدة البيانات: استيراد `schema.sql`

1. شغّل **Apache** و **MySQL** من لوحة تحكم XAMPP.
2. افتح <http://localhost/phpmyadmin>.
3. اضغط تبويب **Import**، اختر `backend/schema.sql`، ثم اضغط **Go**.
   ينشئ الملف قاعدة البيانات `yalla_coda`، والجداول `users` و `admins` و `admin_log`،
   وحساب المشرف الافتراضي.

إعدادات الاتصال بقاعدة البيانات موجودة في `backend/config/db.php`، وهي تستخدم إعدادات XAMPP
الافتراضية: المضيف `127.0.0.1`، المستخدم `root`، وكلمة مرور فارغة.

---

## 3. الخادم الخلفي: ضعه داخل `htdocs`

انسخ مجلد **`backend`** بحيث يصبح المسار:

</div>

```
C:\xampp\htdocs\yalla-coda\backend\api\login.php
C:\xampp\htdocs\yalla-coda\backend\admin\index.php
...
```

<div dir="rtl">

اختبار سريع في المتصفح: يجب أن يُرجع <http://localhost/yalla-coda/backend/api/profile.php>
النص `{"ok":false,"error":"Missing auth token"}`. هذا الرد يعني أن PHP وقاعدة البيانات يعملان.

---

## 4. لوحة التحكم الإدارية

* الرابط: **<http://localhost/yalla-coda/backend/admin/>**
* الدخول الافتراضي: **`admin` / `admin123`**. غيّرها قبل أن تصبح اللوحة متاحة من أي شبكة
  (انظر "تغيير كلمة مرور المشرف" أدناه).

تعرض اللوحة كل اللاعبين وتتحدّث كل 3 ثوانٍ، فيظهر أي تسجيل جديد فوراً. كل صف فيه هذه الأدوات:

| العمود | الأدوات |
|---|---|
| اللاعب | اختيار الشخصية (إيموجي + اسم الشخصية)، ✎ إعادة تسمية، المعرّف، اسم الشخصية والبريد |
| العملات | حقل قابل للتعديل + **Set** (قيمة مطلقة)، **+10k**، **+1M**، **MAX** (999,999,999) |
| الجواهر | حقل قابل للتعديل + **Set**، **+500**، **+100k**، **MAX** |
| المستوى / XP | مستوى قابل للتعديل + **Set**، تقدّم نقاط الخبرة |
| الانتصارات | فوز / لعب، نسبة الفوز |
| الحالة | **Ban** (حظر) / **Unban** (رفع الحظر) |

* أثناء الكتابة في حقل، لا يغيّر التحديث التلقائي ذلك الحقل. الحقول المعدّلة وغير المحفوظة
  يظهر حولها إطار أصفر. اضغط **Enter** للحفظ أو **Esc** للتراجع.
* كل تغيير يُسجَّل في `admin_log` ويظهر في لوحة **Recent admin activity** (آخر نشاطات المشرف).
* كل نقاط لوحة التحكم تتطلب جلسة المشرف. وطلبات POST تحتاج أيضاً رمز CSRF، وترسله اللوحة
  تلقائياً.

**كيف تصل التغييرات إلى اللعبة:** يستدعي التطبيق `profile.php` كل 3 ثوانٍ، وهذه النقطة تقرأ
من قاعدة البيانات مباشرة. أي منحة أو تغيير مستوى أو حظر من اللوحة يظهر في التطبيق خلال 3 ثوانٍ
تقريباً مع إشعار صغير. اللاعب المحظور تظهر له بطاقة "Account suspended" (الحساب موقوف) ولا
يستطيع بدء مباريات أو تسجيل الدخول مجدداً.

### تغيير كلمة مرور المشرف

</div>

```bash
C:\xampp\php\php.exe -r "echo password_hash('YourNewStrongPassword', PASSWORD_DEFAULT);"
```

<div dir="rtl">

انسخ الناتج (الـ hash). في phpMyAdmin افتح `yalla_coda` ← `admins` ← عدّل صف `admin`
والصق الناتج في `password_hash`.

---

## 5. تطبيق Flutter: توجيهه إلى الخادم

العنوان موجود في **`flutter_app/lib/config.dart`**:

</div>

```dart
static const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2/yalla-coda/backend',
);
```

<div dir="rtl">

| أين يعمل التطبيق | العنوان الأساسي |
|---|---|
| محاكي Android | `http://10.0.2.2/yalla-coda/backend` (الافتراضي؛ `10.0.2.2` = جهاز الكمبيوتر) |
| محاكي iOS | `http://localhost/yalla-coda/backend` |
| هاتف حقيقي | `http://<PC-LAN-IP>/yalla-coda/backend`، مثلاً `http://192.168.1.50/yalla-coda/backend` |

لهاتف حقيقي:
* اعرف عنوان IP للكمبيوتر بالأمر `ipconfig` (حقل IPv4 Address لمحوّل Wi-Fi أو Ethernet).
* يجب أن يكون الهاتف على نفس شبكة Wi-Fi.
* يجب أن يسمح جدار حماية Windows لـ **Apache HTTP Server (httpd.exe)** على الشبكات *الخاصة*.

يمكنك تغيير العنوان بدون تعديل الكود:

</div>

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.50/yalla-coda/backend
```

<div dir="rtl">

الاتصال عبر `http://` العادي مسموح أثناء التطوير: الخيار `usesCleartextTraffic` مفعّل في
ملف Android manifest، ويوجد استثناء App Transport Security في `Info.plist` الخاص بـ iOS.
احذف الاثنين واستخدم HTTPS قبل نشر التطبيق.

### التشغيل

</div>

```bash
cd flutter_app
```

```bash
flutter pub get
```

```bash
flutter run
```

<div dir="rtl">

تشغيل اختبارات القواعد:

</div>

```bash
flutter test
```

<div dir="rtl">

### التشغيل في المتصفح

مجلد `web/` موجود، لذلك تعمل اللعبة أيضاً في Chrome أو Edge بدون محاكي. مع إعداد Apache من
القسم 3، المتصفح يعمل على جهازك، لذا استخدم `localhost`:

</div>

```bash
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost/yalla-coda/backend
```

<div dir="rtl">

إذا كنت تستخدم خادم PHP المدمج من **البدء السريع**، فالعنوان هو
`http://127.0.0.1:8090/backend` في المتصفح، و `http://10.0.2.2:8090/backend` في محاكي Android.

---

## 6. الشكل والإحساس

**التصميم.** الألوان خلفية داكنة بطابع "ليلة الحلوى" مع أربعة ألوان فرق زاهية: الأزرق المائي،
البنفسجي، المرجاني، والأصفر المشمس. النصوص بخط **Fredoka** الدائري الموجود في `assets/fonts`.
الأزرار "ألعاب" ثلاثية الأبعاد تنضغط عند اللمس، وزر PLAY الرئيسي عليه لمعة متحركة. اللوحات زجاج
مُعتّم. وخلف كل شاشة نرد ونجوم وقطع تطفو ببطء.

**فريق كودا.** ثماني شخصيات أصلية، مرسومة بالكود فلا توجد ملفات صور، وتبقى حادة بأي حجم.

| المفتاح | الاسم | العبارة |
|---|---|---|
| fox | **Zippy** | مخالب سريعة، ورميات أسرع. |
| owl | **Prof. Hoot** | حسب كل حركة مسبقاً. |
| cat | **Mochi** | تهبط دائماً على المربعات الآمنة. |
| panda | **Bamboo** | هادئ، لطيف، لا يُهزم. |
| lion | **Sol** | يحكم اللوحة بزئيره (وتاج صغير). |
| frog | **Hopper** | يقفز ستة مربعات في قفزة واحدة. |
| robot | **Bolt** | يحسب الرمية المثالية. |
| alien | **Zorp** | جاء من أجل النرد، وبقي من أجل العملات. |

ترمش الشخصيات وتتلفّت وتتمايل وهي في وضع الانتظار. تقفز فرحاً عند الفوز أو عند الحصول على منحة،
وتعبس عند الخسارة. تختار شخصيتك عند التسجيل، ويمكنك تغييرها في أي وقت من **Crew** في الشاشة
الرئيسية. المفاتيح هي نفس قيم `avatar` التي يستخدمها الخادم ولوحة التحكم. على اللوحة، قطع كل
لاعب هي شخصيته ملوّنة بلون فريقه. والخصوم الآليون من الفريق أيضاً (Bolt، Prof. Hoot،
Sol، ...)، ولا يكونون أبداً نفس شخصيتك.

**الحركات**
* **المقدمة:** تهبط الشخصيات على المسرح واحدة تلو الأخرى بارتداد، يدور الشعار فوق أشعة شمس
  دوّارة، يظهر العنوان ويمتلئ شريط التحميل. ثم يحتفل الجميع ويظهر التطبيق تدريجياً. تستغرق
  حوالي 3.5 ثانية؛ المس الشاشة للتخطي.
* **الشاشات:** تنزلق العناصر واحداً تلو الآخر، تتلاشى الصفحات وتتكبّر عند الانتقال، وتعدّ أرقام
  العملات والجواهر ونقاط الخبرة تصاعدياً عند تغيّرها.
* **اللوحة:** تقفز القطع مربعاً مربعاً بقوس. القطعة المأكولة تطير إلى البيت مع "بوف". القطع
  القابلة للتحريك ترتد مع حلقة نابضة. النرد يتدحرج ثم يستقر بارتداد.
* **نهاية المباراة:** شاشة فوز مع قصاصات ملونة وشخصيتك تحتفل، أو شاشة "So close!" (كدت تفوز!)
  مع الفائز يحتفل.

---

## 7. اللعبة

* تلعب ضد 1 إلى 3 لاعبين آليين على نفس الجهاز. قبل كل مباراة تختار عدد اللاعبين (2–4)، وعدد
  القطع لكل لاعب (2–4)، ورهان العملات.
* القواعد: ارمِ 6 للخروج من الساحة. رمية 6، أو أكل قطعة، أو إدخال قطعة إلى البيت تعطيك رمية
  إضافية (ثلاث رميات 6 متتالية تُنهي الدور). مربعات النجمة ومربعات البداية آمنة. تحتاج الرقم
  المضبوط للوصول إلى البيت. أول لاعب يُدخل كل قطعه إلى البيت يفوز.
* عندما يكون لديك أكثر من حركة ممكنة، ترتد القطع القابلة للتحريك؛ المس واحدة منها.
* عند انتهاء المباراة، يستدعي التطبيق `game_result.php`:
  * الفوز: + قيمة الرهان من العملات و +50 XP.
  * الخسارة: − قيمة الرهان من العملات و +15 XP.
  * منحنى المستويات: مجموع XP للمستوى *L* = ‎100 × (L−1)²‎، أي L2 = 100، L3 = 400،
    L4 = 900 وهكذا. المستوى الذي تضعه من لوحة التحكم لا ينخفض أبداً بسبب هذا المنحنى.
* مغادرة المباراة مبكراً تطلب تأكيداً وتُحتسب خسارة.

> لأن المباراة تجري على الهاتف، يثق الخادم بنتيجة الفوز أو الخسارة المُرسلة. هذا مقبول للعبة
> على جهاز واحد. أما وضع اللعب عبر الإنترنت الحقيقي فيحتاج أن يدير الخادم المباراة بنفسه.

---

## 8. الدفع (غير مُنفّذ، عن قصد)

في شاشة **Shop** (المتجر) زرّا **App Store / Play** و **Pay with FIB** لكل باقة. وهي دوال
TODO فارغة ومعلّمة بوضوح في `lib/services/payment_service.dart`. الضغط على أي منها يعرض
"Coming soon" (قريباً). لا شيء في التطبيق يضيف عملات أو جواهر. التنفيذ الحقيقي يجب أن يعمل هكذا:

1. **App Store / Google Play:** الشراء عبر إضافة `in_app_purchase` الرسمية، ثم إرسال الإيصال
   أو رمز الشراء إلى نقطة جديدة في الخادم. تتحقق هذه النقطة منه عبر خوادم Apple أو Google،
   وتحفظ رقم العملية لمنع تكرارها، وبعدها فقط تضيف الرصيد للمستخدم.
2. **FIB:** ينشئ الخادم عملية الدفع مع FIB باستخدام بياناته السرية. يفتح التطبيق رابط FIB.
   ولا يضيف الخادم الرصيد إلا بعد أن يؤكد FIB أن الدفع تم، عبر الـ callback أو واجهة الحالة.

حتى ذلك الحين، أضف العملات والجواهر لحسابات الاختبار من لوحة التحكم.

---

## 9. مرجع الواجهة (API)

كل الردود بصيغة JSON: ‏`{"ok":true,...}` أو `{"ok":false,"error":"..."}`. يمكن أن يكون جسم
الطلب JSON أو form-encoded. الردود لا تحتوي أبداً `password_hash` أو `auth_token`. وقاعدة
البيانات تخزّن فقط بصمة SHA-256 لكل رمز.

| النقطة | التوثيق | المدخلات | المُخرجات |
|---|---|---|---|
| `POST api/register.php` | – | `username` (3–20، `A-Z a-z 0-9 _`)، `email` (اختياري)، `password` (6–72)، `avatar` (مفتاح شخصية اختياري؛ عشوائي إن لم يُرسل) | `token`، `user` (1000 عملة، 50 جوهرة) |
| `POST api/login.php` | – | `username` (أو email)، `password` | `token` جديد (القديم يتوقف عن العمل)، `user` |
| `GET api/profile.php` | Bearer | – | `user` (مباشرة من قاعدة البيانات) |
| `POST api/game_result.php` | Bearer | `won` (منطقي)، `stake` (من 1 إلى الرصيد) | `result`، `user` |
| `POST api/avatar.php` | Bearer | `avatar`: ‏`fox` `owl` `cat` `panda` `lion` `frog` `robot` `alien` | `user` |

كائن `user` يحتوي: `id, username, email, avatar, coins, gems, level, xp,
xp_next_level, games_played, games_won, status, created_at, updated_at`.

---

## 10. حل المشاكل

| المشكلة | الحل |
|---|---|
| التطبيق يقول "Cannot reach the server" | العنوان الأساسي خطأ؛ أو Apache لا يعمل؛ وعلى الهاتف الحقيقي تحقق من IP الشبكة والـ Wi-Fi والجدار الناري. افتح العنوان في متصفح الهاتف للتجربة. |
| `Missing auth token` رغم تسجيل الدخول | Apache يحذف ترويسة `Authorization`. الملف `backend/api/.htaccess` يحل هذا عندما يكون `AllowOverride` مفعّلاً (وهو مفعّل افتراضياً في XAMPP). ويقبل الخادم أيضاً ترويسة `X-Auth-Token` كبديل. |
| "Database connection failed" | MySQL لا يعمل، أو `schema.sql` لم يُستورد، أو بيانات الدخول في `config/db.php` خاطئة. |
| لوحة التحكم تعيدك دائماً لصفحة الدخول | ملفات تعريف الارتباط (cookies) محظورة لـ localhost، أو PHP لا يستطيع كتابة الجلسات (تحقق من `session.save_path` في `C:\xampp\php\php.ini`). |
| بناء Flutter: ‏`material_ui` غير موجود | إصدار Flutter أقدم من 3.47. انظر القسم 1. |
| Gradle: ‏`Failed to install the following SDK components` (NDK أو Build-Tools) | الـ SDK لا يستطيع تثبيت الحزم بنفسه. ثبّت أدوات سطر الأوامر للـ SDK، واقبل التراخيص بـ `flutter doctor --android-licenses`، وتأكد من وجود مساحة كافية على القرص. ويمكنك أيضاً تثبيت إصدار NDK / Build-Tools المذكور من Android Studio ← SDK Manager. |
| المحاكي: ‏`Not enough space to create userdata partition` | القرص الذي فيه مجلد AVD يحتاج حوالي 7.3 GB فارغة. وفّر مساحة، أو انقل مجلد AVD إلى قرص آخر واضبط متغير البيئة `ANDROID_AVD_HOME` عليه. |
| شاشة المحاكي تبقى سوداء | أول تشغيل (cold boot) لمحاكي جديد يستغرق 2–5 دقائق. انتظر حتى يطبع الأمر `adb shell getprop sys.boot_completed` الرقم `1`. |

### مشكلة معروفة

* **نسخة Android التجريبية (debug):** بعد تسجيل الدخول بالكتابة على لوحة المفاتيح مباشرة،
  قد تظهر شاشة خطأ حمراء (`'_dependents.isEmpty': is not true`). تسجيل الدخول نفسه ينجح،
  وعند إعادة فتح التطبيق تظهر الشاشة الرئيسية. لا يحدث هذا في نسخة المتصفح. لم يُصلَح بعد.

---

## ✅ قائمة التشغيل الأول

1. ☐ ثبّت XAMPP، ثم شغّل **Apache** و **MySQL**.
2. ☐ انسخ `backend/` إلى `C:\xampp\htdocs\yalla-coda\backend\`.
3. ☐ phpMyAdmin ← **Import** ← `backend/schema.sql` ← **Go**.
4. ☐ افتح <http://localhost/yalla-coda/backend/api/profile.php>. يجب أن ترى `{"ok":false,"error":"Missing auth token"}`.
5. ☐ افتح <http://localhost/yalla-coda/backend/admin/> وسجّل الدخول بـ `admin` / `admin123`. غيّر كلمة المرور قريباً.
6. ☐ إذا كنت تستخدم هاتفاً حقيقياً، اضبط `apiBaseUrl` في `flutter_app/lib/config.dart` (المحاكي لا يحتاج تغييراً).
7. ☐ ‏`cd flutter_app` ← `flutter pub get` ← `flutter run`.
8. ☐ شاهد المقدمة، ثم سجّل لاعباً واختر شخصية. يظهر اللاعب في لوحة التحكم خلال 3 ثوانٍ.
9. ☐ اضغط **+1M** عملات لهذا اللاعب. خلال 3 ثوانٍ تقريباً يعرض التطبيق الرصيد الجديد وإشعار "Account updated".
10. ☐ العب مباراة، ثم راقب عدد المباريات والانتصارات والعملات تتحدّث في لوحة التحكم.

</div>
