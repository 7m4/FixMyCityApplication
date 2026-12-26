// نموذج تجميعي لخيارات إنشاء البلاغ، مع تصدير النماذج المستقلة.
import 'issue_option.dart';
import 'organization_option.dart';

export 'issue_option.dart';
export 'organization_option.dart';

class CreationOptions {
  final List<OrganizationOption> organizations;
  final List<IssueOption> issues;
  final int? regionNo;

  const CreationOptions(this.organizations, this.issues, this.regionNo);

  CreationOptions forTransfer({
    int? currentOrganizationId,
    String? currentOrganizationName,
  }) {
    final eligible = organizations
        .where(
          (org) =>
              org.id != currentOrganizationId &&
              (currentOrganizationId != null ||
                  org.name != currentOrganizationName) &&
              issues.any((issue) => issue.organizationId == org.id),
        )
        .toList();
    final ids = eligible.map((org) => org.id).toSet();
    return CreationOptions(
      eligible,
      issues.where((issue) => ids.contains(issue.organizationId)).toList(),
      regionNo,
    );
  }
}
