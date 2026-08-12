class TimeEntry {
  const TimeEntry({
    required this.id,
    required this.description,
    required this.durationSeconds,
    required this.start,
    this.stop,
    this.projectId,
    this.tags = const [],
    this.billable = false,
  });

  final int id;
  final String description;
  final int durationSeconds;
  final DateTime start;
  final DateTime? stop;
  final int? projectId;
  final List<String> tags;
  final bool billable;

  /// Duration in hours (decimal).
  double get durationHours => durationSeconds / 3600.0;

  bool get isRunning => stop == null && durationSeconds < 0;

  factory TimeEntry.fromJson(Map<String, dynamic> json) {
    final start = DateTime.parse(json['start'] as String).toLocal();
    final stopRaw = json['stop'] as String?;
    final stop = stopRaw != null ? DateTime.parse(stopRaw).toLocal() : null;

    var duration = (json['duration'] as num?)?.toInt() ?? 0;

    // Running timer: duration is negative (unix start encoded as negative).
    if (duration < 0) {
      duration = DateTime.now().difference(start).inSeconds;
      if (duration < 0) duration = 0;
    }

    final tagsRaw = json['tags'];
    final tags = tagsRaw is List
        ? tagsRaw.map((e) => e.toString()).toList()
        : <String>[];

    return TimeEntry(
      id: (json['id'] as num).toInt(),
      description: (json['description'] as String?)?.trim().isNotEmpty == true
          ? (json['description'] as String).trim()
          : 'Bez popisu',
      durationSeconds: duration,
      start: start,
      stop: stop,
      projectId: (json['project_id'] as num?)?.toInt(),
      tags: tags,
      billable: json['billable'] as bool? ?? false,
    );
  }

  /// Maps an item from Reports API v2 `/details` (`dur` is milliseconds).
  factory TimeEntry.fromReportsV2(Map<String, dynamic> json) {
    final startRaw = json['start'] as String?;
    if (startRaw == null) {
      throw const FormatException('Report entry missing start');
    }

    final start = DateTime.parse(startRaw).toLocal();
    final endRaw = json['end'] as String?;
    final stop = endRaw != null ? DateTime.parse(endRaw).toLocal() : null;

    final durMs = (json['dur'] as num?)?.toInt() ?? 0;
    var seconds = durMs ~/ 1000;
    if (seconds <= 0 && stop != null) {
      seconds = stop.difference(start).inSeconds;
    }

    final tagsRaw = json['tags'];
    final tags = tagsRaw is List
        ? tagsRaw.map((e) => e.toString()).toList()
        : <String>[];

    return TimeEntry(
      id: (json['id'] as num?)?.toInt() ??
          Object.hash(start.millisecondsSinceEpoch, seconds),
      description: (json['description'] as String?)?.trim().isNotEmpty == true
          ? (json['description'] as String).trim()
          : 'Bez popisu',
      durationSeconds: seconds < 0 ? 0 : seconds,
      start: start,
      stop: stop,
      projectId: (json['pid'] as num?)?.toInt() ??
          (json['project_id'] as num?)?.toInt(),
      tags: tags,
      billable: json['is_billable'] as bool? ??
          json['billable'] as bool? ??
          false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'description': description,
        'duration': durationSeconds,
        'start': start.toIso8601String(),
        'stop': stop?.toIso8601String(),
        'project_id': projectId,
        'tags': tags,
        'billable': billable,
      };
}
