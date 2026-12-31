import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart' as mobile;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const productTable = 'ProductTable';

/// Opens the database file at [path], creating the table on first use.
Future<Database> openProductDatabase(DatabaseFactory factory, String path) =>
    factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) => db.execute('''
          CREATE TABLE $productTable (
            BarcodeNo   TEXT PRIMARY KEY NOT NULL,
            ProductName TEXT NOT NULL,
            Category    TEXT NOT NULL,
            UnitPrice   REAL NOT NULL,
            TaxRate     INTEGER NOT NULL,
            Price       REAL NOT NULL,
            StockInfo   INTEGER CHECK (StockInfo >= 0)
          )
        '''),
      ),
    );

/// Opens the app's own database. sqflite supports Android and iOS directly;
/// on Windows and Linux its FFI version is used instead.
Future<Database> openAppDatabase() async {
  if (Platform.isWindows || Platform.isLinux) {
    sqfliteFfiInit();
    final folder = await getApplicationSupportDirectory();
    return openProductDatabase(
      databaseFactoryFfi,
      p.join(folder.path, 'products.db'),
    );
  }
  final folder = await mobile.getDatabasesPath();
  return openProductDatabase(
    mobile.databaseFactory,
    p.join(folder, 'products.db'),
  );
}
