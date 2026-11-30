# نور المسلم 

## الموجود الآن
أذكار الصباح والمساء والنوم والاستيقاظ وبعد الصلاة، الأدعية مع البحث، المفضلة، السبحة، الإعدادات.
تقدم الأذكار يُحفظ ويبدأ من جديد في اليوم التالي.

## مصدر الأذكار
«حصن المسلم» للشيخ سعيد بن علي بن وهف القحطاني، من الملف
https://github.com/asellam/HisnElMuslim (الإصدار 872764c، رخصة MIT لملف البيانات) دون تعديل.
قبل النشر: مراجعة النصوص (ومنها الآيات) والتخريج مع طالب علم، والتحقق من حقوق استخدام الكتاب.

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
