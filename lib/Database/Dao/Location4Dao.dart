import 'package:primal_app/Database/Model/Location4.dart';
import 'package:primal_app/Database/Service/AppDatabase.dart';
import 'package:sembast/sembast.dart';

class Location4Dao {
  static const String STORE_NAME = 'tbl_location4';
  final _store = intMapStoreFactory.store(STORE_NAME);

  Future<Database> get _db async => await AppDatabase.instance.database;

  /// Insert new record
  Future<int> insert(Location4 location) async {
    return await _store.add(await _db, location.toMap());
  }

  /// Update record
  Future<int> update(Location4 location) async {
    final finder = Finder(filter: Filter.byKey(location.sembastId));
    return await _store.update(await _db, location.toMap(), finder: finder);
  }

  /// Delete record
  Future<int> delete(Location4 location) async {
    final finder = Finder(filter: Filter.byKey(location.sembastId));
    return await _store.delete(await _db, finder: finder);
  }

  /// Get all records
  Future<List<Location4>> getAll() async {
    final recordSnapshots = await _store.find(await _db);
    return recordSnapshots.map((snapshot) {
      final loc = Location4.fromMap(snapshot.value);
      loc.sembastId = snapshot.key;
      return loc;
    }).toList();
  }

  /// Get by server intId
  Future<Location4?> getByServerId(int intId) async {
    final finder = Finder(filter: Filter.equals('intId', intId));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    if (recordSnapshots.isNotEmpty) {
      final loc = Location4.fromMap(recordSnapshots.first.value);
      loc.sembastId = recordSnapshots.first.key;
      return loc;
    }
    return null;
  }

  /// Get by local sembastId
  Future<Location4?> getBySembastId(int sembastId) async {
    final recordSnapshot = await _store.record(sembastId).getSnapshot(await _db);
    if (recordSnapshot != null) {
      final loc = Location4.fromMap(recordSnapshot.value);
      loc.sembastId = recordSnapshot.key;
      return loc;
    }
    return null;
  }

  /// Get all by areaId
  Future<List<Location4>> getByAreaId(int areaId) async {
    final finder = Finder(filter: Filter.equals('area_id', areaId));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final loc = Location4.fromMap(snapshot.value);
      loc.sembastId = snapshot.key;
      return loc;
    }).toList();
  }

  /// Delete all records
  Future<int> deleteAll() async {
    return await _store.delete(await _db);
  }
}
