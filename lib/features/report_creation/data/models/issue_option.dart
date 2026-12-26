// نموذج نوع المشكلة المتاح لإنشاء البلاغ أو تحويله.
class IssueOption {
  final int id;
  final int organizationId;
  final String name;
  final String? description;

  const IssueOption(
    this.id,
    this.organizationId,
    this.name, {
    this.description,
  });

  factory IssueOption.fromJson(Map value) => IssueOption(
    (value['id'] as num).toInt(),
    (value['organizationId'] as num).toInt(),
    value['name'].toString(),
    description: value['description']?.toString(),
  );
}
