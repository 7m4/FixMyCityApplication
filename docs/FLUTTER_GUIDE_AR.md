# دليل قراءة وتعديل FixMyCityApplication

هذا الدليل موجه لمن لديه خلفية C#/.NET لكنه جديد على Dart وFlutter.

## من أين أبدأ؟

- `lib/main.dart`: نقطة دخول التطبيق. يحدد الثيم، اللغة، وعنوان الخادم في بيئة التطوير.
- `lib/core/theme/`: إعدادات التصميم.
- `lib/core/widgets/`: عناصر واجهة مشتركة مثل AppButton وAppHeader وAppCard.
- `lib/core/network/api_client.dart`: إرسال HTTP، إضافة JWT، قراءة الاستجابات، رفع الصور.
- `lib/features/`: الميزات مقسمة حسب مسؤوليات النظام.
  - `authentication`: الدخول والتسجيل.
  - `home`: بوابة المواطن.
  - `report_creation`: إنشاء البلاغ متعدد الخطوات.
  - `reports`: قائمة بلاغات المواطن وتفاصيلها.
  - `notifications`: الإشعارات.
  - `employee`: بوابة مسؤول المؤسسة (اسم المجلد قديم، وليس بوابة موظف منفصلة).
  - `admin`: بوابة مدير النظام.
  - `onboarding`: الترحيب بالمستخدم.

## 1. الهيكلة داخل الميزة

| المجلد | المسؤولية |
| --- | --- |
| data/models | تحويل البيانات إلى Objects مثل DTOs في .NET |
| data/repositories | استدعاء Endpoints وتحويل نتائج الخادم |
| logic | Controllers وقواعد العمل |
| presentation/screens | بناء الشاشة واستقبال الضغط والإدخال |
| presentation/widgets | أجزاء صغيرة قابلة لإعادة الاستخدام |

بعض الميزات القديمة تضع Repository في `data/` مباشرة، وبعضها تستدعي Repository دون Controller وسيط. لا تحتاج إلى إنشاء Controller فارغ لكل دالة.

مسار الاستدعاء: **Screen → Controller (إن وجد) → Repository → ApiClient → .NET API**.

## 2. ماذا أغير إذا أردت تعديل التصميم؟

- اللون: `AppColors` في `app_colors.dart`.
- الخط وحجم النص: `AppTextStyles` و`AppFontSizes` في `app_text_styles.dart`. الخط Cairo معرف في pubspec.yaml.
- المسافة: `AppSpacing` في `app_spacing.dart`.
- استدارة الحواف: `AppRadius` في `app_radius.dart`.
- أبعاد الأزرار والأيقونات: `AppSizes` في `app_sizes.dart`.
- المظهر الافتراضي لعنصر Flutter: `AppTheme.lightTheme`.

مثال:

```dart
Column(
  children: [
    const Text('إنشاء بلاغ جديد', style: AppTextStyles.screenTitle),
    const SizedBox(height: AppSpacing.md),
    AppButton(label: 'التالي', onPressed: _next),
  ],
)
```

القيم الموجودة نُقلت من التصميم السابق؛ بعض الأبعاد الخاصة أبقيناها بدرجات رقمية واضحة مثل gap18 وsize180 للحفاظ على شكل الشاشات. لا تحول إحداثيات الخرائط أو أرقام صفحات API أو حدود البيانات إلى إعدادات تصميم.

الأزرار القديمة PrimaryButton وCustomPrimaryButton تستدعي AppButton للتوافق. استخدم AppButton في الشاشات الجديدة.

## 3. نموذج إنشاء البلاغ

افتح بالترتيب:
1. `home/presentation/screens/app_shell.dart`: الدالة _createReport تفتح CreateReportScreen باستخدام Navigator.
2. `report_creation/data/models/report_draft.dart`: تخزين الموقع والجهة والنوع والصورة والوصف في Object واحد.
3. `report_creation/presentation/screens/create_report_screen.dart`: الأب ينشئ PageController ومسودة واحدة.
4. الخطوات: LocationConfirmationScreen → DepartmentSelectionScreen → IssueTypeScreen → ImageUploadScreen → ProblemDescriptionScreen → ReportSummaryScreen.
5. `report_creation/logic/report_submission.dart`: يستدعي Repository.
6. `reports/data/repositories/report_repository.dart`: createReport يحول الجهة والنوع إلى IDs ويرسل البيانات إلى ApiClient.
7. `core/network/api_client.dart`: uploadReport ينفذ طلب multipart.
8. SubmissionSuccessScreen تعرض رقم التتبع.

الـ PageController مسؤول عن التنقل فقط. كل خطوة تستقبل نفس ReportDraft وCallbacks باسم onNext وonBack. عند خروج الخطوة من PageView تُحرر مواردها، أما المسودة فتبقى في الأب، ولذلك لا تضيع الصورة والوصف عند العودة للخلف.

لمنع أخطاء البيانات:
- تغيير الموقع يلغي المؤسسة ونوع المشكلة والخيارات المتعلقة بالموقع السابق.
- تغيير المؤسسة يلغي نوع المشكلة إذا كان غير صالح للجهة الجديدة.
- الصورة والوصف يبقيان في الذاكرة.
- لا يمكن التنقل بالسحب لتجاوز التحقق، وزر الرجوع يعيد خطوة واحدة.
- الإرسال يعطل زر الإرسال والتنقل أثناء الطلب، والفشل يبقي المسودة.
- لا توجد مسودة دائمة بعد إغلاق التطبيق. هذه ليست ميزة حفظ محلي.

## 4. مثال كامل لطريقة ربط API

عند فتح خطوة الجهة، تقرأ DepartmentSelectionScreen موقع البلاغ من `widget.draft.location` وتطلب الخيارات:

```dart
_options = const CreationOptionsController().load(widget.draft.location!);
```

الميثود load تستدعي `ReportRepository.getCreationOptions(location)`، والذي يرسل GET إلى `/api/Reports/creation-options` مع Latitude وLongitude في Query String. Repository يحول JSON إلى CreationOptions، وFutureBuilder يعرض loading / error / data.

لربط Endpoint جديد: أضف ميثود في Repository المناسب، حدد المسار وHTTP method والـ parameters، استخدم ApiClient، ثم استدعها من Controller أو State. تجنب كتابة عنوان الخادم أو JWT داخل الشاشة.

أمثلة لمواضع API:
- تسجيل الدخول/إدارة الحساب: `authentication/data/repositories/auth_repository.dart`
- إنشاء بلاغ وتفاصيل المواطن: `reports/data/repositories/report_repository.dart`
- بلاغات المؤسسة والحالة والتكرار: `employee/data/organization_report_repository.dart`
- إدارة الجهات والأنواع والمسؤولين: `admin/data/repositories/admin_repository.dart`
- الإشعارات: `notifications/data/repositories/notifications_repository.dart`

## 5. قواعد Dart المهمة

- الاسم الذي يبدأ بـ `_` خاص بالمكتبة (عادة الملف).
- `final` يعني أن المرجع لا يستبدل. يمكن تعديل خصائص الكائن القابل للتعديل.
- `?` يسمح بأن تكون القيمة null. `!` يجب استخدامه فقط بعد التحقق.
- `required this.field` يستقبل الـ parameter ويحفظه في الكلاس.
- `StatefulWidget` يخزن مدخلات ثابتة. `State` يخزن حالة متغيرة وControllers.
- `widget.field` يقرأ مدخلات StatefulWidget من State.
- `setState` يطلب إعادة بناء الواجهة. لا تستدع API داخل build.
- `initState` تهيئة مرة واحدة؛ `dispose` تحرير Controllers؛ `mounted` التأكد من بقاء الشاشة بعد await.
- `Future<T>` تشبه Task<T> في C#.
- `VoidCallback` دالة لا تأخذ معاملات ولا تعيد قيمة. نمررها للأزرار بدلاً من تنفيذها مباشرة.
- استيراد ملفات المشروع يستخدم `package:fix_my_city_application/...` لسهولة تتبع المسار من lib.

## 6. التحقق بعد أي تعديل

من المجلد الذي يحتوي على pubspec.yaml:

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

جرّب إنشاء بلاغ: أدخل وصفاً واختر صورة، ارجع للنوع ثم تقدم وتأكد من بقاء البيانات. غيّر المؤسسة وتأكد من إعادة اختيار النوع. اختبر فشل الاتصال وإعادة المحاولة، ثم نجاح الإرسال ورقم التتبع.

لا تغير أسماء حقول API عند تعديل الواجهة. راجع العقد الفعلي في FixMyCityServer عند إضافة ميزة.

## مراجعة تصميم Figma — إنشاء البلاغ

مرجع التصميم: [ملف MyTask](https://www.figma.com/design/7nxfrr5JWQ5pXXn9NMdQ4l/MyTask?node-id=0-1).

تمت مراجعة الخطوات السبع: الموقع (50:134)، القسم (45:280)، نوع المشكلة (47:134)، الصورة (52:174)، الوصف (51:134)، المراجعة (54:134)، النجاح (55:159).
- `ReportStepScaffold` يوحد عنوان الشاشة وزر الرجوع والمرحلة وشريط التقدم؛ ألوانه ومسافاته في ملفات theme.
- الأيقونات المصدّرة من Figma موجودة في `assets/figma/report_creation/`، ولا تحتاج رابط Figma أثناء تشغيل التطبيق.
- `ReportOptionTile` يعيد استخدام نفس نمط البطاقة في اختيار المؤسسة والفئة. الوصف يظهر فقط عند توافره في نتيجة API.
- لا نستخدم صور البلاغ أو أرقام التتبع أو الأسماء التجريبية في Figma؛ جميعها من البيانات الفعلية.
- ترتيب الخطوات والحد الأقصى للوصف (500 حرف) ومتطلب الصورة يحافظون على منطق المشروع الحالي، حتى وإن اختلف المثال القديم في Figma. الموقع أولاً لأن الخيارات تعتمد على إحداثياته، والخريطة الحقيقية تستبدل الرسم التوضيحي.
- أزرار التعديل وتغيير الصورة والعودة للرئيسية في المراجعة متصلة بالمسودة وPageController، مع تأكيد قبل إلغاء النموذج.
- هذه المراجعة تخص إنشاء البلاغ وشاشة نجاحه، وليست إعادة رسم كل صفحات المواطن أو الإدارة. المقارنة البصرية النهائية على جهاز فعلي لازمة.
