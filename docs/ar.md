# دليل البدء السريع لتطبيق Sunset

[English](../setup.md) · العربية · [简体中文](zh-CN.md) · [Français](fr.md) · [Русский](ru.md) · [Español](es.md)

تحتاج إلى جهاز Mac مزوّد بشريحة Apple ولوحة مفاتيح مدمجة بإضاءة خلفية ويعمل بنظام macOS 15 أو أحدث.
[نزّل ملف DMG](https://github.com/i098/Sunset/releases/latest) واسحب Sunset إلى مجلد التطبيقات، أو اتبع خطوات البناء من المصدر أدناه.
تقتصر الترجمة على الأدلة، وتبقى واجهة التطبيق باللغة الإنجليزية.

تحقّق في تطبيق «الطرفية» من تثبيت أدوات سطر الأوامر الخاصة بـ Xcode:

```sh
xcode-select -p
```

إذا لم يظهر مسار، فنفّذ `xcode-select --install` وأكمل التثبيت ثم أعد التحقّق.
ينزّل الأمر `make bootstrap` الإصدار 0.0.23 من Blood ويتحقّق من مطابقة المجموع الاختباري للقيمة المحددة مسبقًا، ثم يثبّته في `.build/blood`.
لا حاجة إلى تثبيته على مستوى النظام.
تأكّد من ظهور الإصدار `0.0.23` قبل تشغيل الاختبارات وبناء التطبيق وتثبيته.

```sh
git clone https://github.com/i098/Sunset.git
cd Sunset
make bootstrap
.build/blood/bin/blood --version
make test build
make install
open ~/Applications/Sunset.app
```

انقر على رمز الغروب في شريط القوائم.
شغّل المفتاح بجوار **Sunset** وافتح **Schedule** ثم أوقف **Daily schedule**.
اضبط **When active** على قيمة أعلى من **When idle** ثم انقر على **Done**.
يزداد سطوع لوحة المفاتيح عند الكتابة.
توقّف عن استخدام لوحة المفاتيح ولوحة التعقّب طوال المدة المحددة في **Dim after** لتلاحظ انخفاض السطوع.

للتحديث، اختر **Quit Sunset** ثم نفّذ الأوامر التالية في مجلد `Sunset` الذي نسخته من المستودع:

```sh
git pull --ff-only
make bootstrap
.build/blood/bin/blood --version
make test build
make install
open ~/Applications/Sunset.app
```

لإزالة التطبيق، اختر **Quit Sunset** ثم انقل `~/Applications/Sunset.app` إلى سلة المهملات باستخدام Finder.

[README](../README.md) · [دليل الاستخدام](usage.md)
