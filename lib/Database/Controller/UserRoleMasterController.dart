import 'package:get/get.dart';
import 'package:primal_app/Database/Dao/UserRoleMasterDao.dart';
import 'package:primal_app/Database/Model/UserRoleMaster.dart';

class UserRoleMasterController extends GetxController {
  final UserRoleMasterDao _dao = UserRoleMasterDao();

  /// Reactive variables
  var roles = <UserRoleMaster>[].obs;
  var selectedRole = Rx<UserRoleMaster?>(null);
  var isLoading = false.obs;

  /// Load all roles
  Future<void> loadAll() async {
    isLoading.value = true;
    final list = await _dao.getAll();
    roles.assignAll(list);
    isLoading.value = false;
  }

  /// Insert
  Future<void> addRole(UserRoleMaster role) async {
    final id = await _dao.insert(role);
    role.sembastId = id;
    roles.add(role);
  }

  /// Update
  Future<void> updateRole(UserRoleMaster role) async {
    await _dao.update(role);

    final index = roles.indexWhere((r) => r.sembastId == role.sembastId);
    if (index != -1) {
      roles[index] = role;
      roles.refresh();
    }
  }

  /// Delete
  Future<void> deleteRole(UserRoleMaster role) async {
    await _dao.delete(role);
    roles.removeWhere((r) => r.sembastId == role.sembastId);
  }

  /// Get by server intId
  Future<void> selectByServerId(int intId) async {
    final role = await _dao.getByServerId(intId);
    selectedRole.value = role;
  }

  /// Get by server intId
  Future<UserRoleMaster?> getBySembastId(int sembastId) async {
    final role = await _dao.getBySembastId(sembastId);
    return role;
  }
}
