class ReportStatistics {
  final int totalReports;
  final int completedReports;
  final int rejectedReports;
  final int underreviewReports;
  final int inprogressReports;

  factory ReportStatistics.fromJson(Map value) {
    return ReportStatistics(
      totalReports: value["totalReports"],
      completedReports: value["completedReports"],
      rejectedReports: value["rejectedReports"],
      underreviewReports: value["underreviewReports"],
      inprogressReports: value["inprogressReports"],
    );
  }

  ReportStatistics({
    required this.totalReports,
    required this.completedReports,
    required this.rejectedReports,
    required this.underreviewReports,
    required this.inprogressReports,
  });
}
