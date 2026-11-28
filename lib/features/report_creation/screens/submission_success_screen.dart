import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/testing/local_report_store.dart';
import '../../reports/presentation/screens/report_details_screen.dart';

class SubmissionSuccessScreen extends StatelessWidget {
  final String reportNumber;

  const SubmissionSuccessScreen({super.key, required this.reportNumber});

  @override
  Widget build(BuildContext context) {
    Map<String, dynamic>? report;
    for (final item in LocalReportStore.reports) {
      if (item['id']?.toString() == reportNumber) {
        report = item;
        break;
      }
    }
    final savedReport = report;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 36, 24, 24),
            children: [
              const Center(child: Icon(Icons.check_circle, color: AppColors.success, size: 112)),
              const SizedBox(height: 24),
              const Text('تم إرسال بلاغك بنجاح!', textAlign: TextAlign.center, style: TextStyle(color: AppColors.navy, fontSize: 23, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              const Text('شكراً لمساهمتك. تم تسجيل البلاغ محلياً في نسخة التجربة.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.text, height: 1.7)),
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.white, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(14)),
                child: Column(children: [
                  const Text('رقم تتبع البلاغ', style: TextStyle(color: AppColors.text)),
                  const SizedBox(height: 12),
                  SelectableText(reportNumber, textDirection: TextDirection.ltr, style: const TextStyle(color: AppColors.primary, fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('احتفظ بهذا الرقم لمتابعة حالة البلاغ.', style: TextStyle(color: AppColors.text, fontSize: 12)),
                ]),
              ),
              const SizedBox(height: 14),
              AppButton(label: 'نسخ رقم التتبع', outlined: true, icon: Icons.copy, onPressed: () async {
                await Clipboard.setData(ClipboardData(text: reportNumber));
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم نسخ رقم التتبع')));
              }),
              const SizedBox(height: 12),
              if (savedReport != null)
                AppButton(label: 'عرض تفاصيل البلاغ', onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ReportDetailsScreen(report: savedReport)))),
              const SizedBox(height: 10),
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('العودة إلى الرئيسية')),
            ],
          ),
        ),
      ),
    );
  }
}
