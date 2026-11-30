# نور المسلم — المرحلة الأولى

## الموجود الآن
الصفحة الرئيسية، السبحة، الإعدادات (الوضع الليلي وحجم الخط)، الحفظ المحلي، واجهة RTL.
بقية الأقسام تظهر بعلامة «قريبًا».

## الحالة
نجح الفحص والاختبارات وبناء APK على GitHub Actions.

## البناء من الهاتف
1. ارفع الملفات إلى مستودع على GitHub مع الحفاظ على المجلدات، ومنها `.github`.
2. افتح تبويب Actions وانتظر انتهاء «Test and build APK».
3. نزّل `noor-al-muslim-apk` من أسفل صفحة التشغيل، وفك ضغطه، وثبّت الملف على هاتف Android.

هذه النسخة للتجربة فقط (موقعة بمفتاح التطوير) ولا تصلح للنشر على Google Play.

## نسخة iPhone (ويب)
فعّل Settings ثم Pages ثم Source: GitHub Actions، وشغّل «iPhone web version».
الرابط: https://mouhamedbouda059-sudo.github.io/noor-al-muslim/

## التشغيل على حاسوب
    flutter create --platforms=android,ios --org com.ruyatech --project-name noor_al_muslim .
    flutter pub get
    flutter test
    flutter run

## لاحقًا
الأذكار والأدعية، القرآن، القصص، المواقيت، المفضلة، AdMob، التوقيع، iOS، تعليمات النشر.
المعرّف `com.ruyatech` مقترح، ويجب تأكيده قبل أول نشر.
