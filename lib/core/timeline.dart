import 'dart:math';

/// Something on the axis of a day, in UTC milliseconds. [lane] of [lanes] says
/// where it stands beside what happened at the same time.
typedef Slot<T> = ({T item, int from, int to, int lane, int lanes});

/// Puts [items] side by side where they overlap. What is shorter than [least]
/// takes that much room, otherwise nobody could read it.
List<Slot<T>> layOut<T>(
  Iterable<T> items, {
  required (int from, int to) Function(T) span,
  required int least,
}) {
  final sorted = [
    for (final i in items) (item: i, from: span(i).$1, to: span(i).$2),
  ]..sort((a, b) => a.from != b.from ? a.from - b.from : b.to - a.to);
  final result = <Slot<T>>[];
  // Those that touch each other, directly or through others.
  var group = <({T item, int from, int to, int lane})>[];
  // Where each lane is free again.
  var ends = <int>[];
  void close() {
    result.addAll([
      for (final (:item, :from, :to, :lane) in group)
        (item: item, from: from, to: to, lane: lane, lanes: ends.length),
    ]);
    group = [];
    ends = [];
  }

  for (final (:item, :from, :to) in sorted) {
    if (ends.isNotEmpty && ends.reduce(max) <= from) close();
    var lane = ends.indexWhere((end) => end <= from);
    if (lane < 0) {
      lane = ends.length;
      ends.add(0);
    }
    ends[lane] = max(to, from + least);
    group.add((item: item, from: from, to: to, lane: lane));
  }
  close();
  return result;
}

/// What none of [spans] covers between [from] and [to].
List<(int from, int to)> gapsIn(
  Iterable<(int from, int to)> spans,
  int from,
  int to,
) {
  final result = <(int, int)>[];
  var at = from;
  for (final (start, end) in [...spans]..sort((a, b) => a.$1 - b.$1)) {
    if (end <= start) continue;
    if (start > at) result.add((at, min(start, to)));
    at = max(at, end);
    if (at >= to) break;
  }
  if (at < to) result.add((at, to));
  return [
    for (final g in result)
      if (g.$2 > g.$1) g,
  ];
}

/// When an entry took place. One that was entered by hand often has only a
/// length of [seconds]. It cannot have ended after it was [written], so then
/// its time was the end.
(int from, int to) spanOf(
  int startedAt,
  int endedAt,
  double seconds,
  int? written,
) {
  final length = (seconds * 1000).round();
  // Pauses make it longer than what was counted.
  if (endedAt - startedAt >= length) return (startedAt, endedAt);
  final end = startedAt + length;
  // Somebody may round up a little.
  return written != null && end > written + 60000
      ? (endedAt - length, endedAt)
      : (startedAt, end);
}
