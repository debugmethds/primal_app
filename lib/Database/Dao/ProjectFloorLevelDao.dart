import 'package:primal_app/Database/Model/ProjectFloorLevel.dart';
import 'package:primal_app/Database/Service/AppDatabase.dart';
import 'package:sembast/sembast.dart';

class ProjectFloorLevelDao {
  static const String STORE_NAME = 'tbl_project_floor_level';
  final _store = intMapStoreFactory.store(STORE_NAME);

  Future<Database> get _db async => await AppDatabase.instance.database;

  // Insert
  Future<int> insert(ProjectFloorLevel floorLevel) async {
    return await _store.add(await _db, floorLevel.toMap());
  }

  // Update
  Future<int> update(ProjectFloorLevel floorLevel) async {
    final finder = Finder(filter: Filter.byKey(floorLevel.sembastId));
    return await _store.update(await _db, floorLevel.toMap(), finder: finder);
  }

  // Delete
  Future<int> delete(ProjectFloorLevel floorLevel) async {
    final finder = Finder(filter: Filter.byKey(floorLevel.sembastId));
    return await _store.delete(await _db, finder: finder);
  }

  // Get all
  Future<List<ProjectFloorLevel>> getAll() async {
    final recordSnapshots = await _store.find(await _db);

    return recordSnapshots.map((snapshot) {
      final floorLevel = ProjectFloorLevel.fromMap(snapshot.value);
      floorLevel.sembastId = snapshot.key;
      return floorLevel;
    }).toList();
  }

  // Get by server intId
  Future<ProjectFloorLevel?> getByServerId(int intId) async {
    final finder = Finder(filter: Filter.equals('intId', intId));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    if (recordSnapshots.isNotEmpty) {
      final floorLevel = ProjectFloorLevel.fromMap(recordSnapshots.first.value);
      floorLevel.sembastId = recordSnapshots.first.key;
      return floorLevel;
    }
    return null;
  }

  // ✅ Get by sembastId (record key)
  Future<ProjectFloorLevel?> getBySembastId(int sembastId) async {
    final recordSnapshot = await _store.record(sembastId).getSnapshot(await _db);

    if (recordSnapshot != null) {
      final floorLevel = ProjectFloorLevel.fromMap(recordSnapshot.value);
      floorLevel.sembastId = recordSnapshot.key;
      return floorLevel;
    }
    return null;
  }


  Future<List<ProjectFloorLevel>> getByProjectBuildingTowerId(int towerId) async {
    final finder = Finder(filter: Filter.equals('project_building_tower_id', towerId));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final floor = ProjectFloorLevel.fromMap(snapshot.value);
      floor.sembastId = snapshot.key;
      return floor;
    }).toList();
  }
}
