import 'package:get/get.dart';
import 'package:primal_app/Database/Dao/UserRoleDao.dart';
import 'package:primal_app/Database/Model/UserRole.dart';

class UserRoleController extends GetxController {
  final UserRoleDao _dao = UserRoleDao();

  /// Reactive variables
  var userRoles = <UserRole>[].obs;
  var selectedUserRole = Rx<UserRole?>(null);
  var isLoading = false.obs;

  /// Load all user roles
  Future<void> loadAll() async {
    isLoading.value = true;
    final list = await _dao.getAll();
    userRoles.assignAll(list);
    isLoading.value = false;
  }

  /// Insert
  Future<void> addUserRole(UserRole userRole) async {
    final id = await _dao.insert(userRole);
    userRole.sembastId = id;
    userRoles.add(userRole);
  }

  /// Update
  Future<void> updateUserRole(UserRole userRole) async {
    await _dao.update(userRole);

    final index =
    userRoles.indexWhere((ur) => ur.sembastId == userRole.sembastId);
    if (index != -1) {
      userRoles[index] = userRole;
      userRoles.refresh();
    }
  }

  /// Delete
  Future<void> deleteUserRole(UserRole userRole) async {
    await _dao.delete(userRole);
    userRoles.removeWhere((ur) => ur.sembastId == userRole.sembastId);
  }

  /// Get by server intId
  Future<void> selectByServerId(int intId) async {
    final ur = await _dao.getByServerId(intId);
    selectedUserRole.value = ur;
  }

  /// Get by server intId
  Future<UserRole?> getBySembastId(int sembastId) async {
    final ur = await _dao.getByServerId(sembastId);
    return ur;
  }
}
