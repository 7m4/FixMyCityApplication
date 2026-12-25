// عرض تفاصيل البلاغ وبياناته وصورته وإتاحة الانتقال إلى السجل أو الإجراءات بحسب البوابة.
import 'package:fix_my_city_application/core/widgets/status_chip.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/widgets/app_bar.dart';
import 'package:fix_my_city_application/core/widgets/app_card.dart';
import 'package:fix_my_city_application/features/reports/data/repositories/report_repository.dart';
import 'package:fix_my_city_application/features/reports/presentation/screens/report_history_screen.dart';
import 'package:fix_my_city_application/features/reports/presentation/widgets/report_details_map.dart';
import 'package:fix_my_city_application/features/reports/presentation/widgets/report_details_photo.dart';

class ReportDetailsScreen extends StatefulWidget {
  const ReportDetailsScreen({
    required this.report,
    super.key,
    this.loadDetails,
    this.loadHistory,
    this.onConfirmDuplicate,
    this.onRejectDuplicate,
    this.additionalSections = const [],
    this.onRefresh,
  });
  final Map<String, dynamic> report;
  final Future<Map<String, dynamic>> Function(String)? loadDetails;
  final Future<List<Map<String, dynamic>>> Function(String)? loadHistory;
  final Future<void> Function()? onConfirmDuplicate;
  final Future<void> Function()? onRejectDuplicate;
  final List<Widget> additionalSections;
  final VoidCallback? onRefresh;

  @override
  State<ReportDetailsScreen> createState() => _ReportDetailsScreenState();
}

class _ReportDetailsScreenState extends State<ReportDetailsScreen> {
  late Future<Map<String, dynamic>> _details;
  bool _reviewing = false;

  Future<void> _review(Future<void> Function() action) async {
    if (_reviewing) return;
    setState(() => _reviewing = true);
    try {
      await action();
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _reviewing = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final id = widget.report['id'].toString();
    _details =
        widget.loadDetails?.call(id) ?? const ReportRepository().getDetails(id);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Map<String, dynamic>>(
    future: _details,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (snapshot.hasError || !snapshot.hasData) {
        return Scaffold(
          appBar: const AppHeader(title: 'تفاصيل البلاغ'),
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(snapshot.error?.toString() ?? 'تعذر تحميل البلاغ'),
                TextButton(
                  onPressed: () => setState(_load),
                  child: const Text('إعادة المحاولة'),
                ),
              ],
            ),
          ),
        );
      }
      final data = snapshot.data!;
      return _buildDetails(context, {
        ...data,
        'status': reportStatusLabel(data['status']),
        'category': data['issueTypeName'],
        'department': data['organizationName'],
        'date': data['createdAt'],
      });
    },
  );

  Widget _buildDetails(BuildContext context, Map<String, dynamic> report) {
    return Scaffold(
      appBar: const AppHeader(
        title: 'FixMyCity',
        titleDirection: TextDirection.ltr,
      ),

      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.page),
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: const Text(
              'تفاصيل البلاغ',
              style: TextStyle(
                color: AppColors.navy,
                fontSize: AppFontSizes.titleLarge,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.gap5),
          AppCard(
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('رقم البلاغ:'),
                    SizedBox(height: AppSpacing.gap10),
                    Text(
                      report['trackingNumber']?.toString() ?? '-',
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontWeight: FontWeight.w600,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
                SizedBox(width: AppSpacing.gap25),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('حالة البلاغ:'),
                    SizedBox(height: AppSpacing.gap10),

                    //StatusBox(Status.solved), // Replace with the actual status from the report
                    StatusChip(status: report['status']),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.gap14),

          ReportDetailsPhoto(report: report),
          const SizedBox(height: AppSpacing.gap14),
          // here the image of problem will be added
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.between),
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "وصف البلاغ",
                    style: const TextStyle(
                      color: AppColors.text,
                      fontSize: AppFontSizes.caption,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.gap7),
                  Text(
                    report['description']?.toString() ?? 'لا يوجد وصف',
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w600,
                      height: 1.6,
                    ),
                  ),
                  // const SizedBox(height: AppSpacing.gap7,),
                  Divider(color: AppColors.border),
                  Text(
                    "فئة البلاغ",
                    style: const TextStyle(
                      color: AppColors.text,
                      fontSize: AppFontSizes.caption,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.gap7),
                  Text(
                    report['category']?.toString() ?? 'لم يتم التحديد',
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w600,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.between),
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "العنوان",
                    style: const TextStyle(
                      color: AppColors.text,
                      fontSize: AppFontSizes.caption,
                    ),
                  ),
                  Text(
                    report['latitude'] != null && report['longitude'] != null
                        ? '${report['latitude']}, ${report['longitude']}'
                        : 'غير متاح',
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w600,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.between),
                  ReportDetailsMap(report: report),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.between),
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "الجهة المسؤولة عن البلاغ",
                    style: const TextStyle(
                      color: AppColors.text,
                      fontSize: AppFontSizes.caption,
                    ),
                  ),
                  Text(
                    report['department']?.toString() ?? '-',
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w600,
                      height: 1.6,
                    ),
                  ),
                  Divider(color: AppColors.border),
                  Text(
                    "تاريخ انشاء البلاغ",
                    style: const TextStyle(
                      color: AppColors.text,
                      fontSize: AppFontSizes.caption,
                    ),
                  ),
                  Text(
                    report['date']?.toString() ?? '-',
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w600,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.between),
          OutlinedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ReportHistoryScreen(
                  report: report,
                  loadHistory: widget.loadHistory,
                ),
              ),
            ),
            icon: const Icon(Icons.timeline),
            label: const Text('عرض سجل حالة البلاغ'),
          ),
          if (widget.onRefresh != null)
            TextButton.icon(
              onPressed: () {
                setState(_load);
                widget.onRefresh!();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('تحديث البلاغ'),
            ),
          if (widget.additionalSections.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            ...widget.additionalSections,
          ],
          if (widget.onConfirmDuplicate != null &&
              widget.onRejectDuplicate != null) ...[
            const SizedBox(height: AppSpacing.md),
            if (_reviewing) const LinearProgressIndicator(),
            FilledButton.icon(
              onPressed: _reviewing
                  ? null
                  : () => _review(widget.onConfirmDuplicate!),
              icon: const Icon(Icons.check),
              label: const Text('تأكيد التكرار'),
            ),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              onPressed: _reviewing
                  ? null
                  : () => _review(widget.onRejectDuplicate!),
              icon: const Icon(Icons.close),
              label: const Text('رفض التكرار'),
            ),
          ],
        ],
      ),
    );
  }
}
