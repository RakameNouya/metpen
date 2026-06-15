class ProgressEntry {
  final DateTime date;
  final int totalDrills;
  final int successDrills;
  final int durationSeconds;
  final Set<String> syllablesMastered;

  ProgressEntry({
    required this.date,
    required this.totalDrills,
    required this.successDrills,
    required this.durationSeconds,
    required this.syllablesMastered,
  });

  double get successRate =>
      totalDrills == 0 ? 0 : successDrills / totalDrills;
}
