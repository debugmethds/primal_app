import 'package:get/get.dart';
import 'package:primal_app/Database/Dao/ProjectAreaDao.dart';
import 'package:primal_app/Database/Model/ProjectArea.dart';

class ProjectAreaController extends GetxController {
  final ProjectAreaDao _dao = ProjectAreaDao();

  /// Reactive variables
  var projectAreas = <ProjectArea>[].obs;
  var projectAreasNameList = <String>[].obs;
  var selectedProjectArea = Rx<ProjectArea?>(null);
  var isLoading = false.obs;
  RxString selectedProjectAreaValue= "".obs;

  Future<void> loadByFloorLevelId(int floorLevelId) async {
    isLoading.value = true;
    final list = await _dao.getByFloorLevelId(floorLevelId);
    projectAreas.clear();
    projectAreas.assignAll(list);


    for (var e in projectAreas) {
      projectAreasNameList.add(e.projectAreaName); // assuming ProjectArea has projectAreaName
    }

    isLoading.value = false;
  }

  /// Load all project areas
  Future<void> loadAll() async {
    isLoading.value = true;
    final list = await _dao.getAll();
    projectAreas.assignAll(list);
    projectAreasNameList.clear();
    projectAreas.forEach((e){
      projectAreasNameList.add(e.projectAreaName);
    });
    if(projectAreas.isNotEmpty){
      selectedProjectAreaValue.value = projectAreas[0].projectAreaName;
    }
    isLoading.value = false;
  }

  /// Insert
  Future<void> addProjectArea(ProjectArea projectArea) async {
    final id = await _dao.insert(projectArea);
    projectArea.sembastId = id;
    projectAreas.add(projectArea);
  }

  /// Update
  Future<void> updateProjectArea(ProjectArea projectArea) async {
    await _dao.update(projectArea);

    final index = projectAreas.indexWhere((p) => p.sembastId == projectArea.sembastId);
    if (index != -1) {
      projectAreas[index] = projectArea;
      projectAreas.refresh();
    }
  }

  /// Delete
  Future<void> deleteProjectArea(ProjectArea projectArea) async {
    await _dao.delete(projectArea);
    projectAreas.removeWhere((p) => p.sembastId == projectArea.sembastId);
  }

  /// Get by server intId
  Future<void> selectByServerId(int intId) async {
    final projArea = await _dao.getByServerId(intId);
    selectedProjectArea.value = projArea;
  }
  Future<ProjectArea> getBySembastId(int sembastId) async {
    final act = await _dao.getBySembastId(sembastId);
    selectedProjectArea.value = act;
    return act!;
  }
}
