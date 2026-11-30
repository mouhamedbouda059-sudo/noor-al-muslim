# نور المسلم

تطبيق Flutter إسلامي عربي، يعمل محتواه الأساسي دون إنترنت.

## الأقسام
| القسم | الحالة |
|---|---|
| أذكار الصباح والمساء والنوم والاستيقاظ وبعد الصلاة | جاهز |
| الأدعية (مع البحث) | جاهز |
| القرآن (بحث، حفظ الموضع، مفضلة) | جاهز، والتلاوة تحتاج إنترنت |
| قصص الأنبياء من القرآن | جاهز: آيات فقط، لا تشمل كل الأنبياء |
| قصص الصحابة | لم يُبنَ: ينتظر مصدرًا موثقًا |
| مواقيت الصلاة | جاهز |
| السبحة، المفضلة، الإعدادات | جاهز |
| AdMob | إعلانات تجريبية على Android |

## المصادر والحقوق
- القرآن: Tanzil Project، © 2007-2021، CC BY 3.0، يمنع تغيير النص. https://tanzil.net
  (من نسخة محفوظة في https://github.com/risan/quran-json، الإصدار 6523a9a، مع مطابقة البصمة).
- الأذكار: حصن المسلم، https://github.com/asellam/HisnElMuslim (872764c، رخصة MIT لملف البيانات).
- الخط: Amiri Quran، رخصة OFL.
- التلاوة: Islamic Network. المجاني فيها للاستخدام غير التجاري، انظر docs/PUBLISHING.md.

## البناء
- GitHub: كل رفع يشغل «Test and build APK»، والملف في Artifacts.
- حاسوب:

      flutter create --platforms=android,ios --org com.ruyatech --project-name noor_al_muslim .
      python3 tool/android_manifest.py
      flutter pub get && flutter test && flutter run

- الإعلانات: docs/ADMOB.md
- النشر: docs/PUBLISHING.md
- الخصوصية (مسودة): docs/PRIVACY.md
