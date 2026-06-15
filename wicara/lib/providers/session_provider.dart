import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../core/constants/app_constants.dart';
import '../models/session_log.dart';

class CurrentSession {
  final DateTime startedAt;
  int totalDrills;
  int successDrills;
  final List<String> syllables;

  CurrentSession({required this.startedAt})
      : totalDrills = 0,
        successDrills = 0,
        syllables = [];

  void recordDrill({required bool success, required String syllable}) {
    totalDrills++;
    if (success) successDrills++;
    if (!syllables.contains(syllable)) syllables.add(syllable);
  }
}

class SessionNotifier extends StateNotifier<CurrentSession?> {
  SessionNotifier() : super(null);

  final _uuid = const Uuid();

  void start() {
    state = CurrentSession(startedAt: DateTime.now());
  }

  void recordDrill({required bool success, required String syllable}) {
    final cur = state;
    if (cur == null) return;
    cur.recordDrill(success: success, syllable: syllable);
    state = cur;
  }

  Future<SessionLog?> end({required String exitType}) async {
    final cur = state;
    if (cur == null) return null;
    final duration = DateTime.now().difference(cur.startedAt).inSeconds;
    final log = SessionLog(
      id: _uuid.v4(),
      date: cur.startedAt,
      durationSeconds: duration,
      totalDrills: cur.totalDrills,
      successDrills: cur.successDrills,
      syllablesPracticed: List.unmodifiable(cur.syllables),
      exitType: exitType,
    );
    final box = Hive.box<SessionLog>(AppConstants.sessionsBoxName);
    await box.add(log);
    await _pruneOldSessions(box);
    state = null;
    return log;
  }

  Future<void> _pruneOldSessions(Box<SessionLog> box) async {
    final cutoff =
        DateTime.now().subtract(const Duration(days: AppConstants.maxDataRetentionDays));
    final keysToDelete = <dynamic>[];
    for (final entry in box.toMap().entries) {
      if (entry.value.date.isBefore(cutoff)) {
        keysToDelete.add(entry.key);
      }
    }
    if (keysToDelete.isNotEmpty) {
      await box.deleteAll(keysToDelete);
    }
  }
}

final sessionProvider =
    StateNotifierProvider<SessionNotifier, CurrentSession?>(
  (ref) => SessionNotifier(),
);
