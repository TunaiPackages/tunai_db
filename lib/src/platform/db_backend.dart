// Picks where and how the database file is opened. Native platforms keep
// their original file-based backends; the web build runs SQLite as WASM in a
// worker and stores the file in IndexedDB.
export 'db_backend_io.dart'
    if (dart.library.js_interop) 'db_backend_web.dart';
