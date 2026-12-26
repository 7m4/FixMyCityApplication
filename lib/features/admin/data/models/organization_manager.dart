// نموذج مدير المؤسسة.
class OrganizationManager {
  const OrganizationManager(
    this.userId,
    this.fullName,
    this.phoneNumber,
    this.email,
  );

  final String userId;
  final String fullName;
  final String? phoneNumber;
  final String? email;

  factory OrganizationManager.fromJson(Map<String, dynamic> data) =>
      OrganizationManager(
        data['userId'].toString(),
        data['fullName']?.toString() ?? '',
        data['phoneNumber']?.toString(),
        data['email']?.toString(),
      );
}
