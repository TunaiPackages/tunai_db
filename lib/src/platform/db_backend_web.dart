import 'package:sqflite_common/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

/// Where a database lives and which factory opens it.
class DBLocation {
  const DBLocation(this.path, this.factory, {required this.usesFfi});
  final String path;
  final DatabaseFactory factory;
  final bool usesFfi;
}

String get dbPlatformName => 'web';

bool get dbUsesFfi => false;

bool get dbIsApplePlatform => false;

/// On web the database is a SQLite file kept in IndexedDB by a shared worker,
/// so tabs of the same site use one connection. The name is the path.
Future<DBLocation> resolveDBLocation(String dbName,
    {DatabaseFactory? override}) async {
  databaseFactory = databaseFactoryFfiWeb;
  return DBLocation(dbName, override ?? databaseFactoryFfiWeb, usesFfi: false);
}

/// IndexedDB has no folders.
Future<void> ensureDBDirectory(String path) async {}
