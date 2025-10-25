import 'package:get/get.dart';
import 'package:primal_app/Database/Model/Nc.dart';
import 'package:primal_app/Database/Model/User.dart';
import 'package:primal_app/Database/Service/AppDatabase.dart';
import 'package:primal_app/Networking/Service/MasterSyncService.dart';
import 'package:primal_app/Networking/Service/SyncApiService.dart';
import 'package:primal_app/Utils/PreferenceManager.dart';

class SyncController extends GetxController {
  final isLoading = false.obs;
  final isDataSyncLoading = false.obs;
  final SyncApiService _api = SyncApiService();
  final MasterSyncService _master = MasterSyncService();
  final prefServices = PreferenceManager();

  /// 🔹 Push pending file uploads
  Future<void> pushPendingFiles() async {
    isDataSyncLoading.value = true;
    print("⬆️ Starting file sync...");
    final response = await _api.pushPendingFiles();
    if (response.error == false) {
      print("✅ Files synced successfully: ${response.message}");
    } else {
      print("❌ File sync failed: ${response.message}");
    }
    isDataSyncLoading.value = false;
  }

  Future<void> pushLocalData() async {
    isDataSyncLoading.value = true;
    print("pushing local to server....");
    final response = await SyncApiService().pushAllData();
    if (response.error == false && response.status == 200) {
      print("✅ Data pushed successfully: ${response.message}");
    } else {
      print("❌ Push failed: ${response.message}");
    }
    isDataSyncLoading.value = false;
  }


  Future<void> syncAll() async {
    isLoading.value = true;
    isDataSyncLoading.value = true;
    print("Sending post params in sync ${PreferenceManager().getUserId()} ${PreferenceManager().getToken()}");

    final response = await _api.syncAllData();
    Future.delayed(const Duration(milliseconds: 1500), () {
      isLoading.value = false;
      isDataSyncLoading.value = false;
    });


    if (response.error == false && response.data != null) {
      await AppDatabase.instance.resetDatabase();
      print("data before insert ${response.data["tbl_projects"]}");
      await _master.saveData(response.data);
      print("✅ Data synced successfully");

      // 🔑 Save last sync date
      final lastSync = response.data['user_last_sync_date'];
      if (lastSync != null && lastSync.toString().isNotEmpty) {
        await prefServices.saveLastSync(lastSync: lastSync.toString());
        print("Saving lastSync $lastSync");
      }

      /// Fetch back from DB and print
      await _printSavedData();
    } else {
      print("❌ Sync failed: ${response.message}");
    }
  }


  Future<void> _printSavedData() async {
    List<User> userList = await _master.userDao.getAll();
    userList.forEach((e){
      print("user item userid ${e.intId} ${e.userName} and user role ${e.roleEnum}");
    });
    print("📂 Users: ${await _master.userDao.getAll()}");
    print("📂 UserRoles: ${await _master.userRoleDao.getAll()}");
    print("📂 UserRoleMaster: ${await _master.userRoleMasterDao.getAll()}");

    print("📂 Projects: ${await _master.projectDao.getAll()}");
    print("📂 ProjectTowers: ${await _master.projectBuildingTowerDao.getAll()}");
    print("📂 ProjectFloorLevels: ${await _master.projectFloorLevelDao.getAll()}");
    print("📂 ProjectAreas: ${await _master.projectAreaDao.getAll()}");

    print("📂 Activities: ${await _master.activityDao.getAll()}");
    print("📂 ActivityCategories: ${await _master.activityCategoryDao.getAll()}");
    print("📂 CheckPoints: ${await _master.activityCategoryCheckPointDao.getAll()}");

    print("📂 CategoryMasters: ${await _master.categoryMasterDao.getAll()}");
    print("📂 NCs: ${await _master.ncDao.getAll()}");
    print("📂 NcChain: ${await _master.ncChainDao.getAll()}");
    List<Nc> ncList = await _master.ncDao.getAll();
    ncList.forEach((e){
      print("nc status ${e.nc_confirm ?? "----"}");
    });
  }
}
