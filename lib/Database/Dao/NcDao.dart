import 'package:primal_app/Database/Model/Nc.dart';
import 'package:primal_app/Database/Service/AppDatabase.dart';
import 'package:sembast/sembast.dart';

class NcDao {
  static const String STORE_NAME = 'tbl_nc';
  final _store = intMapStoreFactory.store(STORE_NAME);

  Future<Database> get _db async => await AppDatabase.instance.database;

  // Insert
  Future<int> insert(Nc nc) async {
    return await _store.add(await _db, nc.toMap());
  }

  // Update
  Future<int> update(Nc nc) async {
    final finder = Finder(filter: Filter.byKey(nc.sembastId));
    return await _store.update(await _db, nc.toMap(), finder: finder);
  }

  // Delete
  Future<int> delete(Nc nc) async {
    final finder = Finder(filter: Filter.byKey(nc.sembastId));
    return await _store.delete(await _db, finder: finder);
  }

  // Get all NCs by confirmation status (Y or N) AND projectId
  // Future<List<Nc>> getByConfirmStatusAndProjectId(String status, int projectId) async {
  //   final finder = Finder(
  //     filter: Filter.and([
  //       Filter.equals('nc_confirm', status),
  //       Filter.equals('project_id', projectId),
  //     ]),
  //   );
  //
  //   final recordSnapshots = await _store.find(await _db, finder: finder);
  //
  //   return recordSnapshots.map((snapshot) {
  //     final nc = Nc.fromMap(snapshot.value);
  //     nc.sembastId = snapshot.key;
  //     return nc;
  //   }).toList();
  // }

  Future<List<Nc>> getByConfirmStatusProjectAndUser(
      List<String> statuses, int projectId, int userId) async {
    print("fetch user base on status $statuses project ${projectId} and user ${userId} ");
    final finder = Finder(
      filter: Filter.and([
        // allow multiple statuses
        Filter.or(statuses.map((s) => Filter.equals('nc_status', s)).toList()),
        Filter.equals('project_id', projectId),
        Filter.or([
          // Filter.equals('assignedTo', userId),
          // Filter.equals('makerId', userId),
          // Filter.equals('checker_id', userId),
          // Filter.equals('createdBy', userId),
          // Filter.equals('approverId', userId),

          Filter.equals('assignedTo', userId),
          Filter.equals('intimated_to', userId),
          Filter.equals('makerId', userId),
          Filter.equals('checker_id', userId),
          Filter.equals('createdBy', userId),
          Filter.equals('approverId', userId),
        ]),
      ]),
    );

    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final nc = Nc.fromMap(snapshot.value);
      nc.sembastId = snapshot.key;
      return nc;
    }).toList();
  }


  Future<List<Nc>> getByStatus(String status) async {
    final finder = Finder(filter: Filter.equals('nc_status', status));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final nc = Nc.fromMap(snapshot.value);
      nc.sembastId = snapshot.key;
      return nc;
    }).toList();
  }

  // Get all NCs where intId is null (unsynced records)
  Future<List<Nc>> getUnsyncedNcs() async {
    final finder = Finder(filter: Filter.equals('intId', null));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final nc = Nc.fromMap(snapshot.value);
      nc.sembastId = snapshot.key;
      return nc;
    }).toList();
  }

  Future<List<Nc>> getUnsyncedNcsByProjectAndUser(int projectId, int userId) async {
    final finder = Finder(
      filter: Filter.and([
        // Filter.equals('intId', null), // unsynced only
        Filter.equals('isSynced', false), // unsynced only
        Filter.equals('project_id', projectId), // mandatory project
        Filter.or([
          Filter.equals('assignedTo', userId),
          Filter.equals('intimated_to', userId),
          Filter.equals('makerId', userId),
          Filter.equals('checker_id', userId),
          Filter.equals('createdBy', userId),
          Filter.equals('approverId', userId),
        ]),
      ]),
    );

    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final nc = Nc.fromMap(snapshot.value);
      nc.sembastId = snapshot.key;
      return nc;
    }).toList();
  }



  Future<List<Nc>> getByProjectAndUser(int projectId, int userId) async {
    final finder = Finder(
      filter: Filter.and([
        Filter.equals('project_id', projectId), // mandatory
        Filter.or([
          Filter.equals('assignedTo', userId),
          Filter.equals('intimated_to', userId),
          Filter.equals('checker_id', userId),
          Filter.equals('createdBy', userId),
        ]),
      ]),
    );

    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final nc = Nc.fromMap(snapshot.value);
      nc.sembastId = snapshot.key;
      return nc;
    }).toList();
  }

  // ✅ Get all NCs for a given projectId
  Future<List<Nc>> getByProjectId(int projectId) async {
    final finder = Finder(filter: Filter.equals('project_id', projectId));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final nc = Nc.fromMap(snapshot.value);
      nc.sembastId = snapshot.key;
      return nc;
    }).toList();
  }

  // Get all NCs
  Future<List<Nc>> getAll() async {
    final recordSnapshots = await _store.find(await _db);

    return recordSnapshots.map((snapshot) {
      print("nc snapshot.. ${snapshot}");
      final nc = Nc.fromMap(snapshot.value);
      nc.sembastId = snapshot.key;
      return nc;
    }).toList();
  }

  Future<List<Nc>> getAllExcludingNew() async {
    final finder = Finder(
      filter: Filter.not(Filter.equals('nc_status', 'NEW')),
    );

    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final nc = Nc.fromMap(snapshot.value);
      nc.sembastId = snapshot.key;
      return nc;
    }).toList();
  }

  // Get by server intId
  Future<Nc?> getByServerId(int intId) async {
    final finder = Finder(filter: Filter.equals('intId', intId));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    if (recordSnapshots.isNotEmpty) {
      final nc = Nc.fromMap(recordSnapshots.first.value);
      nc.sembastId = recordSnapshots.first.key;
      return nc;
    }
    return null;
  }

  // ✅ Get by sembastId (record key)
  Future<Nc?> getBySembastId(int sembastId) async {
    final recordSnapshot = await _store.record(sembastId).getSnapshot(await _db);

    if (recordSnapshot != null) {
      final nc = Nc.fromMap(recordSnapshot.value);
      nc.sembastId = recordSnapshot.key;
      return nc;
    }
    return null;
  }
}
