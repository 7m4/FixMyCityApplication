// إحصائيات البلاغات كما يعيدها Backend.
class ReportStatistics {
  final int underReview;
  final int newReports;
  final int inProgress;
  final int resolved;
  final int rejected;

  const ReportStatistics({
    required this.underReview,
    required this.newReports,
    required this.inProgress,
    required this.resolved,
    required this.rejected,
  });

  int get totalReports =>
      underReview + newReports + inProgress + resolved + rejected;

  // أسماء توافقية مستخدمة في بعض عناصر الواجهة القديمة.
  int get completedReports => resolved;
  int get underreviewReports => underReview;
  int get inprogressReports => inProgress;

  factory ReportStatistics.fromJson(Map value) {
    int asInt(dynamic item) => item is num
        ? item.toInt()
        : int.tryParse(item?.toString() ?? '') ?? 0;

    return ReportStatistics(
      underReview: asInt(value['underReview']),
      newReports: asInt(value['newReports']),
      inProgress: asInt(value['inProgress']),
      resolved: asInt(value['resolved']),
      rejected: asInt(value['rejected']),
    );
  }
}
