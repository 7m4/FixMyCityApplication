// نموذج المؤسسة المتاحة لإنشاء البلاغ أو تحويله.
class OrganizationOption {
  final int id;
  final String name;
  final String? description;

  const OrganizationOption(this.id, this.name, {this.description});

  factory OrganizationOption.fromJson(Map value) => OrganizationOption(
    (value['id'] as num).toInt(),
    value['name'].toString(),
    description: value['description']?.toString(),
  );
}
