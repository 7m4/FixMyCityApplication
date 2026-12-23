// عنصر عرض قابل لإعادة الاستخدام ضمن التطبيق؛ يستقبل مدخلاته عبر Constructor.
import 'package:flutter/widgets.dart';

import 'package:fix_my_city_application/core/widgets/status_chip.dart';

enum Status { 
  solved,
  inProgress, 
  rejected,
  pending,
  approved,
  unknown
}
Status getStatusFromString(String statusString) {
  switch (statusString.toLowerCase()) {
    case 'تم الحل':
      return Status.solved;
    case 'قيد التنفيذ':
      return Status.inProgress;
    case 'مرفوض':
      return Status.rejected;
    case 'بانتظار الموافقة':
      return Status.pending;
    case 'تم التأكيد':
      return Status.approved;
    default:
      return Status.unknown;
  }
}
class StatusBox extends StatelessWidget {
  const StatusBox({super.key, required this.textStatus});

  final String textStatus;

  @override
  Widget build(BuildContext context) => StatusChip(status: textStatus);
}
