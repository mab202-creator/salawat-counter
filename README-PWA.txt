تحديث تطبيق الويب التقدمي (PWA) لعداد الصلاة على النبي ﷺ

محتويات الحزمة:
- index.html: صفحة الموقع مع تعريف التطبيق وتسجيل Service Worker.
- manifest.webmanifest: اسم التطبيق وأيقوناته وطريقة فتحه كتطبيق مستقل.
- sw.js: تخزين ملفات الواجهة الأساسية مؤقتاً، مع عدم تخزين طلبات Supabase أو بيانات العداد.
- icons/: أيقونتا 192 و512 بكسل.

طريقة الرفع:
1. افتح مستودع GitHub: mab202-creator/salawat-counter.
2. ارفع/استبدل index.html من هذه الحزمة.
3. أضف manifest.webmanifest في جذر المستودع.
4. أضف sw.js في جذر المستودع.
5. أنشئ مجلداً باسم icons وارفع داخله icon-192.png وicon-512.png.
6. اترك config.js وبقية ملفات Supabase كما هي.
7. انتظر انتهاء GitHub Pages، ثم افتح الموقع وأعد تحميله.

التثبيت:
- Android/Chrome: قائمة ⋮ ثم Install app أو Add to Home screen.
- iPhone/Safari: مشاركة ثم Add to Home Screen.

ملاحظة: هذه الحزمة مبنية على نسخة admin-enabled الموجودة ضمن ملفات المشروع. ارفع الملفات الأربعة/المجلد مع الحفاظ على config.js الموجود في المستودع.
