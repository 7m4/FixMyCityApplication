class ReportStatistics {
  final int totalReports;
  final int completedReports;
  final int rejectedReports;
  final int underreviewReports;
  final int inprogressReports;

  const ReportStatistics({
    required this.totalReports,
    required this.completedReports,
    required this.rejectedReports,
    required this.underreviewReports,
    required this.inprogressReports,
  });

  factory ReportStatistics.fromJson(Map value) {
    int asInt(dynamic item) => item is num
        ? item.toInt()
        : int.tryParse(item?.toString() ?? '') ?? 0;

    return ReportStatistics(
      totalReports: asInt(value['totalReports']),
      completedReports: asInt(value['completedReports']),
      rejectedReports: asInt(value['rejectedReports']),
      underreviewReports: asInt(value['underreviewReports']),
      inprogressReports: asInt(value['inprogressReports']),
    );
  }
}
