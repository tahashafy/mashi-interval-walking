# تطبيق المشي المتقطع (Mashi Interval Walking) — دليل البناء والتصدير إلى APK

تطبيق أندرويد متكامل باللغة العربية (RTL) مبني بـ **Flutter** وفق معمارية نظيفة (Clean Architecture)، يعمل **100% بدون إنترنت (Offline)** ومُحسّن لهواتف أندرويد مثل **Samsung Galaxy A7**.

---

## 1. المتطلبات المسبقة على جهاز الكمبيوتر
1. تثبيت **Flutter SDK** (الإصدار `3.22+` أو أحدث) وإضافته إلى متغير البيئة `PATH`.
2. تثبيت **Android Studio** (مع Android SDK Platform 34 و Android SDK Build-Tools).
3. تثبيت **Java JDK 17**.
4. التحقق من جاهزية البيئة عبر الأمر:
   ```bash
   flutter doctor
   ```

---

## 2. تجهيز المشروع وتنزيل الحزم
افتح الطرفية (Terminal) داخل مجلد المشروع `mashi_interval_walking` ثم نفّذ:
```bash
flutter pub get
```

*(ملاحظة: في حال لم يكن مجلد `android/gradle/wrapper` موجوداً بعد، قم بتشغيل `flutter create . --platforms=android` داخل المجلد مع الحرص على عدم استبدال `AndroidManifest.xml` أو `build.gradle` الموجودين، أو انسخ ملفات `gradle/wrapper` من مشروع Flutter جديد).*

---

## 3. إنشاء مفتاح التوقيع (Keystore) لتصدير ملف APK موقّع (Release)
لتثبيت التطبيق مباشرة على هاتف Samsung Galaxy A7 كنسخة نهائية (Release APK):

1. أنشئ مفتاح التوقيع باستخدام `keytool`:
   ```bash
   keytool -genkey -v -keystore android/mashi-release-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias mashi_key
   ```
2. انسخ الملف `android/key.properties.example` إلى `android/key.properties`:
   ```bash
   cp android/key.properties.example android/key.properties
   ```
3. عدّل `android/key.properties` وضع كلمة المرور التي اخترتها:
   ```properties
   storePassword=كلمة_مرور_المخزن
   keyPassword=كلمة_مرور_المفتاح
   keyAlias=mashi_key
   storeFile=../mashi-release-key.jks
   ```

---

## 4. بناء وتصدير ملف APK النهائي
لتصدير ملف APK واحد شامل وجاهز للتثبيت المباشر على Samsung Galaxy A7:
```bash
flutter build apk --release
```
أو لتصدير نسخة أخف حجماً مخصصة لمعمارية الهاتف (`arm64-v8a` / `armeabi-v7a`):
```bash
flutter build apk --release --split-per-abi
```

سيظهر الملف الجاهز في المسار:
`build/app/outputs/flutter-apk/app-release.apk`

---

## 5. التثبيت على هاتف Samsung Galaxy A7
1. انقل ملف `app-release.apk` إلى الهاتف (عبر كابل USB أو Google Drive أو البلوتوث) واضغط عليه للتثبيت، أو ثبّته مباشرة عبر USB باستخدام:
   ```bash
   flutter install --release
   ```
2. عند فتح التطبيق لأول مرة:
   - امنح إذن **الإشعارات** و**النشاط البدني (الخطوات)**.
   - من تبويب **الإعدادات ← استثناء التطبيق من توفير البطارية**، فعّل الاستثناء لضمان عمل المؤقت والتوجيه الصوتي بثبات عند إغلاق الشاشة على واجهة Samsung One UI.
   - تأكد من تفعيل محرك النطق العربي (Google Speech Recognition & Synthesis أو Samsung TTS باللغة العربية) في إعدادات الهاتف.
