// File: lib/Database/Sync/Service/UserSyncService.dart
import 'package:primal_app/Database/Dao/UserDao.dart';
import 'package:primal_app/Database/Model/User.dart';
import 'package:primal_app/Database/Sync/Core/BaseSyncService.dart';

class UserSyncService extends BaseSyncService<User> {
  final UserDao userDao;

  UserSyncService(this.userDao)
      : super(
    dao: userDao,
    endpoint: '/users',
    getServerId: (User u) => u.intId,
    setServerId: (User u, int id) => u.intId = id,
  );

  @override
  User fromMap(Map<String, dynamic> map) => User.fromMap(map);

  @override
  Map<String, dynamic> toMap(User model) => model.toMap();

  @override
  Future<int> pushToServer(User user) async {
    // TODO: Replace with real API call, for example:
    // final resp = await ApiService.post(endpoint, toMap(user));
    // final createdId = resp['id'] as int;
    // // optionally update last sync time returned by server:
    // user.userLastSync = DateTime.parse(resp['last_sync'] ?? DateTime.now().toIso8601String());
    // return createdId;
    //
    // For now return a mock id so you can test sync flow:
    return 1001;
  }

  @override
  Future<List<User>> fetchFromServer() async {
    // TODO: Replace with real API call, for example:
    // final resp = await ApiService.get(endpoint);
    // return (resp as List).map((e) => fromMap(e as Map<String, dynamic>)).toList();
    //
    // For now return empty list:
    return [];
  }
}
