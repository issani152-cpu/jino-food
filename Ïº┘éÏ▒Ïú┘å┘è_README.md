# تطبيق صاحب المطعم — Jino Food (لك وحدك)

## كيف يعمل
يفتح مباشرة على تسجيل الدخول (بريدك وكلمة سرك). بعدها تصلك طلبات الزبائن: الاسم والهاتف والعنوان والأطباق والإجمالي، مع **قبول / رفض**، ثم **خرج للتوصيل**، ثم **تم التوصيل**. اضغط على رقم الهاتف للاتصال بالزبون.

تنبيه: الطلبات تظهر فورًا ما دام التطبيق مفتوحًا. لا يوجد إشعار عند إغلاقه.

لا تشارك ملف APK الخاص بك مع أحد.

## الإعداد (مرة واحدة)

### 1) إنشاء مشروع Flutter
```
flutter create jino_food_owner
```
انسخ من هذا المجلد إلى `jino_food_owner` واستبدل الموجود: المجلد `lib` و`assets` والملف `pubspec.yaml`. ثم:
```
cd jino_food_owner
flutter pub get
```
(إن ظهر خطأ: `flutter pub upgrade --major-versions`)

### 2) Supabase — المشروع نفسه للتطبيقين
1. **SQL Editor > New query**: الصق `supabase/setup.sql`، وغيّر `admin@jinofood.com` إلى بريدك (3 أماكن)، ثم **Run**. إن شغّلته سابقًا فأعد تشغيله: هذه النسخة تسمح للزبون بقراءة طلبه هو فقط.
2. (لم يعد الدخول المجهول مطلوبًا)
3. **Authentication > Users > Add user**: أنشئ حساب صاحب المطعم بنفس البريد وكلمة سر قوية، مع **Auto Confirm User**.
4. **Project Settings > API**: انسخ **Project URL** و**anon public key**.

### 3) الملف `lib/config.dart`
```dart
const String kSupabaseUrl = 'https://xxxx.supabase.co';
const String kSupabaseAnonKey = 'eyJ...';
const String kAdminEmail = 'بريدك@gmail.com';
```
نفس القيم الثلاث في تطبيق الزبون وتطبيق المالك.

### 4) إنترنت أندرويد
في `android/app/src/main/AndroidManifest.xml` أضف فوق `<application`:
```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

### 5) البناء
```
flutter run
flutter build apk --release --split-per-abi
```
الملف: `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`
