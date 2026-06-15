import 'package:flutter_tts/flutter_tts.dart';

class AudioUtils {
  AudioUtils._();

  static FlutterTts? _tts;

  static Future<FlutterTts> getTts() async {
    if (_tts != null) return _tts!;
    final tts = FlutterTts();
    await tts.setLanguage('id-ID');
    await tts.setSpeechRate(0.45);
    await tts.setPitch(1.05);
    await tts.setVolume(1.0);
    _tts = tts;
    return tts;
  }

  static Future<void> speak(String text) async {
    final tts = await getTts();
    await tts.stop();
    await tts.speak(text);
  }

  static Future<void> stop() async {
    await _tts?.stop();
  }

  static Future<void> dispose() async {
    await _tts?.stop();
    _tts = null;
  }
}
