import 'package:primal_app/Database/Model/ProjectBuildingTower.dart';
import 'package:primal_app/Database/Service/AppDatabase.dart';
import 'package:sembast/sembast.dart';

class ProjectBuildingTowerDao {
  static const String STORE_NAME = 'tbl_project_building_tower';
  final _store = intMapStoreFactory.store(STORE_NAME);

  Future<Database> get _db async => await AppDatabase.instance.database;

  // Insert
  Future<int> insert(ProjectBuildingTower tower) async {
    return await _store.add(await _db, tower.toMap());
  }

  // Update
  Future<int> update(ProjectBuildingTower tower) async {
    final finder = Finder(filter: Filter.byKey(tower.sembastId));
    return await _store.update(await _db, tower.toMap(), finder: finder);
  }

  // Delete
  Future<int> delete(ProjectBuildingTower tower) async {
    final finder = Finder(filter: Filter.byKey(tower.sembastId));
    return await _store.delete(await _db, finder: finder);
  }

  // Get all
  Future<List<ProjectBuildingTower>> getAll() async {
    final recordSnapshots = await _store.find(await _db);

    return recordSnapshots.map((snapshot) {
      final tower = ProjectBuildingTower.fromMap(snapshot.value);
      tower.sembastId = snapshot.key;
      return tower;
    }).toList();
  }

  // Get all towers by projectId
  Future<List<ProjectBuildingTower>> getByProjectId(int projectId) async {
    final finder = Finder(
      filter: Filter.equals('project_id', projectId),
    );

    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final tower = ProjectBuildingTower.fromMap(snapshot.value);
      tower.sembastId = snapshot.key;
      return tower;
    }).toList();
  }

  Future<List<ProjectBuildingTower>> getByProjectIdAndName(int projectId, String buildingTowerName) async {
    print("Searching for projectId $projectId and tower name $buildingTowerName");
    final finder = Finder(
      filter: Filter.equals('project_id', projectId), // ✅ mandatory filter
    );

    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final tower = ProjectBuildingTower.fromMap(snapshot.value);
      tower.sembastId = snapshot.key;
      return tower;
    }).where((tower) {
      final name = tower.buildingTowerName.toLowerCase();
      return name.contains(buildingTowerName.toLowerCase());
    }).toList();
  }


  // Get by server intId
  Future<ProjectBuildingTower?> getByServerId(int intId) async {
    final finder = Finder(filter: Filter.equals('intId', intId));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    if (recordSnapshots.isNotEmpty) {
      final tower = ProjectBuildingTower.fromMap(recordSnapshots.first.value);
      tower.sembastId = recordSnapshots.first.key;
      return tower;
    }
    return null;
  }

  // ✅ Get by sembastId (record key)
  Future<ProjectBuildingTower?> getBySembastId(int sembastId) async {
    final recordSnapshot = await _store.record(sembastId).getSnapshot(await _db);

    if (recordSnapshot != null) {
      final tower = ProjectBuildingTower.fromMap(recordSnapshot.value);
      tower.sembastId = recordSnapshot.key;
      return tower;
    }
    return null;
  }
}
