import 'package:get/get.dart';
import 'package:primal_app/Database/Dao/ProjectFloorLevelDao.dart';
import 'package:primal_app/Database/Model/ProjectFloorLevel.dart';

class ProjectFloorLevelController extends GetxController {
  final ProjectFloorLevelDao _dao = ProjectFloorLevelDao();
  var selectedFloor = Rx<ProjectFloorLevel?>(null);

  /// Reactive variables
  var floorLevels = <ProjectFloorLevel>[].obs;
  var floorNamesList = <String>[].obs;
  var selectedFloorLevel = Rx<ProjectFloorLevel?>(null);
  RxString selectedFloorValue = "".obs;
  var isLoading = false.obs;


  /// Load all floor levels
  Future<void> loadAll() async {
    isLoading.value = true;
    final list = await _dao.getAll();
    floorLevels.assignAll(list);
    floorNamesList.clear();
    floorLevels.forEach((e){
      floorNamesList.add(e.buildingFloorLevelName);
    });
    if(floorLevels.isNotEmpty){
      selectedFloorValue.value = floorLevels[0].buildingFloorLevelName;
    }
    isLoading.value = false;
  }

  /// Insert
  Future<void> addFloorLevel(ProjectFloorLevel floorLevel) async {
    final id = await _dao.insert(floorLevel);
    floorLevel.sembastId = id;
    floorLevels.add(floorLevel);
  }

  /// Update
  Future<void> updateFloorLevel(ProjectFloorLevel floorLevel) async {
    await _dao.update(floorLevel);

    final index = floorLevels.indexWhere((f) => f.sembastId == floorLevel.sembastId);
    if (index != -1) {
      floorLevels[index] = floorLevel;
      floorLevels.refresh();
    }
  }

  /// Delete
  Future<void> deleteFloorLevel(ProjectFloorLevel floorLevel) async {
    await _dao.delete(floorLevel);
    floorLevels.removeWhere((f) => f.sembastId == floorLevel.sembastId);
  }

  /// Get by server intId
  Future<void> selectByServerId(int intId) async {
    final floorLevel = await _dao.getByServerId(intId);
    selectedFloorLevel.value = floorLevel;
  }

  /// Get by server intId
  Future<ProjectFloorLevel> getBySembastId(int sembastId) async {
    final floorLevel = await _dao.getBySembastId(sembastId);
    return floorLevel!;
  }

  Future<void> loadByProjectBuildingTowerId(int towerId) async {
    isLoading.value = true;
    final list = await _dao.getByProjectBuildingTowerId(towerId);
    floorLevels.clear();
    floorLevels.assignAll(list);

    // Update floor names list for dropdowns, etc.
    floorNamesList.clear();
    for (var e in floorLevels) {
      floorNamesList.add(e.buildingFloorLevelName);
    }

    if (floorLevels.isNotEmpty) {
      selectedFloorValue.value = floorLevels[0].buildingFloorLevelName;
    }

    isLoading.value = false;
  }
}
