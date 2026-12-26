// Repository مسؤول المؤسسة: استعلامات البلاغات وإجراءات التكرار والتحويل والحالة.
import 'package:fix_my_city_application/core/network/api_client.dart';

class OrganizationReportRepository {
  const OrganizationReportRepository();

  static final Map<String, Future<Map<String, dynamic>>> _detailsCache = {};
  ApiClient get _api => ApiClient.instance;
  String _path(String id) => '/api/Reports/${Uri.encodeComponent(id)}';

  Future<List<Map<String, dynamic>>> list({
    int page = 1,
    int size = 20,
    int? status,
    int? issueTypeId,
    List<int>? issueTypeIds,
  }) async {
    final selectedIds = (issueTypeIds ?? <int>[])
        .where((id) => id > 0)
        .toSet()
        .toList()
      ..sort();

    // Backend currently accepts one IssueTypeId per request.
    if (selectedIds.length <= 1) {
      final rows = await _listPage(
        page: page,
        size: size,
        status: status,
        issueTypeId: selectedIds.isEmpty ? issueTypeId : selectedIds.first,
      );
      return _enrichNames(rows);
    }

    // Fetch the first page*size records for each selected type, then merge
    // and paginate globally so "show more" remains correctly ordered.
    final requests = await Future.wait(
      selectedIds.map((id) => _listPage(
        page: 1,
        size: page * size,
        status: status,
        issueTypeId: id,
      )),
    );

    final byId = <String, Map<String, dynamic>>{};
    for (final rows in requests) {
      for (final row in rows) {
        final id = row['id']?.toString();
        if (id != null && id.isNotEmpty) byId[id] = row;
      }
    }

    final merged = byId.values.toList()
      ..sort((a, b) {
        final aDate = DateTime.tryParse('${a['createdAt']}');
        final bDate = DateTime.tryParse('${b['createdAt']}');
        if (aDate == null && bDate == null) return 0;
        if (aDate == null) return 1;
        if (bDate == null) return -1;
        return bDate.compareTo(aDate);
      });

    final pageRows = merged.skip((page - 1) * size).take(size).toList();
    return _enrichNames(pageRows);
  }

  Future<List<Map<String, dynamic>>> _listPage({
    required int page,
    required int size,
    int? status,
    int? issueTypeId,
  }) async {
    final result = await _api.get('/api/Reports/organization', query: {
      'pageNumber': '$page',
      'pageSize': '$size',
      if (status != null) 'status': '$status',
      if (issueTypeId != null) 'issueTypeId': '$issueTypeId',
    });
    return _items(result['data']);
  }

  Future<Map<String, dynamic>> details(String id) async {
    final cached = _detailsCache.putIfAbsent(id, () => _fetchDetails(id));
    try {
      return await cached;
    } catch (_) {
      _detailsCache.remove(id);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> _fetchDetails(String id) async {
    final result = await _api.get(
      '/api/Reports/organization/${Uri.encodeComponent(id)}',
    );
    final data = result['data'];
    if (data is! Map) throw const ApiException('تعذر قراءة تفاصيل البلاغ.');
    return Map<String, dynamic>.from(data);
  }

  // قائمة المؤسسة تعيد معرفات الأنواع والمؤسسات؛ endpoint التفاصيل يعيد الأسماء.
  // نجلب التفاصيل بعدد متزامن محدود ونخزنها مؤقتاً لتجنب الطلبات المتكررة.
  Future<List<Map<String, dynamic>>> _enrichNames(
    List<Map<String, dynamic>> rows,
  ) async {
    final result = <Map<String, dynamic>>[];
    for (var start = 0; start < rows.length; start += 5) {
      final batch = rows.skip(start).take(5);
      final enriched = await Future.wait(batch.map((row) async {
        final id = row['id']?.toString();
        if (id == null || id.isEmpty) return row;
        final hasIssueName = row['issueTypeName'] is String &&
            int.tryParse(row['issueTypeName'].toString()) == null;
        final hasOrganizationName = row['organizationName'] is String &&
            int.tryParse(row['organizationName'].toString()) == null;
        final hasLocation = row['latitude'] != null && row['longitude'] != null;
        final hasDescription = row['description'] is String;
        if (hasIssueName && hasOrganizationName && hasLocation && hasDescription) {
          return row;
        }
        try {
          final data = await details(id);
          final issueName = data['issueTypeName'] ?? data['issueType'];
          final organizationName =
              data['organizationName'] ?? data['organization'];
          return {
            ...row,
            if (issueName != null && int.tryParse(issueName.toString()) == null)
              'issueTypeName': issueName.toString(),
            if (organizationName != null &&
                int.tryParse(organizationName.toString()) == null)
              'organizationName': organizationName.toString(),
            if (data['description'] != null)
              'description': data['description'],
            if (data['latitude'] != null) 'latitude': data['latitude'],
            if (data['longitude'] != null) 'longitude': data['longitude'],
            if (data['updatedAt'] != null) 'updatedAt': data['updatedAt'],
          };
        } catch (_) {
          return row;
        }
      }));
      result.addAll(enriched);
    }
    return result;
  }

  Future<List<Map<String, dynamic>>> history(String id) async =>
      _items((await _api.get('/api/Reports/organization/${Uri.encodeComponent(id)}/history'))['data']);

  Future<List<Map<String, dynamic>>> duplicates(String id) async =>
      _items((await _api.get('${_path(id)}/duplicates'))['data']);

  Future<List<Map<String, dynamic>>> potentialDuplicates(String id) async {
    final data = (await _api.get('${_path(id)}/potential-duplicates'))['data'];
    if (data is! Map) throw const ApiException('تعذر قراءة البلاغات المحتملة.');
    return _items(data['potentialReport']);
  }

  Future<void> review(String id, String parentId, bool duplicate) async {
    await _api.post(
      '${_path(id)}/duplication/${Uri.encodeComponent(parentId)}/confirmation',
      body: {'report1': id, 'report2': parentId, 'isDuplicate': duplicate},
    );
    _detailsCache.remove(id);
    _detailsCache.remove(parentId);
  }

  Future<void> unlink(String id, String notes) async {
    await _api.patch(
      '${_path(id)}/duplication/unlink',
      body: {'reportId': id, 'notes': notes.trim()},
    );
    _detailsCache.remove(id);
  }

  Future<void> updateStatus(String id, int status, String notes) async {
    if (!const [0, 1, 3, 4, 5].contains(status) || (status == 5 && notes.trim().isEmpty)) {
      throw const ApiException('الحالة أو سبب الرفض غير صالح.');
    }
    await _api.patch('${_path(id)}/status', body: {'status': status, 'notes': notes.trim()});
    _detailsCache.remove(id);
  }

  Future<void> transfer(String id, int organizationId, int issueTypeId, String notes) async {
    await _api.patch('${_path(id)}/transfer', body: {'reportId': id, 'organizationId': organizationId, 'issueTypeId': issueTypeId, 'notes': notes.trim()});
    _detailsCache.remove(id);
  }

  List<Map<String, dynamic>> _items(dynamic data) {
    if (data is! List || data.any((item) => item is! Map)) {
      throw const ApiException('تعذر قراءة قائمة البلاغات.');
    }
    return data.map((item) => Map<String, dynamic>.from(item as Map)).toList();
  }
}
