import 'package:flutter/widgets.dart';
import 'status_chip.dart';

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
Widget StatusBox({required String textStatus}) => StatusChip(status: textStatus);
