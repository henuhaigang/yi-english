export 'hive_init_native.dart'
    if (dart.library.html) 'hive_init_web.dart'
    if (dart.library.js_interop) 'hive_init_web.dart';
