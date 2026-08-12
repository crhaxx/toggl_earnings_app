import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/time_entry.dart';

class TogglApiException implements Exception {
  TogglApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class _TogglMe {
  const _TogglMe({
    required this.userId,
    required this.workspaceIds,
  });

  final int userId;
  final List<int> workspaceIds;
}

class TogglApiService {
  TogglApiService({http.Client? client}) : _client = client ?? http.Client();

  static const _apiBaseUrl = 'https://api.track.toggl.com/api/v9';
  /// Page-based detailed reports — more reliable than v3 cursor headers.
  static const _reportsV2BaseUrl =
      'https://api.track.toggl.com/reports/api/v2';

  /// `/me/time_entries` only allows roughly the last 3 months.
  static const _meEndpointMaxDays = 90;

  /// Reports v2 allows at most 1 year per request.
  static const _reportsMaxChunkDays = 365;

  static const _reportsMaxPagesPerChunk = 200;
  static const _userAgent = 'my_toggl_app';

  final http.Client _client;

  Future<List<TimeEntry>> fetchTimeEntries({
    required String apiToken,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    if (apiToken.trim().isEmpty) {
      throw TogglApiException('API token is not set.');
    }

    final authHeader = _authHeader(apiToken);
    final rangeDays = endDate.difference(startDate).inDays.abs();

    // Recent short windows: lightweight personal endpoint.
    if (rangeDays <= _meEndpointMaxDays) {
      try {
        return await _fetchFromMeTimeEntries(
          authHeader: authHeader,
          startDate: startDate,
          endDate: endDate,
        );
      } on TogglApiException catch (error) {
        final message = error.message.toLowerCase();
        if (error.statusCode != 400 ||
            !(message.contains('start_date') || message.contains('earlier'))) {
          rethrow;
        }
      }
    }

    // Longer history: Reports API v2 (page-based) across all workspaces.
    final me = await _fetchMe(authHeader);
    final chunks = _chunkRange(startDate, endDate, _reportsMaxChunkDays);
    final all = <TimeEntry>[];

    for (final workspaceId in me.workspaceIds) {
      for (final chunk in chunks) {
        final page = await _fetchFromReportsV2(
          authHeader: authHeader,
          workspaceId: workspaceId,
          userId: me.userId,
          startDate: chunk.$1,
          endDate: chunk.$2,
        );
        all.addAll(page);
      }
    }

    final unique = <int, TimeEntry>{};
    for (final entry in all) {
      unique[entry.id] = entry;
    }

    return unique.values.toList()
      ..sort((a, b) => b.start.compareTo(a.start));
  }

  Future<_TogglMe> _fetchMe(String authHeader) async {
    final meResponse = await _get(
      Uri.parse('$_apiBaseUrl/me'),
      authHeader: authHeader,
    );
    final meBody = _decodeJson(meResponse);
    if (meBody is! Map<String, dynamic>) {
      throw TogglApiException('Unexpected response from /me.');
    }

    final userId = (meBody['id'] as num?)?.toInt();
    final defaultWorkspace =
        (meBody['default_workspace_id'] as num?)?.toInt();
    if (userId == null) {
      throw TogglApiException('Could not resolve the Toggl user.');
    }

    final workspaceIds = <int>{};
    if (defaultWorkspace != null) workspaceIds.add(defaultWorkspace);

    try {
      final wsResponse = await _get(
        Uri.parse('$_apiBaseUrl/workspaces'),
        authHeader: authHeader,
      );
      final wsBody = _decodeJson(wsResponse);
      if (wsBody is List) {
        for (final item in wsBody.whereType<Map<String, dynamic>>()) {
          final id = (item['id'] as num?)?.toInt();
          if (id != null) workspaceIds.add(id);
        }
      }
    } on TogglApiException {
      // Keep at least the default workspace.
    }

    if (workspaceIds.isEmpty) {
      throw TogglApiException(
        'Could not resolve a workspace. Check your Toggl account.',
      );
    }

    return _TogglMe(
      userId: userId,
      workspaceIds: workspaceIds.toList(),
    );
  }

  Future<List<TimeEntry>> _fetchFromMeTimeEntries({
    required String authHeader,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final uri = Uri.parse('$_apiBaseUrl/me/time_entries').replace(
      queryParameters: {
        'start_date': _formatDateOnly(startDate),
        'end_date': _formatDateOnly(
          DateTime(endDate.year, endDate.month, endDate.day)
              .add(const Duration(days: 1)),
        ),
      },
    );

    final response = await _get(uri, authHeader: authHeader);
    final decoded = _decodeJson(response);
    if (decoded is! List) {
      throw TogglApiException('Unexpected response format from the Toggl API.');
    }

    return decoded
        .whereType<Map<String, dynamic>>()
        .map(TimeEntry.fromJson)
        .where((e) => e.durationSeconds > 0)
        .toList()
      ..sort((a, b) => b.start.compareTo(a.start));
  }

  /// Reports API v2 detailed report — uses numeric `page`, not cursors.
  Future<List<TimeEntry>> _fetchFromReportsV2({
    required String authHeader,
    required int workspaceId,
    required int userId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final entries = <TimeEntry>[];
    var page = 1;
    var totalCount = 1 << 30; // unknown until first response

    while (page <= _reportsMaxPagesPerChunk && entries.length < totalCount) {
      final uri = Uri.parse('$_reportsV2BaseUrl/details').replace(
        queryParameters: {
          'workspace_id': '$workspaceId',
          'since': _formatDateOnly(startDate),
          'until': _formatDateOnly(endDate),
          'user_agent': _userAgent,
          'page': '$page',
          'user_ids': '$userId',
          'order_field': 'date',
          'order_desc': 'off',
        },
      );

      final response = await _get(uri, authHeader: authHeader);
      final decoded = _decodeJson(response);
      if (decoded is! Map<String, dynamic>) {
        throw TogglApiException('Unexpected Reports API response format.');
      }

      totalCount = (decoded['total_count'] as num?)?.toInt() ?? 0;
      final perPage = (decoded['per_page'] as num?)?.toInt() ?? 50;
      final data = decoded['data'];
      if (data is! List || data.isEmpty) break;

      for (final item in data.whereType<Map<String, dynamic>>()) {
        final entry = TimeEntry.fromReportsV2(item);
        if (entry.durationSeconds > 0) {
          entries.add(entry);
        }
      }

      if (data.length < perPage) break;
      page++;
    }

    return entries;
  }

  List<(DateTime, DateTime)> _chunkRange(
    DateTime start,
    DateTime end,
    int maxDays,
  ) {
    final chunks = <(DateTime, DateTime)>[];
    var cursor = DateTime(start.year, start.month, start.day);
    final last = DateTime(end.year, end.month, end.day);

    while (!cursor.isAfter(last)) {
      final chunkEndCandidate = cursor.add(Duration(days: maxDays - 1));
      final chunkEnd =
          chunkEndCandidate.isAfter(last) ? last : chunkEndCandidate;
      chunks.add((cursor, chunkEnd));
      cursor = chunkEnd.add(const Duration(days: 1));
    }

    return chunks;
  }

  Future<http.Response> _get(
    Uri uri, {
    required String authHeader,
  }) {
    return _send(
      () => _client.get(
        uri,
        headers: {
          'Authorization': authHeader,
          'Accept': 'application/json',
        },
      ),
    );
  }

  Future<http.Response> _send(
    Future<http.Response> Function() request,
  ) async {
    late http.Response response;
    try {
      response = await request().timeout(const Duration(seconds: 60));
    } on Exception {
      throw TogglApiException(
        'Could not connect to the Toggl API. Check your network connection.',
      );
    }

    if (response.statusCode == 401 || response.statusCode == 403) {
      throw TogglApiException(
        'Invalid API token. Check your settings.',
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final detail = _extractErrorDetail(response.body);
      throw TogglApiException(
        detail == null
            ? 'Toggl API returned an error (${response.statusCode}).'
            : 'Toggl API returned an error (${response.statusCode}): $detail',
        statusCode: response.statusCode,
      );
    }

    return response;
  }

  dynamic _decodeJson(http.Response response) {
    if (response.body.trim().isEmpty) return [];
    return jsonDecode(response.body);
  }

  String _authHeader(String apiToken) {
    final credentials =
        base64Encode(utf8.encode('${apiToken.trim()}:api_token'));
    return 'Basic $credentials';
  }

  String _formatDateOnly(DateTime date) {
    final local = date.toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String? _extractErrorDetail(String body) {
    if (body.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map && decoded['error'] != null) {
        return decoded['error'].toString();
      }
      if (decoded is Map && decoded['message'] != null) {
        return decoded['message'].toString();
      }
      if (decoded is String) return decoded;
    } catch (_) {
      final plain = body
          .replaceAll(RegExp(r'<[^>]*>'), ' ')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
      if (plain.isEmpty) return null;
      return plain.length > 120 ? '${plain.substring(0, 120)}…' : plain;
    }
    return null;
  }

  void dispose() {
    _client.close();
  }
}
