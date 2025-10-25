import 'package:primal_app/Database/Model/UserRole.dart';
import 'package:primal_app/Database/Service/AppDatabase.dart';
import 'package:sembast/sembast.dart';

class UserRoleDao {
  static const String STORE_NAME = 'tbl_user_roles';
  final _store = intMapStoreFactory.store(STORE_NAME);

  Future<Database> get _db async => await AppDatabase.instance.database;

  // Insert
  Future<int> insert(UserRole userRole) async {
    return await _store.add(await _db, userRole.toMap());
  }

  // Update
  Future<int> update(UserRole userRole) async {
    final finder = Finder(filter: Filter.byKey(userRole.sembastId));
    return await _store.update(await _db, userRole.toMap(), finder: finder);
  }

  // Delete
  Future<int> delete(UserRole userRole) async {
    final finder = Finder(filter: Filter.byKey(userRole.sembastId));
    return await _store.delete(await _db, finder: finder);
  }

  // Get all
  Future<List<UserRole>> getAll() async {
    final recordSnapshots = await _store.find(await _db);

    return recordSnapshots.map((snapshot) {
      final userRole = UserRole.fromMap(snapshot.value);
      userRole.sembastId = snapshot.key;
      return userRole;
    }).toList();
  }

  // Get by server intId
  Future<UserRole?> getByServerId(int intId) async {
    final finder = Finder(filter: Filter.equals('intId', intId));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    if (recordSnapshots.isNotEmpty) {
      final userRole = UserRole.fromMap(recordSnapshots.first.value);
      userRole.sembastId = recordSnapshots.first.key;
      return userRole;
    }
    return null;
  }

  // ✅ Get by sembastId (record key)
  Future<UserRole?> getBySembastId(int sembastId) async {
    final recordSnapshot = await _store.record(sembastId).getSnapshot(await _db);

    if (recordSnapshot != null) {
      final userRole = UserRole.fromMap(recordSnapshot.value);
      userRole.sembastId = recordSnapshot.key;
      return userRole;
    }
    return null;
  }
}
