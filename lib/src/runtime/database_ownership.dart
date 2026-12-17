// Background ownership coordinates isolates and WorkManager engines on native
// platforms. The web build has a single engine and no background work.
export 'database_ownership_io.dart'
    if (dart.library.js_interop) 'database_ownership_web.dart';
