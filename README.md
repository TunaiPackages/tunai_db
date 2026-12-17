<!--
This README describes the package. If you publish this package to pub.dev,
this README's contents appear on the landing page for your package.

For information about how to write a good package README, see the guide for
[writing package pages](https://dart.dev/guides/libraries/writing-package-pages).

For general information about developing packages, see the Dart guide for
[creating packages](https://dart.dev/guides/libraries/create-library-packages)
and the Flutter guide for
[developing packages and plugins](https://flutter.dev/developing-packages).
-->

TunaiDB is a type-safe SQLite wrapper for Flutter that simplifies database operations with a clean, intuitive API. It provides robust transaction management, efficient batch operations, and intelligent query capabilities while abstracting away the complexities of raw SQL. The package handles schema migrations, supports complex joins and filters, and automatically optimizes operations based on the underlying SQLite version. Perfect for developers who want the power of SQLite with the convenience of a modern, object-oriented interface.

## Features

Core Features
- Type-safe database operations with generic TunaiDB<T> implementation
- Automatic data conversion between Dart objects and database records
- Transaction management with queued operations for data consistency
- Comprehensive logging for debugging and performance monitoring
  
Query Capabilities
- Flexible filtering with support for complex conditions and join types
- Table joins with intuitive API for multi-table queries
- Custom sorting options for result ordering
- Raw query support for advanced use cases
  
Performance Optimizations
- Batch operations for efficient bulk inserts and updates
- Intelligent upsert handling with SQLite version detection
- Chunked processing for large datasets to manage memory usage
  

## Getting Started

1. Create your own database table class which extends TunaiDB 

```dart
class ExampleDB extends TunaiDB<Example> {
  static final DBTable dbTable = DBTable(tableName: 'example', fields: [
    DBField(
      fieldName: 'id',
      fieldType: DBFieldType.integer,
      isPrimaryKey: true,
    ),
    DBField(
      fieldName: 'name',
      fieldType: DBFieldType.text,
    ),
  ]);

  @override
  DBDataConverter<Example> get dbTableDataConverter => ExampleDBDataConverter();

  @override
  DBTable get table => dbTable;
}

class ExampleDBDataConverter extends DBDataConverter<Example> {
  @override
  Example fromMap(Map<String, Object?> map) {
    return Example(
      id: map['id'] as int,
      name: map['name'] as String,
    );
  }

  @override
  Map<String, Object?> toMap(Example data) {
    return {
      'id': data.id,
      'name': data.name,
    };
  }
}
```

2. Init the database connections in main

```dart
final dbInit = TunaiDBInitializer();

  dbInit
    ..setDBName('your_app_name')
    ..setTables([ExampleDB.dbTable);

  await dbInit.initDatabase(unique_key)
```

DBName and unique_key is to form the filename for database file

3. Fetch data by simple calling

```dart
final ExampleDB db = ExampleDB();

final List<Example> examples = await db.fetch();
```

With filter

```dart
final ExampleDB db = ExampleDB();

final List<Example> examples = await db.fetch(
  filters: [
      DBFilter(
        fieldName: 'id',
        matched: 0,
      ),
  ],
);
```

4. Insert 

```dart
 await db.insertList([
    Example(id: 0, name: 'test'),
    Example(id: 0, name: 'test'),
  ]);
```

It is actually upsert, which will update the data on conflict



## Automatic schema updates

TunaiDB owns local storage and schema updates; the consuming app owns how to
populate empty data. Preserve data first. When a schema incompatibility cannot
be migrated, full initialization first empties only affected tables and their
transitive foreign-key dependents. Parents and unrelated tables retain data.
It returns `DBInitializationResult.tablesRebuilt` and exposes the emptied names
through `initializer.rebuiltTables`. Empty tables can change primary key without
recovery. Only if scoped repair cannot recover a valid schema may initialization
attempt a whole-database rebuild (`DBInitializationResult.rebuilt`).

Recovery is logged and verified atomically. Storage errors and failed replacement
still propagate with rollback; selected-table repairs never discard data.

Register your `DBTable`/`DBTrigger` declarations and await
`TunaiDBInitializer().initDatabase(outletKey, updateDB: true)` before app queries.
The updater automatically creates missing schema and reconciles supported
existing-column changes while preserving retained rows. Type-changed ordinary
columns use conversion, then a valid declared default or nullable NULL. Key
columns remain strict. Full initialization removes
tables, columns, indexes, triggers and views absent from the complete model. Ordinary
changes do not require handwritten migrations. Unsafe transformations roll back first; full initialization can then recover
with a logged, verified empty rebuild. Selected-table repair still propagates
failures without discarding the database.

See [Automatic schema updates](docs/AUTOMATIC_SCHEMA_UPDATES.md) for supported
changes, default values, atomic rebuilds, concurrency, and intentional boundaries.

## Runnable regression lab

The [Flutter Test Lab](example/TEST_LAB.md) runs 69 real-database scenarios with
category filters, crucial-feature checks and JSON reports. It shares its suite
with automated host and native integration tests and keeps package defects
visible as failures.

The [field-type matrix](docs/FIELD_TYPE_MATRIX.md) adds 345 automated cases for
all type transitions, default lifecycles, value boundaries and recovery, shared
between the host and native test runners.

The [foreign-key matrix](docs/FOREIGN_KEY_MATRIX.md) adds 70 populated-database
cases for relationship changes, integrity, rollback and last-resort recovery.

## Web

On web the database runs as SQLite WASM in a shared worker and is stored in
IndexedDB (`sqflite_common_ffi_web`). Native platforms keep their file-based
backends; `lib/src/platform/db_backend.dart` picks one at compile time.

The app must ship the worker and WASM files in its `web/` folder. Generate them
once, and again after upgrading `sqflite_common_ffi_web`:

```bash
dart run sqflite_common_ffi_web:setup
```

Background ownership (`TunaiDBOwnership`) is a no-op on web: there is one
engine and no background work.
