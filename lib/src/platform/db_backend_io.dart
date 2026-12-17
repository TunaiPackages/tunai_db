import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart' as path_provider;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Where a database lives and which factory opens it.
class DBLocation {
  const DBLocation(this.path, this.factory, {required this.usesFfi});
  final String path;
  final DatabaseFactory factory;
  final bool usesFfi;
}

String get dbPlatformName => Platform.operatingSystem;

bool get dbUsesFfi => Platform.isWindows || Platform.isAndroid;

/// iOS and macOS answer `PRAGMA journal_mode=WAL` through `execute` with a
/// "not an error" message that must be tolerated.
bool get dbIsApplePlatform => Platform.isIOS || Platform.isMacOS;

/// Resolves the database file and factory. [override] wins when given.
Future<DBLocation> resolveDBLocation(String dbName,
    {DatabaseFactory? override}) async {
  final useFFI = dbUsesFfi;
  String path;
  if (useFFI) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final databasePath = await path_provider.getApplicationSupportDirectory();
    path = p.join(databasePath.path, dbName);
  } else if (Platform.isIOS || Platform.isMacOS) {
    final databasePath = await path_provider.getLibraryDirectory();
    path = p.join(databasePath.path, dbName);
  } else {
    final databasePath = await getDatabasesPath();
    path = p.join(databasePath, dbName);
  }
  final factory = override ?? (useFFI ? databaseFactoryFfi : databaseFactory);
  return DBLocation(path, factory, usesFfi: useFFI);
}

/// Creates the folder that will hold a new database file.
Future<void> ensureDBDirectory(String path) async {
  await Directory(p.dirname(path)).create(recursive: true);
}
