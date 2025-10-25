import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:primal_app/Utils/PreferenceManager.dart';
import 'package:sembast/sembast.dart';
import 'package:sembast/sembast_io.dart';
import 'package:sembast_web/sembast_web.dart';

class AppDatabase {
  static final AppDatabase _singleton = AppDatabase._();

  static AppDatabase get instance => _singleton;

  Completer<Database>? _dbOpenCompleter;
  String? _dbPath; // keep track of db path for reset

  AppDatabase._();

  Future<Database> get database async {
    if (_dbOpenCompleter == null) {
      _dbOpenCompleter = Completer();
      await _openDatabase();
    }
    return _dbOpenCompleter!.future;
  }

  Future _openDatabase() async {
    final database;
    final dbName = 'qc_cop.db';
    // final dbName = 'qc_cop${PreferenceManager().getEmail()}.db';

    if (kIsWeb) {
      var factory = databaseFactoryWeb;
      database = await factory.openDatabase(dbName);
      _dbPath = dbName; // web uses name only
    } else {
      final appDocumentDir = await getApplicationDocumentsDirectory();
      final dbPath = join(appDocumentDir.path, dbName);
      database = await databaseFactoryIo.openDatabase(dbPath);
      _dbPath = dbPath;
    }

    _dbOpenCompleter!.complete(database);
  }

  /// 🔹 Reset DB completely (delete file/db and re-init)
  Future<void> resetDatabase() async {
    if (kIsWeb) {
      await databaseFactoryWeb.deleteDatabase(_dbPath ?? '');
    } else {
      if (_dbPath != null) {
        await databaseFactoryIo.deleteDatabase(_dbPath!);
      }
    }

    // reset completer so db will be reopened on next access
    _dbOpenCompleter = null;
    print("🗑 Database updated successfully!");
  }
}
