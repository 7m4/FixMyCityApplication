// منطق العمل ضمن مدير النظام؛ فصل العمليات عن بناء الواجهة.
class AdminFormRules {
  AdminFormRules._();
  static bool isGuid(String value) =>
      RegExp(
        r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
      ).hasMatch(value.trim()) &&
      value.trim() != '00000000-0000-0000-0000-000000000000';
  static String? requiredField(String? value) =>
      value == null || value.trim().isEmpty ? 'هذا الحقل مطلوب' : null;
  static String normalizeCode(String value) => value.trim().toUpperCase();
  static String? codeError(String code, Set<String> existingCodes) {
    if (!RegExp(r'^[A-Z0-9_-]+$').hasMatch(code)) {
      return 'الرمز يجب أن يحتوي على حروف إنجليزية وأرقام وشرطات فقط';
    }
    if (existingCodes.any((existing) => normalizeCode(existing) == code)) {
      return 'هذا الرمز مستخدم مسبقاً، أدخل رمزاً فريداً';
    }
    return null;
  }
}
