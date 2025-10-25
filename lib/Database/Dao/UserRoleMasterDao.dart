import 'package:primal_app/Database/Model/UserRoleMaster.dart';
import 'package:primal_app/Database/Service/AppDatabase.dart';
import 'package:sembast/sembast.dart';

class UserRoleMasterDao {
  static const String STORE_NAME = 'tbl_user_role_master';
  final _store = intMapStoreFactory.store(STORE_NAME);

  Future<Database> get _db async => await AppDatabase.instance.database;

  // Insert
  Future<int> insert(UserRoleMaster role) async {
    return await _store.add(await _db, role.toMap());
  }

  // Update
  Future<int> update(UserRoleMaster role) async {
    final finder = Finder(filter: Filter.byKey(role.sembastId));
    return await _store.update(await _db, role.toMap(), finder: finder);
  }

  // Delete
  Future<int> delete(UserRoleMaster role) async {
    final finder = Finder(filter: Filter.byKey(role.sembastId));
    return await _store.delete(await _db, finder: finder);
  }

  // Get all
  Future<List<UserRoleMaster>> getAll() async {
    final recordSnapshots = await _store.find(await _db);

    return recordSnapshots.map((snapshot) {
      final role = UserRoleMaster.fromMap(snapshot.value);
      role.sembastId = snapshot.key;
      return role;
    }).toList();
  }

  // Get by server intId
  Future<UserRoleMaster?> getByServerId(int intId) async {
    final finder = Finder(filter: Filter.equals('intId', intId));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    if (recordSnapshots.isNotEmpty) {
      final role = UserRoleMaster.fromMap(recordSnapshots.first.value);
      role.sembastId = recordSnapshots.first.key;
      return role;
    }
    return null;
  }

  // ✅ Get by sembastId (record key)
  Future<UserRoleMaster?> getBySembastId(int sembastId) async {
    final recordSnapshot = await _store.record(sembastId).getSnapshot(await _db);

    if (recordSnapshot != null) {
      final role = UserRoleMaster.fromMap(recordSnapshot.value);
      role.sembastId = recordSnapshot.key;
      return role;
    }
    return null;
  }
}
