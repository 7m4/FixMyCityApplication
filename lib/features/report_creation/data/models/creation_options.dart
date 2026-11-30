class OrganizationOption {
  final int id;
  final String name;
  const OrganizationOption(this.id, this.name);
  factory OrganizationOption.fromJson(Map value) =>
      OrganizationOption((value['id'] as num).toInt(), value['name'].toString());
}

class IssueOption {
  final int id;
  final int organizationId;
  final String name;
  const IssueOption(this.id, this.organizationId, this.name);
  factory IssueOption.fromJson(Map value) => IssueOption(
      (value['id'] as num).toInt(),
      (value['organizationId'] as num).toInt(),
      value['name'].toString());
}

class CreationOptions {
  final List<OrganizationOption> organizations;
  final List<IssueOption> issues;
  const CreationOptions(this.organizations, this.issues);
}

