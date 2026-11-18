/// Short code shown in a group's bubble: "4to B" → "4B", "3.º B" → "3B",
/// "Matemática 5" → "M5", "Ciencias" → "CI".
String groupShortCode(String name) {
  final words = name
      .split(RegExp(r'[\s·\-_/.,º°]+'))
      .where((w) => w.isNotEmpty)
      .toList();
  if (words.isEmpty) return '?';
  if (words.length == 1) {
    final w = words.first;
    return (w.length <= 2 ? w : w.substring(0, 2)).toUpperCase();
  }
  return '${words[0][0]}${words[1][0]}'.toUpperCase();
}
