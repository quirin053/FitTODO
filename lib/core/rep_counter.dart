/// Counts how often something came near a sensor that only knows near and far.
class RepCounter {
  /// Unknown at first: whatever covers the sensor already does not count.
  bool? _near;
  int _last = 0;

  /// Takes a reading at [at] milliseconds, true if it completes one more.
  /// Quicker changes than any push-up are flicker.
  bool add({required bool near, required int at}) {
    final counts = near && _near == false && at - _last >= 500;
    _near = near;
    if (counts) _last = at;
    return counts;
  }
}
