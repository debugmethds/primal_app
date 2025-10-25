import 'package:get/get.dart';
import 'package:primal_app/Database/Dao/ActivityCategoryCheckPointDao.dart';
import 'package:primal_app/Database/Model/ActivityCategoryCheckPoint.dart';
import 'package:primal_app/Database/Sync/Service/ActivityCategoryCheckPointSyncService.dart';

class ActivityCategoryCheckPointController extends GetxController {
  final ActivityCategoryCheckPointDao _dao = ActivityCategoryCheckPointDao();

  // create sync service using the same dao
  late final ActivityCategoryCheckPointSyncService _syncService;

  /// Reactive variables
  var checkPoints = <ActivityCategoryCheckPoint>[].obs;
  var selectedCheckPoint = Rx<ActivityCategoryCheckPoint?>(null);
  RxString selectedCheckPointValue = "".obs;
  var checkPointNameList = <String>[].obs;
  var isLoading = false.obs;
  var isSyncing = false.obs; // separate flag for sync operations

  @override
  void onInit() {
    super.onInit();
    _syncService = ActivityCategoryCheckPointSyncService(_dao);
    loadAll();
  }

  /// Load all
  Future<void> loadAll() async {
    isLoading.value = true;
    try {
      final list = await _dao.getAll();
      checkPoints.assignAll(list);
      checkPoints.forEach((e){
        checkPointNameList.add(e.checkPointName);
      });
      if(checkPoints.isNotEmpty){
        selectedCheckPointValue.value = checkPoints[0].checkPointName;
      }
    } finally {
      isLoading.value = false;
    }
  }

  /// Sync: push local -> server and pull server -> local, then reload local list
  Future<void> syncAll() async {
    // prevent concurrent syncs
    if (isSyncing.value) return;

    isSyncing.value = true;
    try {
      // 1) push local unsynced and pull remote in sync service
      await _syncService.sync();

      // 2) reload local DB to update UI
      await loadAll();
    } catch (e, st) {
      // handle/log error
      print('Sync error: $e\n$st');
      rethrow; // optionally rethrow or show UI toast
    } finally {
      isSyncing.value = false;
    }
  }

  /// Insert
  Future<void> addCheckPoint(ActivityCategoryCheckPoint checkPoint) async {
    final id = await _dao.insert(checkPoint);
    checkPoint.sembastId = id;
    checkPoints.add(checkPoint);
  }

  /// Update
  Future<void> updateCheckPoint(ActivityCategoryCheckPoint checkPoint) async {
    await _dao.update(checkPoint);

    final index =
    checkPoints.indexWhere((cp) => cp.sembastId == checkPoint.sembastId);
    if (index != -1) {
      checkPoints[index] = checkPoint;
      checkPoints.refresh();
    }
  }

  /// Delete
  Future<void> deleteCheckPoint(ActivityCategoryCheckPoint checkPoint) async {
    await _dao.delete(checkPoint);
    checkPoints.removeWhere((cp) => cp.sembastId == checkPoint.sembastId);
  }

  /// Get by serverId
  Future<void> selectByServerId(int intId) async {
    final cp = await _dao.getByServerId(intId);
    selectedCheckPoint.value = cp;
  }

  Future<ActivityCategoryCheckPoint> getBySembastId(int sembastId) async {
    final cp = await _dao.getBySembastId(sembastId);
    return cp!;
  }

  /// Get all by categoryId
  Future<void> loadByCategoryId(int categoryId) async {
    isLoading.value = true;
    try {
      checkPoints.clear();
      final list = await _dao.getByCategoryId(categoryId);
      checkPoints.assignAll(list);
      print("checkPoints>>> ${checkPoints.length}");
    } finally {
      isLoading.value = false;
    }
  }

  /// Get all by categoryId
  Future<List<ActivityCategoryCheckPoint>> getCheckpointListByCategoryId(int categoryId) async {
    isLoading.value = true;
    try {
      final list = await _dao.getByCategoryId(categoryId);
      print("checkPoints>>> ${list.length}");
      return list;
    } finally {
      isLoading.value = false;
    }
  }
}
