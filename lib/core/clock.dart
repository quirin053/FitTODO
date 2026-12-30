/// Hybrid logical clock. Stamps are fixed-width strings, so comparing them as
/// text orders them by time, then counter, then device.
class Clock {
  Clock(this.device, {this.last = '', DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final String device;
  final DateTime Function() _now;

  /// Highest stamp written or seen so far.
  String last;

  /// UTC milliseconds.
  int get now => _now().millisecondsSinceEpoch;

  String next() {
    final now = this.now;
    return last = last.isEmpty || _millis(last) < now
        ? stamp(now)
        : after(last);
  }

  void observe(String other) {
    if (other.compareTo(last) > 0) last = other;
  }

  String stamp(int millis, [int counter = 0]) =>
      _pad(millis, 9) + _pad(counter, 3) + device;

  /// The smallest stamp of this device that is newer than [other].
  String after(String other) {
    final counter = int.parse(other.substring(9, 12), radix: 36) + 1;
    return counter < 46656
        ? stamp(_millis(other), counter)
        : stamp(_millis(other) + 1);
  }

  /// When [stamp] was given, in UTC milliseconds.
  static int timeOf(String stamp) => stamp.isEmpty ? 0 : _millis(stamp);

  static int _millis(String s) => int.parse(s.substring(0, 9), radix: 36);
  static String _pad(int n, int width) =>
      n.toRadixString(36).padLeft(width, '0');
}
