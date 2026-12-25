/// A folder outside of the app that is shared with other programs.
library;

export 'folder_io.dart' if (dart.library.js_interop) 'folder_web.dart';
