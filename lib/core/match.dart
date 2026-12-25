/// How well [query] fits to [text], 0 is best and null does not fit. Every word
/// has to occur, in any order.
int? matchRank(String query, String text) {
  final name = text.toLowerCase(), wanted = query.trim().toLowerCase();
  if (name.startsWith(wanted)) return 0;
  final words = wanted.split(RegExp(r'\s+'));
  if (!words.every(name.contains)) return null;
  final starts = name.split(RegExp(r'[\s\-/„(]+'));
  return words.every((w) => starts.any((s) => s.startsWith(w))) ? 1 : 2;
}
