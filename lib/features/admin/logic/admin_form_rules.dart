class AdminFormRules {
  AdminFormRules._();
  static String? requiredField(String? value) =>
      value == null || value.trim().isEmpty ? 'هذا الحقل مطلوب' : null;
  static String normalizeCode(String value) => value.trim().toUpperCase();
  static String? codeError(String code, Set<String> existingCodes) {
    if (!RegExp(r'^[A-Z0-9-]+$').hasMatch(code)) {
      return 'الرمز يجب أن يحتوي على حروف إنجليزية وأرقام وشرطة فقط';
    }
    if (existingCodes.any((existing) => normalizeCode(existing) == code)) {
      return 'هذا الرمز مستخدم مسبقاً، أدخل رمزاً فريداً';
    }
    return null;
  }
}
