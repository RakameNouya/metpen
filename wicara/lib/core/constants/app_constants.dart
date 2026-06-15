class AppConstants {
  AppConstants._();

  static const String appName = 'WICARA';
  static const String appTagline = 'Wahana Interaktif untuk Capaian Artikulasi';

  static const String sessionsBoxName = 'sessions';
  static const String settingsBoxName = 'settings';
  static const String syllablesBoxName = 'syllables';

  static const String settingsKeyPin = 'parental_pin';
  static const String settingsKeyChildName = 'child_name';
  static const String settingsKeyHandoffPrompts = 'handoff_prompts';
  static const String settingsKeyOnboarded = 'has_onboarded';

  static const String defaultPin = '1234';
  static const String defaultChildName = 'Kian';

  static const int maxSessionMinutes = 15;
  static const int maxDataRetentionDays = 90;
  static const int drillRecordingSeconds = 3;
  static const int maxDrillsPerSession = 3;
  static const int parentalGateCooldownSeconds = 30;

  static const double phonemeDetectionThreshold = 0.015;
}
