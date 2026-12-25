/// New sort values after the element at [index] was moved there, by index.
/// [sorts] is already in the new order. Usually just that one element changes,
/// all of them only if its neighbours leave no room in between.
Map<int, double> resort(List<double> sorts, int index) {
  if (sorts.length < 2) return const {};
  final before = index == 0 ? null : sorts[index - 1];
  final after = index == sorts.length - 1 ? null : sorts[index + 1];
  final sort = switch ((before, after)) {
    (final a?, final b?) => (a + b) / 2,
    (final a?, _) => a + 1000,
    (_, final b) => b! - 1000,
  };
  if ((before == null || before < sort) && (after == null || sort < after)) {
    return {index: sort};
  }
  final first = sorts.reduce((a, b) => a < b ? a : b);
  return {for (var i = 0; i < sorts.length; i++) i: first + i * 1000};
}
