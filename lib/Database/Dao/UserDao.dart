import 'package:primal_app/Database/Model/User.dart';
import 'package:primal_app/Database/Service/AppDatabase.dart';
import 'package:sembast/sembast.dart';

class UserDao {
  static const String STORE_NAME = 'users';
  final _store = intMapStoreFactory.store(STORE_NAME);

  Future<Database> get _db async => await AppDatabase.instance.database;

  // Insert User
  Future<int> insert(User user) async {
    // if (user.intId == 1){
    //   user.roleEnum = "MAKER";
    // }else if (user.intId == 2){
    //   user.roleEnum = "CHECKER";
    // }else if (user.intId == 3){
    //   user.roleEnum = "APPROVER";
    // }else if (user.intId == 4){
    //   user.roleEnum = "MANAGEMENT";
    // }
    return await _store.add(await _db, user.toMap());
  }

  // Update User
  Future update(User user) async {
    final finder = Finder(filter: Filter.equals('intId', user.intId));
    await _store.update(await _db, user.toMap(), finder: finder);
  }

  // Delete User
  Future delete(int id) async {
    final finder = Finder(filter: Filter.equals('intId', id));
    await _store.delete(await _db, finder: finder);
  }

  // Get all users
  Future<List<User>> getAll() async {
    final recordSnapshots = await _store.find(await _db);
    return recordSnapshots.map((snapshot) {
      final user = User.fromMap(snapshot.value);
      user.sembastId = snapshot.key; // local key
      return user;
    }).toList();
  }

  // Get user by email
  Future<User?> getUserByEmail(String email) async {
    final finder = Finder(filter: Filter.equals('userEmail', email));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    if (recordSnapshots.isNotEmpty) {
      final user = User.fromMap(recordSnapshots.first.value);
      user.sembastId = recordSnapshots.first.key;
      return user;
    }
    return null;
  }

  // Return user by server id (nullable), useful for sync services
  Future<User?> getByServerId(int? intId) async {
    if (intId == null) return null;
    final finder = Finder(filter: Filter.equals('intId', intId));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    if (recordSnapshots.isNotEmpty) {
      final user = User.fromMap(recordSnapshots.first.value);
      user.sembastId = recordSnapshots.first.key;
      return user;
    }
    return null;
  }

  // Get all users by roleEnum (e.g. "MAKER", "CHECKER")
  Future<List<User>> getUsersByRoleEnum(String roleEnum) async {
    final finder = Finder(filter: Filter.equals('roleEnum', roleEnum));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final user = User.fromMap(snapshot.value);
      user.sembastId = snapshot.key;
      return user;
    }).toList();
  }

  // Return user by phone
  Future<User?> getUserByPhone(String phone) async {
    final finder = Finder(filter: Filter.equals('userPhone', phone));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    if (recordSnapshots.isNotEmpty) {
      final user = User.fromMap(recordSnapshots.first.value);
      user.sembastId = recordSnapshots.first.key;
      return user;
    }
    return null;
  }

  // Optional: delete by server id
  Future<int> deleteByServerId(int intId) async {
    final finder = Finder(filter: Filter.equals('intId', intId));
    return await _store.delete(await _db, finder: finder);
  }

  // Optional: delete by local sembast key
  Future<int> deleteByLocalId(int localKey) async {
    final finder = Finder(filter: Filter.byKey(localKey));
    return await _store.delete(await _db, finder: finder);
  }



  // ✅ Get by sembastId (record key)
  Future<User?> getBySembastId(int sembastId) async {
    final recordSnapshot = await _store.record(sembastId).getSnapshot(await _db);

    if (recordSnapshot != null) {
      final user = User.fromMap(recordSnapshot.value);
      user.sembastId = recordSnapshot.key;
      return user;
    }
    return null;
  }
}
