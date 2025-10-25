import 'package:primal_app/Database/Model/ProjectArea.dart';
import 'package:primal_app/Database/Service/AppDatabase.dart';
import 'package:sembast/sembast.dart';

class ProjectAreaDao {
  static const String STORE_NAME = 'tbl_project_area';
  final _store = intMapStoreFactory.store(STORE_NAME);

  Future<Database> get _db async => await AppDatabase.instance.database;

  // Insert
  Future<int> insert(ProjectArea projectArea) async {
    return await _store.add(await _db, projectArea.toMap());
  }

  // Update
  Future<int> update(ProjectArea projectArea) async {
    final finder = Finder(filter: Filter.byKey(projectArea.sembastId));
    return await _store.update(await _db, projectArea.toMap(), finder: finder);
  }

  // Delete
  Future<int> delete(ProjectArea projectArea) async {
    final finder = Finder(filter: Filter.byKey(projectArea.sembastId));
    return await _store.delete(await _db, finder: finder);
  }

  // Get all
  Future<List<ProjectArea>> getAll() async {
    final recordSnapshots = await _store.find(await _db);

    return recordSnapshots.map((snapshot) {
      final projectArea = ProjectArea.fromMap(snapshot.value);
      projectArea.sembastId = snapshot.key;
      return projectArea;
    }).toList();
  }

  // Get by server intId
  Future<ProjectArea?> getByServerId(int intId) async {
    final finder = Finder(filter: Filter.equals('intId', intId));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    if (recordSnapshots.isNotEmpty) {
      final projectArea = ProjectArea.fromMap(recordSnapshots.first.value);
      projectArea.sembastId = recordSnapshots.first.key;
      return projectArea;
    }
    return null;
  }

  // Get all project areas by project_floor_level_id
  Future<List<ProjectArea>> getByFloorLevelId(int floorLevelId) async {
    final finder = Finder(filter: Filter.equals('project_floor_level_id', floorLevelId));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final projectArea = ProjectArea.fromMap(snapshot.value);
      projectArea.sembastId = snapshot.key;
      return projectArea;
    }).toList();
  }


  // ✅ Get by sembastId (record key)
  Future<ProjectArea?> getBySembastId(int sembastId) async {
    final recordSnapshot = await _store.record(sembastId).getSnapshot(await _db);

    if (recordSnapshot != null) {
      final projectArea = ProjectArea.fromMap(recordSnapshot.value);
      projectArea.sembastId = recordSnapshot.key;
      return projectArea;
    }
    return null;
  }
}
