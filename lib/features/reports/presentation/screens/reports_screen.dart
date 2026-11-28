import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('بلاغاتي')),
    body: const Center(child: Padding(
      padding: EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.assignment_outlined, color: AppColors.primary, size: 56),
        SizedBox(height: 16),
        Text('عرض البلاغات غير متاح بعد',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold,
            color: AppColors.navy)),
        SizedBox(height: 8),
        Text('سيتم جلب بلاغاتك من الخادم عند تنفيذ GET /api/Reports/my.',
          textAlign: TextAlign.center),
      ]),
    )),
  );
}
