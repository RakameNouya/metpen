class Syllable {
  final String text;
  final String audioLabel;
  final String imageEmoji;
  final int level;
  final String hintWord;

  const Syllable({
    required this.text,
    required this.audioLabel,
    required this.imageEmoji,
    required this.level,
    required this.hintWord,
  });
}

class SyllableLibrary {
  SyllableLibrary._();

  static const List<Syllable> level1 = [
    Syllable(text: 'A', audioLabel: 'A', imageEmoji: '🔥', level: 1, hintWord: 'api'),
    Syllable(text: 'I', audioLabel: 'I', imageEmoji: '🐟', level: 1, hintWord: 'ikan'),
    Syllable(text: 'U', audioLabel: 'U', imageEmoji: '🐛', level: 1, hintWord: 'ulat'),
    Syllable(text: 'E', audioLabel: 'E', imageEmoji: '🪣', level: 1, hintWord: 'ember'),
    Syllable(text: 'O', audioLabel: 'O', imageEmoji: '💊', level: 1, hintWord: 'obat'),
  ];

  static const List<Syllable> level2 = [
    Syllable(text: 'MA', audioLabel: 'MA', imageEmoji: '👁️', level: 2, hintWord: 'mata'),
    Syllable(text: 'PA', audioLabel: 'PA', imageEmoji: '🌅', level: 2, hintWord: 'pagi'),
    Syllable(text: 'BA', audioLabel: 'BA', imageEmoji: '👕', level: 2, hintWord: 'baju'),
    Syllable(text: 'NA', audioLabel: 'NA', imageEmoji: '📛', level: 2, hintWord: 'nama'),
    Syllable(text: 'DA', audioLabel: 'DA', imageEmoji: '🫀', level: 2, hintWord: 'dada'),
  ];

  static const List<Syllable> level3 = [
    Syllable(text: 'MAMA', audioLabel: 'MAMA', imageEmoji: '👩', level: 3, hintWord: 'mama'),
    Syllable(text: 'PAPA', audioLabel: 'PAPA', imageEmoji: '👨', level: 3, hintWord: 'papa'),
    Syllable(text: 'BUKU', audioLabel: 'BUKU', imageEmoji: '📖', level: 3, hintWord: 'buku'),
    Syllable(text: 'BOLA', audioLabel: 'BOLA', imageEmoji: '⚽', level: 3, hintWord: 'bola'),
    Syllable(text: 'MANA', audioLabel: 'MANA', imageEmoji: '🤔', level: 3, hintWord: 'mana'),
  ];

  static List<Syllable> get all => [...level1, ...level2, ...level3];

  static List<Syllable> byLevel(int level) {
    switch (level) {
      case 1:
        return level1;
      case 2:
        return level2;
      case 3:
        return level3;
      default:
        return level1;
    }
  }
}
