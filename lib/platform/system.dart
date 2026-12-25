import 'dart:io';

import 'package:flutter/foundation.dart';

/// Browsers know no `Platform`, not even those on Android.
final isAndroid = !kIsWeb && Platform.isAndroid;

/// Addresses of this app on Android. The development version has its own, so
/// that NFC tags still open the real one. Also set in build.gradle.kts.
const appScheme = kReleaseMode ? 'fittodo' : 'fittodo-dev';
