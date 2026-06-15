class PhonemeResult {
  final bool isValid;
  final double confidence;
  final String detectedPhoneme;
  final double rmsAmplitude;
  final double dominantFrequency;

  const PhonemeResult({
    required this.isValid,
    required this.confidence,
    required this.detectedPhoneme,
    required this.rmsAmplitude,
    required this.dominantFrequency,
  });

  const PhonemeResult.empty()
      : isValid = false,
        confidence = 0,
        detectedPhoneme = '',
        rmsAmplitude = 0,
        dominantFrequency = 0;

  @override
  String toString() =>
      'PhonemeResult(valid: $isValid, conf: ${confidence.toStringAsFixed(2)}, '
      'phoneme: $detectedPhoneme, rms: ${rmsAmplitude.toStringAsFixed(4)}, '
      'freq: ${dominantFrequency.toStringAsFixed(0)}Hz)';
}
