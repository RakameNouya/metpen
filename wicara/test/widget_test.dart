import 'package:flutter_test/flutter_test.dart';

import 'package:wicara/features/phoneme_detector/phoneme_result.dart';
import 'package:wicara/models/syllable.dart';

void main() {
  test('PhonemeResult.empty has zero confidence', () {
    const r = PhonemeResult.empty();
    expect(r.isValid, false);
    expect(r.confidence, 0);
  });

  test('SyllableLibrary has expected count per level', () {
    expect(SyllableLibrary.level1.length, 5);
    expect(SyllableLibrary.level2.length, 5);
    expect(SyllableLibrary.level3.length, 5);
    expect(SyllableLibrary.all.length, 15);
  });
}
