import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../core/constants/app_constants.dart';
import '../models/progress_entry.dart';
import '../models/session_log.dart';

final allSessionsProvider = Provider<List<SessionLog>>((ref) {
  final box = Hive.box<SessionLog>(AppConstants.sessionsBoxName);
  final logs = box.values.toList()
    ..sort((a, b) => b.date.compareTo(a.date));
  return logs;
});

final weeklyProgressProvider = Provider<List<ProgressEntry>>((ref) {
  final logs = ref.watch(allSessionsProvider);
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final start = today.subtract(const Duration(days: 6));

  final buckets = <DateTime, ProgressEntry>{};
  for (int i = 0; i < 7; i++) {
    final d = start.add(Duration(days: i));
    buckets[d] = ProgressEntry(
      date: d,
      totalDrills: 0,
      successDrills: 0,
      durationSeconds: 0,
      syllablesMastered: <String>{},
    );
  }

  for (final log in logs) {
    final logDay = DateTime(log.date.year, log.date.month, log.date.day);
    final entry = buckets[logDay];
    if (entry == null) continue;
    buckets[logDay] = ProgressEntry(
      date: logDay,
      totalDrills: entry.totalDrills + log.totalDrills,
      successDrills: entry.successDrills + log.successDrills,
      durationSeconds: entry.durationSeconds + log.durationSeconds,
      syllablesMastered: {
        ...entry.syllablesMastered,
        ...log.syllablesPracticed,
      },
    );
  }

  return buckets.values.toList()..sort((a, b) => a.date.compareTo(b.date));
});

class ProgressStats {
  final int totalSessions;
  final int totalDurationSeconds;
  final int totalDrills;
  final int totalSuccessDrills;
  final Set<String> syllablesMastered;

  const ProgressStats({
    required this.totalSessions,
    required this.totalDurationSeconds,
    required this.totalDrills,
    required this.totalSuccessDrills,
    required this.syllablesMastered,
  });

  String get formattedDuration {
    final mins = totalDurationSeconds ~/ 60;
    final secs = totalDurationSeconds % 60;
    if (mins == 0) return '${secs}d';
    return '${mins}m ${secs}d';
  }

  double get successRate =>
      totalDrills == 0 ? 0 : totalSuccessDrills / totalDrills;
}

final progressStatsProvider = Provider<ProgressStats>((ref) {
  final logs = ref.watch(allSessionsProvider);
  int totalDuration = 0;
  int totalDrills = 0;
  int totalSuccess = 0;
  final mastered = <String>{};
  for (final log in logs) {
    totalDuration += log.durationSeconds;
    totalDrills += log.totalDrills;
    totalSuccess += log.successDrills;
    mastered.addAll(log.syllablesPracticed);
  }
  return ProgressStats(
    totalSessions: logs.length,
    totalDurationSeconds: totalDuration,
    totalDrills: totalDrills,
    totalSuccessDrills: totalSuccess,
    syllablesMastered: mastered,
  );
});
