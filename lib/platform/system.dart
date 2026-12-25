import 'dart:io';

import 'package:flutter/foundation.dart';

/// Browsers know no `Platform`, not even those on Android.
final isAndroid = !kIsWeb && Platform.isAndroid;
