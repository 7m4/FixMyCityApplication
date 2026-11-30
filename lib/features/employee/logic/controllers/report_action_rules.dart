class ReportActionRules {
  ReportActionRules._();
  static bool requiresRejectionReason(String status) => status == 'مرفوض';
  static bool validStatusReason(String status, String reason) =>
      !requiresRejectionReason(status) || reason.trim().isNotEmpty;
  static bool validTransferReason(String reason) => reason.trim().isNotEmpty;
}
