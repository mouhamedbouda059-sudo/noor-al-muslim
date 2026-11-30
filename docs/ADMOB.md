# ربط AdMob (Android)

التطبيق يستخدم الآن معرفات Google التجريبية. الربط الحقيقي لم يتم بعد.

## الخطوات
1. أنشئ حساب AdMob وأضف تطبيق Android.
2. أنشئ ثلاث وحدات: Banner وInterstitial وRewarded.
3. في GitHub: Settings ← Secrets and variables ← Actions ← Variables، وأضف:
   - `ADMOB_APP_ID` (يحوي ~)
   - `ADMOB_BANNER_ID`
   - `ADMOB_INTERSTITIAL_ID`
   - `ADMOB_REWARDED_ID`
4. شغل «Test and build APK». يجب ضبط الأربعة معًا.
5. في AdMob: Privacy & messaging، أنشئ رسالة الموافقة الأوروبية.
6. أضف ملف app-ads.txt في موقع المطور.

لا تضغط على إعلاناتك الحقيقية. أضف هاتفك كجهاز اختبار في AdMob.

## أماكن الإعلانات
- Banner: الصفحة الرئيسية فقط.
- Interstitial: عند الخروج من السبحة، مرة كل 5 دقائق على الأكثر.
- Rewarded: اختياري من الإعدادات (سبحة ذهبية 24 ساعة).
- لا إعلانات داخل القرآن أو الأذكار.

## iOS
لم تُجهز إعلانات iOS. تحتاج GADApplicationIdentifier في Info.plist ومعرفات iOS
وإعداد App Tracking Transparency، وتفعيل الخدمة لـ iOS في lib/main.dart.
أضف معرف التطبيق قبل تشغيل أي نسخة iOS، لأن مكتبة الإعلانات تتوقف دونه.
