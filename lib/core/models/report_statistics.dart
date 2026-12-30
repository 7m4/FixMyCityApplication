class ReportStatistics {
  final int totalReports;
  final int completedReports;
  final int rejectedReports;
  final int underreviewReports;
  final int inprogressReports;

  factory ReportStatistics.fromJson(Map<String, dynamic> value) {
    int readNumber(String key) => (value[key] as num?)?.toInt() ?? 0;

    return ReportStatistics(
      totalReports: readNumber('totalReports'),
      completedReports: readNumber('resolved'),
      rejectedReports: readNumber('rejected'),
      underreviewReports: readNumber('underReview'),
      inprogressReports: readNumber('newReports') + readNumber('inProgress'),
    );
  }

  const ReportStatistics({
    required this.totalReports,
    required this.completedReports,
    required this.rejectedReports,
    required this.underreviewReports,
    required this.inprogressReports,
  });
}
