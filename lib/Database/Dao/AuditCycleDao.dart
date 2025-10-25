import 'package:primal_app/Database/Model/AuditCycleModel.dart';
import 'package:primal_app/Database/Service/AppDatabase.dart';
import 'package:sembast/sembast.dart';

class AuditCycleDao {
  static const String STORE_NAME = 'audit_cycles';
  final _store = intMapStoreFactory.store(STORE_NAME);

  Future<Database> get _db async => await AppDatabase.instance.database;

  // ✅ Insert
  Future<int> insert(AuditCycle model) async {
    return await _store.add(await _db, model.toMap());
  }

  // ✅ Update
  Future<int> update(AuditCycle model) async {
    final finder = Finder(filter: Filter.byKey(model.sembastId));
    return await _store.update(await _db, model.toMap(), finder: finder);
  }

  // ✅ Delete
  Future<int> delete(AuditCycle model) async {
    final finder = Finder(filter: Filter.byKey(model.sembastId));
    return await _store.delete(await _db, finder: finder);
  }

  // ✅ Get all
  Future<List<AuditCycle>> getAll() async {
    final recordSnapshots = await _store.find(await _db);
    print("recordSnapshots>>> $recordSnapshots");

    return recordSnapshots.map((snapshot) {
      final model = AuditCycle.fromMap(snapshot.value);
      print("model>>> $model");
      model.sembastId = snapshot.key;
      return model;
    }).toList();
  }

// ✅ Get audit cycles by project_id and user_id
  Future<List<AuditCycle>> getAllAuditForUser(int projectId, int userId) async {
    print("Fetching AuditCycles for projectId: $projectId and userId: $userId");

    final finder = Finder(
      filter: Filter.and([
        Filter.equals('project_id', projectId),
        Filter.equals('user_id', userId),
      ]),
    );

    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final model = AuditCycle.fromMap(snapshot.value);
      model.sembastId = snapshot.key;
      return model;
    }).toList();
  }

  // ✅ Get audit cycles by project_id and user_id
  Future<List<AuditCycle>> getPendingAuditForUser(int projectId, int userId) async {
    print("Fetching AuditCycles for projectId: $projectId and userId: $userId");

    final finder = Finder(
      filter: Filter.and([
        Filter.equals('project_id', projectId),
        Filter.equals('user_id', userId),
        Filter.equals('status', 'ACTIVE'),
      ]),
    );

    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final model = AuditCycle.fromMap(snapshot.value);
      model.sembastId = snapshot.key;
      return model;
    }).toList();
  }

  Future<List<AuditCycle>> getCompletedAuditForUser(int projectId, int userId) async {
    print("Fetching AuditCycles for projectId: $projectId and userId: $userId");

    final finder = Finder(
      filter: Filter.and([
        Filter.equals('project_id', projectId),
        Filter.equals('user_id', userId),
        Filter.equals('status', 'COMPLETE'),
      ]),
    );

    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final model = AuditCycle.fromMap(snapshot.value);
      model.sembastId = snapshot.key;
      return model;
    }).toList();
  }


  // ✅ Get by server intId
  Future<AuditCycle?> getByServerId(int intId) async {
    final finder = Finder(filter: Filter.equals('intId', intId));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    if (recordSnapshots.isNotEmpty) {
      final model = AuditCycle.fromMap(recordSnapshots.first.value);
      model.sembastId = recordSnapshots.first.key;
      return model;
    }
    return null;
  }

  // ✅ Get by sembastId (local record key)
  Future<AuditCycle?> getBySembastId(int sembastId) async {
    final recordSnapshot = await _store.record(sembastId).getSnapshot(await _db);

    if (recordSnapshot != null) {
      final model = AuditCycle.fromMap(recordSnapshot.value);
      model.sembastId = recordSnapshot.key;
      return model;
    }
    return null;
  }

  // ✅ Get by project_id
  Future<List<AuditCycle>> getByProjectId(int projectId) async {
    final finder = Finder(filter: Filter.equals('project_id', projectId));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final model = AuditCycle.fromMap(snapshot.value);
      model.sembastId = snapshot.key;
      return model;
    }).toList();
  }

  // ✅ Get only active cycles
  Future<List<AuditCycle>> getActiveCycles() async {
    final finder = Finder(filter: Filter.equals('status', 'Active'));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final model = AuditCycle.fromMap(snapshot.value);
      model.sembastId = snapshot.key;
      return model;
    }).toList();
  }

  // ✅ Get by cycle_id
  Future<List<AuditCycle>> getByCycleId(int cycleId) async {
    final finder = Finder(filter: Filter.equals('cycle_id', cycleId));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final model = AuditCycle.fromMap(snapshot.value);
      model.sembastId = snapshot.key;
      return model;
    }).toList();
  }

  // ✅ Delete all records (use carefully)
  Future<int> deleteAll() async {
    return await _store.delete(await _db);
  }

  // ✅ Count all records
  Future<int> getCount() async {
    final recordSnapshots = await _store.find(await _db);
    return recordSnapshots.length;
  }

  // ✅ Get audit cycles by project_id and project_building_tower_id
  Future<List<AuditCycle>> getByProjectAndBuildingTower(int projectId, int buildingTowerId) async {
    final finder = Finder(
      filter: Filter.and([
        Filter.equals('project_id', projectId),
        Filter.equals('project_building_tower_id', buildingTowerId),
      ]),
    );

    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final model = AuditCycle.fromMap(snapshot.value);
      model.sembastId = snapshot.key;
      return model;
    }).toList();
  }


  // ✅ Get unsynced records (optional - for sync)
  Future<List<AuditCycle>> getUnsyncedRecords() async {
    final finder = Finder(filter: Filter.equals('intId', null));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final model = AuditCycle.fromMap(snapshot.value);
      model.sembastId = snapshot.key;
      return model;
    }).toList();
  }
}
