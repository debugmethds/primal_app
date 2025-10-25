import 'package:primal_app/Database/Dao/AuditCycleDao.dart';
import 'package:primal_app/Database/Dao/AuditDetailDao.dart';
import 'package:primal_app/Database/Dao/Location4Dao.dart';
import 'package:primal_app/Database/Dao/NcChainDao.dart';
import 'package:primal_app/Database/Dao/NcNoteDao.dart';
import 'package:primal_app/Database/Dao/UserDao.dart';
import 'package:primal_app/Database/Dao/UserRoleDao.dart';
import 'package:primal_app/Database/Dao/UserRoleMasterDao.dart';
import 'package:primal_app/Database/Dao/ProjectDao.dart';
import 'package:primal_app/Database/Dao/ProjectBuildingTowerDao.dart';
import 'package:primal_app/Database/Dao/ProjectFloorLevelDao.dart';
import 'package:primal_app/Database/Dao/ProjectAreaDao.dart';
import 'package:primal_app/Database/Dao/ActivityDao.dart';
import 'package:primal_app/Database/Dao/ActivityCategoryDao.dart';
import 'package:primal_app/Database/Dao/ActivityCategoryCheckPointDao.dart';
import 'package:primal_app/Database/Dao/CategoryMasterDao.dart';
import 'package:primal_app/Database/Dao/NcDao.dart';
import 'package:primal_app/Database/Model/AuditCycleModel.dart';

import 'package:primal_app/Database/Model/AuditDetail.dart';
import 'package:primal_app/Database/Model/Location4.dart';
import 'package:primal_app/Database/Model/NcChain.dart';
import 'package:primal_app/Database/Model/NcNote.dart';
import 'package:primal_app/Database/Model/User.dart';
import 'package:primal_app/Database/Model/UserRole.dart';
import 'package:primal_app/Database/Model/UserRoleMaster.dart';
import 'package:primal_app/Database/Model/Project.dart';
import 'package:primal_app/Database/Model/ProjectBuildingTower.dart';
import 'package:primal_app/Database/Model/ProjectFloorLevel.dart';
import 'package:primal_app/Database/Model/ProjectArea.dart';
import 'package:primal_app/Database/Model/Activity.dart';
import 'package:primal_app/Database/Model/ActivityCategory.dart';
import 'package:primal_app/Database/Model/ActivityCategoryCheckPoint.dart';
import 'package:primal_app/Database/Model/CategoryMaster.dart';
import 'package:primal_app/Database/Model/Nc.dart';

class MasterSyncService {
  final UserDao userDao = UserDao();
  final UserRoleDao userRoleDao = UserRoleDao();
  final UserRoleMasterDao userRoleMasterDao = UserRoleMasterDao();
  final ProjectDao projectDao = ProjectDao();
  final ProjectBuildingTowerDao projectBuildingTowerDao = ProjectBuildingTowerDao();
  final ProjectFloorLevelDao projectFloorLevelDao = ProjectFloorLevelDao();
  final ProjectAreaDao projectAreaDao = ProjectAreaDao();
  final ActivityDao activityDao = ActivityDao();
  final ActivityCategoryDao activityCategoryDao = ActivityCategoryDao();
  final ActivityCategoryCheckPointDao activityCategoryCheckPointDao = ActivityCategoryCheckPointDao();
  final CategoryMasterDao categoryMasterDao = CategoryMasterDao();
  final NcDao ncDao = NcDao();
  final Location4Dao location4dao = Location4Dao();
  final NcChainDao ncChainDao = NcChainDao();
  final NcNoteDao ncNoteDao = NcNoteDao();
  final AuditCycleDao auditCycleDao = AuditCycleDao();
  final AuditDetailDao auditDetailDao = AuditDetailDao();

  Future<void> saveData(Map<String, dynamic> data) async {
    // Helper function for upsert
    Future<void> upsert<T>(
        List<Map<String, dynamic>>? items,
        Future<T?> Function(int intId) getByServerId,
        Future<void> Function(T model) insert,
        Future<void> Function(T model) update,
        T Function(Map<String, dynamic> map) fromMap,
        ) async {
      if (items == null || items.isEmpty) return;
      for (var item in items) {
        if (item['intId'] == null) continue;

        final existing = await getByServerId(item['intId']);
        final model = fromMap(item);

        if (existing == null) {
          await insert(model);
        } else {
          // Preserve sembastId for update
          (model as dynamic).sembastId = (existing as dynamic).sembastId;
          await update(model);
        }
      }
    }

    // Helper function to safely cast dynamic lists
    List<Map<String, dynamic>>? castList(dynamic list) {
      if (list == null) return null;
      return (list as List).cast<Map<String, dynamic>>();
    }

    // Users
    await upsert<User>(
      castList(data['tbl_users']),
      userDao.getByServerId,
          (u) async => userDao.insert(u),
          (u) async => userDao.update(u),
          (map) => User.fromMap(map),
    );

    // User Roles
    await upsert<UserRole>(
      castList(data['tbl_user_roles']),
      userRoleDao.getByServerId,
          (r) async => userRoleDao.insert(r),
          (r) async => userRoleDao.update(r),
          (map) => UserRole.fromMap(map),
    );

    // User Role Master
    await upsert<UserRoleMaster>(
      castList(data['tbl_user_role_master']),
      userRoleMasterDao.getByServerId,
          (r) async => userRoleMasterDao.insert(r),
          (r) async => userRoleMasterDao.update(r),
          (map) => UserRoleMaster.fromMap(map),
    );

    // Projects
    await upsert<Project>(
      castList(data['tbl_projects']),
      projectDao.getByServerId,
          (p) async => projectDao.insert(p),
          (p) async => projectDao.update(p),
          (map) => Project.fromMap(map),
    );

    // Towers
    await upsert<ProjectBuildingTower>(
      castList(data['tbl_project_building_tower']),
      projectBuildingTowerDao.getByServerId,
          (t) async => projectBuildingTowerDao.insert(t),
          (t) async => projectBuildingTowerDao.update(t),
          (map) => ProjectBuildingTower.fromMap(map),
    );

    // Floors
    await upsert<ProjectFloorLevel>(
      castList(data['tbl_project_floor_level']),
      projectFloorLevelDao.getByServerId,
          (f) async => projectFloorLevelDao.insert(f),
          (f) async => projectFloorLevelDao.update(f),
          (map) => ProjectFloorLevel.fromMap(map),
    );

    // Areas
    await upsert<ProjectArea>(
      castList(data['tbl_project_area']),
      projectAreaDao.getByServerId,
          (a) async => projectAreaDao.insert(a),
          (a) async => projectAreaDao.update(a),
          (map) => ProjectArea.fromMap(map),
    );

    // Activities
    await upsert<Activity>(
      castList(data['tbl_activity']),
      activityDao.getByServerId,
          (a) async => activityDao.insert(a),
          (a) async => activityDao.update(a),
          (map) => Activity.fromMap(map),
    );

    // Activity Categories
    await upsert<ActivityCategory>(
      castList(data['tbl_activity_category']),
      activityCategoryDao.getByServerId,
          (a) async => activityCategoryDao.insert(a),
          (a) async => activityCategoryDao.update(a),
          (map) => ActivityCategory.fromMap(map),
    );

    // Checkpoints
    await upsert<ActivityCategoryCheckPoint>(
      castList(data['tbl_activity_category_check_point']),
      activityCategoryCheckPointDao.getByServerId,
          (a) async => activityCategoryCheckPointDao.insert(a),
          (a) async => activityCategoryCheckPointDao.update(a),
          (map) => ActivityCategoryCheckPoint.fromMap(map),
    );

    // Category Master
    await upsert<CategoryMaster>(
      castList(data['tbl_category_master']),
      categoryMasterDao.getByServerId,
          (c) async => categoryMasterDao.insert(c),
          (c) async => categoryMasterDao.update(c),
          (map) => CategoryMaster.fromMap(map),
    );

    // NC
    await upsert<Nc>(
      castList(data['tbl_nc']),
      ncDao.getByServerId,
          (n) async => ncDao.insert(n),
          (n) async => ncDao.update(n),
          (map) => Nc.fromMap(map),
    );

    // NC Chain
    await upsert<NcChain>(
      castList(data['tbl_nc_chain']),
      ncChainDao.getByServerId,
          (n) async => ncChainDao.insert(n),
          (n) async => ncChainDao.update(n),
          (map) => NcChain.fromMap(map),
    );

    // Location4
    await upsert<Location4>(
      castList(data['tbl_location4']),
      location4dao.getByServerId,
          (l) async => location4dao.insert(l),
          (l) async => location4dao.update(l),
          (map) => Location4.fromMap(map),
    );

    // NC Note
    await upsert<NcNote>(
      castList(data['tbl_nc_note']),
      ncNoteDao.getByServerId,
          (n) async => ncNoteDao.insert(n),
          (n) async => ncNoteDao.update(n),
          (map) => NcNote.fromMap(map),
    );

    // Audit Cycle
    await upsert<AuditCycle>(
      castList(data['tbl_audit_cycle']),
      auditCycleDao.getByServerId,
          (a) async => auditCycleDao.insert(a),
          (a) async => auditCycleDao.update(a),
          (map) => AuditCycle.fromMap(map),
    );

    // Audit Details
    await upsert<AuditDetail>(
      castList(data['tbl_audit_details']),
      auditDetailDao.getByServerId,
          (a) async => auditDetailDao.insert(a),
          (a) async => auditDetailDao.update(a),
          (map) => AuditDetail.fromMap(map),
    );
  }

}
