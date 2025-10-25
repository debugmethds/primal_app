import 'package:primal_app/Database/Model/Project.dart';
import 'package:primal_app/Database/Service/AppDatabase.dart';
import 'package:sembast/sembast.dart';

class ProjectDao {
  static const String STORE_NAME = 'tbl_projects';
  final _store = intMapStoreFactory.store(STORE_NAME);

  Future<Database> get _db async => await AppDatabase.instance.database;

  // Insert
  Future<int> insert(Project project) async {
    print("inserting project ${project.projectName}");
    return await _store.add(await _db, project.toMap());
  }

  // Update
  Future<int> update(Project project) async {
    final finder = Finder(filter: Filter.byKey(project.sembastId));
    return await _store.update(await _db, project.toMap(), finder: finder);
  }

  // Delete
  Future<int> delete(Project project) async {
    final finder = Finder(filter: Filter.byKey(project.sembastId));
    return await _store.delete(await _db, finder: finder);
  }

  // Get all
  Future<List<Project>> getAll() async {
    final recordSnapshots = await _store.find(await _db);

    return recordSnapshots.map((snapshot) {
      final project = Project.fromMap(snapshot.value);
      print("fetched project from db ${project.projectName}");
      project.sembastId = snapshot.key;
      return project;
    }).toList();
  }

  // Get by server intId (nullable safe)
  Future<Project?> getByServerId(int? intId) async {
    if (intId == null) return null;
    final finder = Finder(filter: Filter.equals('intId', intId));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    if (recordSnapshots.isNotEmpty) {
      final project = Project.fromMap(recordSnapshots.first.value);
      project.sembastId = recordSnapshots.first.key;
      return project;
    }
    return null;
  }

  // Get by contractor name
  Future<List<Project>> getByContractor(String contractor) async {
    final finder = Finder(filter: Filter.equals('project_contractor', contractor));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final project = Project.fromMap(snapshot.value);
      project.sembastId = snapshot.key;
      return project;
    }).toList();
  }

  // Delete by local sembast key
  Future<int> deleteByLocalId(int localKey) async {
    final finder = Finder(filter: Filter.byKey(localKey));
    return await _store.delete(await _db, finder: finder);
  }

  // ✅ Get by sembastId (record key)
  Future<Project?> getBySembastId(int sembastId) async {
    final recordSnapshot = await _store.record(sembastId).getSnapshot(await _db);

    if (recordSnapshot != null) {
      final project = Project.fromMap(recordSnapshot.value);
      project.sembastId = recordSnapshot.key;
      return project;
    }
    return null;
  }
}
