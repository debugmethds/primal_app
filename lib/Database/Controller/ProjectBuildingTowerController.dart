import 'package:get/get.dart';
import 'package:primal_app/Database/Dao/ProjectBuildingTowerDao.dart';
import 'package:primal_app/Database/Model/ProjectBuildingTower.dart';

class ProjectBuildingTowerController extends GetxController {
  final ProjectBuildingTowerDao _dao = ProjectBuildingTowerDao();

  /// Reactive variables
  var towers = <ProjectBuildingTower>[].obs;
  var towersNamesList = <String>[].obs;
  var selectedTower = Rx<ProjectBuildingTower?>(null);
  var isLoading = false.obs;
  RxString selectedBuilding = "".obs;

  /// Load all towers
  Future<void> loadAll(projectId) async {
    isLoading.value = true;
    // final list = await _dao.getAll();
    final list = await _dao.getByProjectId(projectId);

    towers.assignAll(list);
    towersNamesList.clear();
    towers.forEach((e){
      towersNamesList.add(e.buildingTowerName);
    });
    if(towers.isNotEmpty){
      selectedBuilding.value = towers[0].buildingTowerName;
    }
    isLoading.value = false;
  }

  /// Insert
  Future<void> addTower(ProjectBuildingTower tower) async {
    final id = await _dao.insert(tower);
    tower.sembastId = id;
    towers.add(tower);
  }

  /// Update
  Future<void> updateTower(ProjectBuildingTower tower) async {
    await _dao.update(tower);

    final index = towers.indexWhere((t) => t.sembastId == tower.sembastId);
    if (index != -1) {
      towers[index] = tower;
      towers.refresh();
    }
  }

  /// Delete
  Future<void> deleteTower(ProjectBuildingTower tower) async {
    await _dao.delete(tower);
    towers.removeWhere((t) => t.sembastId == tower.sembastId);
  }

  /// Get by server intId
  Future<void> selectByServerId(int intId) async {
    final tower = await _dao.getByServerId(intId);
    selectedTower.value = tower;
  }
  Future<ProjectBuildingTower> getBySembastId(int sembastId) async {
    final act = await _dao.getBySembastId(sembastId);
    // selectedTower.value = act;
    return act!;
  }
}
