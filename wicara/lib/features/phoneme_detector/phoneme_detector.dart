import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import '../../core/constants/app_constants.dart';
import 'phoneme_result.dart';

class _DetectInput {
  final String filePath;
  final String targetSyllable;
  const _DetectInput(this.filePath, this.targetSyllable);
}

class PhonemeDetector {
  PhonemeDetector._();

  static Future<PhonemeResult> detectFromFile({
    required String filePath,
    required String targetSyllable,
  }) async {
    try {
      return await Isolate.run(
        () => _runDetection(_DetectInput(filePath, targetSyllable)),
      );
    } catch (_) {
      return const PhonemeResult.empty();
    }
  }

  static PhonemeResult _runDetection(_DetectInput input) {
    final file = File(input.filePath);
    if (!file.existsSync()) return const PhonemeResult.empty();

    final bytes = file.readAsBytesSync();
    final samples = _decodeToPcm16(bytes);
    if (samples.isEmpty) return const PhonemeResult.empty();

    final rms = _computeRms(samples);
    if (rms < AppConstants.phonemeDetectionThreshold) {
      return PhonemeResult(
        isValid: false,
        confidence: 0,
        detectedPhoneme: '',
        rmsAmplitude: rms,
        dominantFrequency: 0,
      );
    }

    final dominantFreq = _estimateDominantFrequency(samples, 16000);
    final burst = _detectInitialBurst(samples);
    final detected = _matchPhoneme(
      target: input.targetSyllable.toUpperCase(),
      dominantFreq: dominantFreq,
      hasBurst: burst,
      rms: rms,
    );

    return PhonemeResult(
      isValid: detected.isValid,
      confidence: detected.confidence,
      detectedPhoneme: detected.phoneme,
      rmsAmplitude: rms,
      dominantFrequency: dominantFreq,
    );
  }

  static Int16List _decodeToPcm16(Uint8List bytes) {
    int offset = 0;
    if (bytes.length > 44 && bytes[0] == 0x52 && bytes[1] == 0x49) {
      offset = 44;
    }
    if (bytes.length - offset < 2) return Int16List(0);
    final usable = bytes.length - offset;
    final sampleCount = usable ~/ 2;
    final samples = Int16List(sampleCount);
    final bd = ByteData.sublistView(bytes, offset);
    for (int i = 0; i < sampleCount; i++) {
      samples[i] = bd.getInt16(i * 2, Endian.little);
    }
    return samples;
  }

  static double _computeRms(Int16List samples) {
    if (samples.isEmpty) return 0;
    double sum = 0;
    for (int i = 0; i < samples.length; i++) {
      final v = samples[i] / 32768.0;
      sum += v * v;
    }
    return math.sqrt(sum / samples.length);
  }

  static double _estimateDominantFrequency(Int16List samples, int sampleRate) {
    if (samples.length < 64) return 0;

    int crossings = 0;
    int prev = samples[0];
    for (int i = 1; i < samples.length; i++) {
      final cur = samples[i];
      if ((prev >= 0 && cur < 0) || (prev < 0 && cur >= 0)) {
        crossings++;
      }
      prev = cur;
    }
    final durationSec = samples.length / sampleRate;
    if (durationSec <= 0) return 0;
    return (crossings / 2) / durationSec;
  }

  static bool _detectInitialBurst(Int16List samples) {
    if (samples.isEmpty) return false;
    final window = math.min(samples.length, (samples.length * 0.15).floor());
    if (window < 16) return false;

    double headEnergy = 0;
    for (int i = 0; i < window; i++) {
      final v = samples[i] / 32768.0;
      headEnergy += v * v;
    }
    headEnergy = math.sqrt(headEnergy / window);

    double totalEnergy = 0;
    for (int i = 0; i < samples.length; i++) {
      final v = samples[i] / 32768.0;
      totalEnergy += v * v;
    }
    totalEnergy = math.sqrt(totalEnergy / samples.length);

    if (totalEnergy < 1e-6) return false;
    return headEnergy > totalEnergy * 1.4;
  }

  static _Match _matchPhoneme({
    required String target,
    required double dominantFreq,
    required bool hasBurst,
    required double rms,
  }) {
    if (target.isEmpty) {
      return const _Match(false, 0, '');
    }

    final firstChar = target[0];
    final consonants = {'M', 'P', 'B', 'N', 'D'};

    String vowelToCheck = firstChar;
    bool requiresBurst = false;

    if (consonants.contains(firstChar)) {
      requiresBurst = true;
      vowelToCheck = target.length > 1 ? target[1] : 'A';
    }

    final vowelScore = _scoreVowel(vowelToCheck, dominantFreq);
    final burstScore = requiresBurst ? (hasBurst ? 1.0 : 0.4) : 1.0;
    final loudnessScore = (rms / 0.05).clamp(0.0, 1.0);

    final confidence =
        (vowelScore * 0.55 + burstScore * 0.25 + loudnessScore * 0.20)
            .clamp(0.0, 1.0);

    final isValid = confidence >= 0.45;

    return _Match(isValid, confidence, isValid ? target : vowelToCheck);
  }

  static double _scoreVowel(String vowel, double freq) {
    if (freq <= 0) return 0;
    final ranges = <String, List<double>>{
      'A': [400, 1100],
      'I': [200, 500],
      'U': [200, 500],
      'E': [300, 800],
      'O': [250, 700],
    };
    final range = ranges[vowel];
    if (range == null) return 0.5;
    final lo = range[0];
    final hi = range[1];
    if (freq >= lo && freq <= hi) return 1.0;
    final mid = (lo + hi) / 2;
    final span = (hi - lo);
    final dist = (freq - mid).abs();
    final norm = (dist / span).clamp(0.0, 2.0);
    return (1.0 - norm * 0.5).clamp(0.0, 1.0);
  }
}

class _Match {
  final bool isValid;
  final double confidence;
  final String phoneme;
  const _Match(this.isValid, this.confidence, this.phoneme);
}
