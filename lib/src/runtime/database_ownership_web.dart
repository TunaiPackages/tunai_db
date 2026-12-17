import 'package:sqflite_common/sqflite.dart';

/// The optional background refresh lost ownership. Never retry it on another
/// connection: the foreground may already be using the database.
class DatabaseOwnershipRevoked implements Exception {
  const DatabaseOwnershipRevoked();
  @override
  String toString() => 'Background database ownership was revoked';
}

/// Web has one engine and no background work: the foreground always owns the
/// database and a background lease is never granted.
class TunaiDBOwnership {
  TunaiDBOwnership({this.name = 'tunai_db.background_owner.v1'});
  final String name;

  Future<void> claimForeground() async {}

  Future<TunaiDBBackgroundLease?> tryBackground() async => null;
}

/// Never granted on web; kept so callers compile unchanged.
abstract class TunaiDBBackgroundLease {
  DatabaseFactory get factory;
  bool get isRevoked;
  Future<void> close();
}
