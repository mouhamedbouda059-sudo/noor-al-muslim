# النشر

## قبل أي نشر
- [ ] مراجعة الأذكار والأدعية وتخريجها مع طالب علم.
- [ ] مراجعة عرض الآيات بالخط على الهاتف، وأسماء فصول القصص.
- [ ] إذن استخدام كتاب حصن المسلم.
- [ ] التلاوة: إذن مكتوب من Islamic Network والقارئ لتطبيق فيه إعلانات،
      أو إيقافها بإضافة `--dart-define=QURAN_AUDIO=false` لأوامر البناء.
- [ ] تأكيد معرف التطبيق com.ruyatech.noor_al_muslim (لا يتغير بعد النشر).
- [ ] أيقونة خاصة بالتطبيق (الحالية أيقونة Flutter).
- [ ] تجربة كل قسم على هاتف حقيقي.
- [ ] نشر سياسة الخصوصية على رابط عام.

## Google Play
1. أنشئ حساب Google Play Console (رسوم لمرة واحدة).
2. أنشئ مفتاح الرفع على حاسوب موثوق، واحتفظ بنسخة منه، ولا ترفعه إلى المستودع:

       keytool -genkeypair -v -keystore upload.jks -alias upload -keyalg RSA -keysize 2048 -validity 10000
       base64 -w0 upload.jks

3. أضف في GitHub Secrets: `KEYSTORE_BASE64` و`KEYSTORE_PASSWORD` و`KEY_ALIAS`.
4. شغل البناء ونزل `noor-al-muslim-play-aab`.
5. ارفعه إلى الاختبار، وأكمل صفحة المتجر وData safety وإعلان وجود الإعلانات
   وتصنيف المحتوى.
6. قد تشترط Google على الحسابات الشخصية الجديدة اختبارًا مغلقًا قبل النشر العام،
   فراجع الشروط الحالية في Play Console.
7. قبل كل تحديث زد رقم البناء بعد + في pubspec.yaml.

## App Store (iOS)
يحتاج حساب Apple Developer المدفوع وجهاز macOS (أو خدمة بناء سحابية) للتوقيع.
1. جهز الأذونات في Info.plist (NSLocationWhenInUseUsageDescription) وإعلانات iOS (ADMOB.md).
2. `flutter build ipa` على macOS بعد ضبط التوقيع في Xcode.
3. ارفع إلى App Store Connect، وجرب عبر TestFlight، ثم أرسل للمراجعة.

لم يُبنَ إصدار iOS بنجاح بعد: فحص iOS لم يحصل على جهاز Mac.
