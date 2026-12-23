import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';

import 'package:fix_my_city_application/features/report_creation/data/models/creation_options.dart';
import 'package:fix_my_city_application/features/report_creation/data/models/report_draft.dart';

void main() {
  const location = LatLng(31.95, 35.91);
  const roads = OrganizationOption(1, 'Roads');
  const waste = OrganizationOption(2, 'Waste');
  const pothole = IssueOption(1, 1, 'Pothole');
  const trash = IssueOption(2, 2, 'Trash');
  const options = CreationOptions([roads, waste], [pothole, trash]);

  ReportDraft completeDraft() {
    return ReportDraft()
      ..confirmLocation(location)
      ..selectOrganization(roads, options)
      ..issue = pothole
      ..photo = XFile('report.jpg')
      ..description = 'Large pothole';
  }

  test('all fields are retained if the same location and organization are confirmed', () {
    final draft = completeDraft();
    draft.confirmLocation(const LatLng(31.95, 35.91));
    draft.selectOrganization(roads, options);
    expect(draft.isComplete, isTrue);
    expect(draft.issue, pothole);
    expect(draft.photo?.path, 'report.jpg');
    expect(draft.description, 'Large pothole');
  });

  test('changing location clears dependent choices but preserves photo and description', () {
    final draft = completeDraft();
    draft.confirmLocation(const LatLng(32, 36));
    expect(draft.organization, isNull);
    expect(draft.options, isNull);
    expect(draft.issue, isNull);
    expect(draft.photo?.path, 'report.jpg');
    expect(draft.description, 'Large pothole');
    expect(draft.isComplete, isFalse);
  });

  test('changing organization clears issue and keeps later fields', () {
    final draft = completeDraft();
    draft.selectOrganization(waste, options);
    expect(draft.issue, isNull);
    expect(draft.photo?.path, 'report.jpg');
    expect(draft.description, 'Large pothole');
    expect(draft.isComplete, isFalse);
    draft.issue = trash;
    expect(draft.isComplete, isTrue);
  });

  test('issue must belong to selected organization and image is required', () {
    final draft = completeDraft()..issue = trash;
    expect(draft.isComplete, isFalse);
    draft.issue = pothole;
    draft.photo = null;
    expect(draft.isComplete, isFalse);
  });
}
