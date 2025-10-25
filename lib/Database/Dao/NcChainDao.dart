import 'package:sembast/sembast.dart';
import '../Model/NcChain.dart';
import '../Service/AppDatabase.dart';

class NcChainDao {
  static const String folderName = "NcChains";
  final _chainStore = intMapStoreFactory.store(folderName);

  Future<Database> get _db async => await AppDatabase.instance.database;

  /// Insert new NcChain
  Future<int> insert(NcChain chain) async {
    return await _chainStore.add(await _db, chain.toMap());
  }

  /// Update NcChain
  Future<int> update(NcChain chain) async {
    final finder = Finder(filter: Filter.byKey(chain.sembastId));
    return await _chainStore.update(await _db, chain.toMap(), finder: finder);
  }

  /// Delete NcChain
  Future<int> delete(int sembastId) async {
    final finder = Finder(filter: Filter.byKey(sembastId));
    return await _chainStore.delete(await _db, finder: finder);
  }

  /// Get all chains
  Future<List<NcChain>> getAll() async {
    final recordSnapshots = await _chainStore.find(await _db);
    return recordSnapshots.map((snapshot) {
      final chain = NcChain.fromMap(snapshot.value);
      chain.sembastId = snapshot.key;
      return chain;
    }).toList();
  }

  Future<List<NcChain>> getChainsByUserAndProject(int userId, int projectId) async {
    print("getting chain from db for userId $userId and projectId $projectId");

    final finder = Finder(
      filter: Filter.and([
        Filter.equals('projectId', projectId), // ✅ mandatory
        Filter.or([
          Filter.equals('createdById', userId),
          Filter.equals('updatedById', userId),
          Filter.equals('assignedTo', userId),
        ]),
      ]),
    );

    final recordSnapshots = await _chainStore.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final chain = NcChain.fromMap(snapshot.value);
      chain.sembastId = snapshot.key;
      return chain;
    }).toList();
  }

  Future<List<NcChain>> getChainsByUserProjectAndStatus(
      List<String> statuses, int projectId, int userId) async {
    print("Fetching chains for user $userId, project $projectId, statuses $statuses");

    final finder = Finder(
      filter: Filter.and([
        // ✅ allow multiple statuses
        Filter.or(statuses.map((s) => Filter.equals('nc_status', s)).toList()),

        // ✅ project filter
        Filter.equals('projectId', projectId),

        // ✅ user conditions
        Filter.or([
          Filter.equals('createdById', userId),
          Filter.equals('updatedById', userId),
          Filter.equals('assignedTo', userId),
        ]),
      ]),
    );

    final recordSnapshots = await _chainStore.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final chain = NcChain.fromMap(snapshot.value);
      chain.sembastId = snapshot.key;
      return chain;
    }).toList();
  }



  Future<List<NcChain>> getChainsByUser(int userId) async {
    print("getting chain from db for userId $userId");
    final finder = Finder(
      filter: Filter.or([
        Filter.equals('createdById', userId),
        Filter.equals('updatedById', userId),
        Filter.equals('assignedTo', userId),
      ]),
    );

    final recordSnapshots = await _chainStore.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final chain = NcChain.fromMap(snapshot.value);
      chain.sembastId = snapshot.key;
      return chain;
    }).toList();
  }


  /// Get by serverId
  Future<NcChain?> getByServerId(int intId) async {
    final finder = Finder(filter: Filter.equals('intId', intId));
    final recordSnapshots = await _chainStore.find(await _db, finder: finder);

    if (recordSnapshots.isNotEmpty) {
      final chain = NcChain.fromMap(recordSnapshots.first.value);
      chain.sembastId = recordSnapshots.first.key;
      return chain;
    }
    return null;
  }

  /// Get by sembastId
  Future<NcChain?> getBySembastId(int sembastId) async {
    final record = await _chainStore.record(sembastId).get(await _db);
    if (record != null) {
      final chain = NcChain.fromMap(record);
      chain.sembastId = sembastId;
      return chain;
    }
    return null;
  }

  /// Get chains linked to a specific NC
  Future<List<NcChain>> getChainsByNcId(int ncId) async {
    final finder = Finder(filter: Filter.equals('ncId', ncId));
    final recordSnapshots = await _chainStore.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final chain = NcChain.fromMap(snapshot.value);
      chain.sembastId = snapshot.key;
      return chain;
    }).toList();
  }

  Future<List<NcChain>> getChainsByNcIdAndUser(int ncId, int userId) async {
    final finder = Finder(
      filter: Filter.and([
        Filter.equals('ncId', ncId),
        Filter.or([
          Filter.equals('createdById', userId),
          Filter.equals('updatedById', userId),
        ]),
      ]),
    );

    final recordSnapshots = await _chainStore.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final chain = NcChain.fromMap(snapshot.value);
      chain.sembastId = snapshot.key;
      return chain;
    }).toList();
  }

  /// Get chains created by a specific user
  Future<List<NcChain>> getChainsByCreatedBy(int userId) async {
    final finder = Finder(filter: Filter.equals('createdById', userId));
    final recordSnapshots = await _chainStore.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final chain = NcChain.fromMap(snapshot.value);
      chain.sembastId = snapshot.key;
      return chain;
    }).toList();
  }

  /// Get chains updated by a specific user
  Future<List<NcChain>> getChainsByUpdatedBy(int userId) async {
    final finder = Finder(filter: Filter.equals('updatedById', userId));
    final recordSnapshots = await _chainStore.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final chain = NcChain.fromMap(snapshot.value);
      chain.sembastId = snapshot.key;
      return chain;
    }).toList();
  }
}
