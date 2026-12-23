// شاشة ضمن إنشاء البلاغ؛ تعرض البيانات وتستقبل أحداث المستخدم.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/features/report_creation/data/models/report_draft.dart';
import 'package:fix_my_city_application/features/report_creation/logic/report_submission.dart';
import 'package:fix_my_city_application/features/report_creation/presentation/screens/department_selection_screen.dart';
import 'package:fix_my_city_application/features/report_creation/presentation/screens/image_upload_screen.dart';
import 'package:fix_my_city_application/features/report_creation/presentation/screens/issue_type_screen.dart';
import 'package:fix_my_city_application/features/report_creation/presentation/screens/location_confirmation_screen.dart';
import 'package:fix_my_city_application/features/report_creation/presentation/screens/problem_description_screen.dart';
import 'package:fix_my_city_application/features/report_creation/presentation/screens/report_summary_screen.dart';
import 'package:fix_my_city_application/features/report_creation/presentation/screens/submission_success_screen.dart';

/// الشاشة الأب للنموذج: هي وحدها تملك البيانات وتتحكم في التنقل والإرسال.
/// كل خطوة تستقبل نفس ReportDraft عبر الـ constructor.
class CreateReportScreen extends StatefulWidget {
  const CreateReportScreen({super.key});

  @override
  State<CreateReportScreen> createState() => _CreateReportScreenState();
}

class _CreateReportScreenState extends State<CreateReportScreen> {
  // final يمنع استبدال الكائن، لكنه يسمح بتعديل خصائص المسودة.
  final ReportDraft _draft = ReportDraft();
  final PageController _pageController = PageController();
  int _step = 0;
  bool _sending = false;

  static const int _lastStep = 5;

  void _goTo(int index) {
    if (_sending || !_pageController.hasClients) return;
    if (index < 0 || index > _lastStep) return;
    // إخفاء لوحة المفاتيح قبل الانتقال إلى خطوة أخرى.
    FocusScope.of(context).unfocus();
    setState(() => _step = index);
    _pageController.jumpToPage(index);
  }

  void _next() => _goTo(_step + 1);

  void _back() {
    if (_sending) return;
    if (_step == 0) {
      Navigator.maybePop(context);
    } else {
      _goTo(_step - 1);
    }
  }

  // زر العودة للرئيسية في مراجعة Figma لا يلغي المسودة دون تأكيد.
  Future<void> _cancelDraft() async {
    if (_sending) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إلغاء البلاغ؟'),
        content: const Text('ستفقد البيانات التي أدخلتها إذا عدت إلى الرئيسية.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('متابعة البلاغ')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('إلغاء البلاغ')),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    Navigator.pop(context);
  }

  // نرسل طلباً واحداً باستخدام البيانات النهائية، وليس طلباً لكل خطوة.
  Future<void> _submit() async {
    if (_sending || !_draft.isComplete) return;
    setState(() => _sending = true);
    try {
      final trackingNumber = await const ReportSubmission().submit(
        organization: _draft.organization!,
        issue: _draft.issue!,
        location: _draft.location!,
        description: _draft.description.trim(),
        imagePath: _draft.photo!.path,
      );
      // قد تكون الشاشة أُغلقت أثناء انتظار العملية غير المتزامنة.
      if (!mounted) return;

      // نستبدل مسار النموذج كله حتى لا يمكن إرسال البلاغ نفسه مرة أخرى.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => SubmissionSuccessScreen(reportNumber: trackingNumber),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
      // في حال فشل الطلب تبقى المسودة كما هي ليتمكن المستخدم من المحاولة.
      setState(() => _sending = false);
    }
  }

  // لا نبني الخطوات غير النشطة: فهذا يمنع تشغيل GPS أو API مبكراً،
  // ويجعل المسودة (وليس عمر الـ Widget) هي المسؤولة عن حفظ المدخلات.
  Widget _buildStep(int index) {
    if (index != _step) return const SizedBox.shrink();
    switch (index) {
      case 0:
        return LocationConfirmationScreen(draft: _draft, onNext: _next, onBack: _back);
      case 1:
        return DepartmentSelectionScreen(draft: _draft, onNext: _next, onBack: _back);
      case 2:
        return IssueTypeScreen(draft: _draft, onNext: _next, onBack: _back);
      case 3:
        return ImageUploadScreen(draft: _draft, onNext: _next, onBack: _back);
      case 4:
        return ProblemDescriptionScreen(draft: _draft, onNext: _next, onBack: _back);
      case 5:
        return ReportSummaryScreen(
          draft: _draft,
          onSubmit: _submit,
          onBack: _back,
          onEdit: () => _goTo(0),
          onChangePhoto: () => _goTo(3),
          onCancel: _cancelDraft,
          sending: _sending,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // زر رجوع النظام يعود خطوة للخلف، ولا يغلق النموذج إلا من الخطوة الأولى.
      canPop: _step == 0 && !_sending,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _step > 0 && !_sending) _back();
      },
      child: PageView.builder(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(), // لا نتجاوز التحقق بالسحب.
        itemCount: _lastStep + 1,
        itemBuilder: (context, index) => _buildStep(index),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose(); // تحرير موارد Controller عند إغلاق النموذج.
    super.dispose();
  }
}
