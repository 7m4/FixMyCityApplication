// منطق العمل ضمن مسؤول المؤسسة؛ فصل العمليات عن بناء الواجهة.
import 'package:fix_my_city_application/features/employee/data/employee_reports_data.dart';

class EmployeeReportActions {
  EmployeeReportActions._();
  static void updateStatus(SampleReport report, String newStatus, String notes, String rejectionReason) {
                                  report.status = newStatus;
                                  report.lastUpdated = 'تم التحديث الآن';
                                  report.actionHistory.add(
                                    'تم تحديث الحالة إلى: $newStatus',
                                  );
                                  if (notes.isNotEmpty) {
                                    report.actionHistory.add(
                                      'ملاحظات المعالجة: $notes',
                                    );
                                  }
                                  if (rejectionReason.isNotEmpty) {
                                    report.actionHistory.add(
                                      'سبب الرفض: $rejectionReason',
                                    );
                                  }
  }
  static void transfer(SampleReport report, String department, String reason, String notes) {
                                      report.department = department;
                                      report.lastUpdated = 'تم التحويل الآن';
                                      report.actionHistory.add(
                                        'تم تحويل البلاغ إلى $department. السبب: $reason',
                                      );
                                      if (notes.isNotEmpty) {
                                        report.actionHistory.add(
                                          'ملاحظات التحويل: $notes',
                                        );
                                      }
  }
}
