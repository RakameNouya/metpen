import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../core/constants/app_constants.dart';

class SettingsState {
  final String childName;
  final String pin;
  final bool hasOnboarded;
  final List<String> handoffPrompts;

  const SettingsState({
    required this.childName,
    required this.pin,
    required this.hasOnboarded,
    required this.handoffPrompts,
  });

  SettingsState copyWith({
    String? childName,
    String? pin,
    bool? hasOnboarded,
    List<String>? handoffPrompts,
  }) =>
      SettingsState(
        childName: childName ?? this.childName,
        pin: pin ?? this.pin,
        hasOnboarded: hasOnboarded ?? this.hasOnboarded,
        handoffPrompts: handoffPrompts ?? this.handoffPrompts,
      );
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier()
      : super(const SettingsState(
          childName: AppConstants.defaultChildName,
          pin: AppConstants.defaultPin,
          hasOnboarded: false,
          handoffPrompts: _defaultPrompts,
        )) {
    _load();
  }

  static const List<String> _defaultPrompts = [
    '🦒 Jerapah tadi bilang apa?',
    '🌟 Bintang berapa yang kamu dapat?',
    '🏠 Besok mau main apa lagi?',
  ];

  Box get _box => Hive.box(AppConstants.settingsBoxName);

  Future<void> _load() async {
    final box = _box;
    state = SettingsState(
      childName: box.get(AppConstants.settingsKeyChildName,
          defaultValue: AppConstants.defaultChildName) as String,
      pin: box.get(AppConstants.settingsKeyPin,
          defaultValue: AppConstants.defaultPin) as String,
      hasOnboarded:
          box.get(AppConstants.settingsKeyOnboarded, defaultValue: false)
              as bool,
      handoffPrompts: (box.get(AppConstants.settingsKeyHandoffPrompts,
              defaultValue: _defaultPrompts) as List)
          .cast<String>(),
    );
  }

  Future<void> setChildName(String name) async {
    await _box.put(AppConstants.settingsKeyChildName, name);
    state = state.copyWith(childName: name);
  }

  Future<void> setPin(String pin) async {
    await _box.put(AppConstants.settingsKeyPin, pin);
    state = state.copyWith(pin: pin);
  }

  Future<void> markOnboarded() async {
    await _box.put(AppConstants.settingsKeyOnboarded, true);
    state = state.copyWith(hasOnboarded: true);
  }

  Future<void> setHandoffPrompts(List<String> prompts) async {
    await _box.put(AppConstants.settingsKeyHandoffPrompts, prompts);
    state = state.copyWith(handoffPrompts: prompts);
  }

  bool verifyPin(String input) => input == state.pin;
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, SettingsState>(
  (ref) => SettingsNotifier(),
);
