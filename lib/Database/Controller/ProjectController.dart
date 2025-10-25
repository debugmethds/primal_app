import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:primal_app/Authentication/Model/DashboardItemDataModel.dart';
import 'package:primal_app/Database/Dao/ProjectDao.dart';
import 'package:primal_app/Database/Model/Project.dart';
import 'package:primal_app/Routing/AppRoutes.dart';

class ProjectController extends GetxController {
  final ProjectDao _projectDao = ProjectDao();

  var projects = <Project>[].obs;
  var selectedProject = Rx<Project?>(null);
  var isLoading = false.obs;
  RxInt projectLevelPendings = 0.obs;
  RxInt projectLevelTotals = 0.obs;
  Color? projectCompletionStatusColorCode = Colors.grey.shade200;
  Color? ncCompletionStatusColorCode = Colors.grey.shade200;
  Color? auditCompletionStatusColorCode = Colors.grey.shade200;

  RxList<DashboardItemDataModel> dashboardItems = [
    // DashboardItemDataModel(
    //   title: "MAT",
    //   subtitle: "Material Testing",
    //   pending: 0,
    //   total: 0,
    //   offline: 0,
    //   assetImage: 'assets/ic_mat.png',
    //   color: 0xFF9C27B0,
    //   routes: Routes.SELECT_LOCATION,
    //   pendingRoutes: Routes.CHECK_STATUS,
    //   totalRoutes: Routes.TOTAL_NC,
    //   offlineRoutes: Routes.TOTAL_NC,
    //   progressColor: 0xFF4CAF50,
    // ),
    // DashboardItemDataModel(
    //   title: "QA/RFIC",
    //   subtitle: "Issue Management",
    //   pending: 0,
    //   total: 0,
    //   offline: 0,
    //   assetImage: 'assets/ic_qa.png',
    //   routes: Routes.SELECT_LOCATION,
    //   color: 0xFFFF9800,
    //   pendingRoutes: Routes.CHECK_STATUS,
    //   totalRoutes: Routes.TOTAL_NC,
    //   offlineRoutes: Routes.TOTAL_NC,
    //   progressColor: 0xFFF44336,
    // ),
    DashboardItemDataModel(
      title: "NC",
      subtitle: "Non Conformance",
      pending: 0,
      total: 0,
      offline: 0,
      assetImage: 'assets/nc_icon.png',
      routes: Routes.SELECT_LOCATION,
      color: 0xFFFFEB3B,
      progressValue: 0,
      pendingRoutes: Routes.NC_REVIEW,
      totalRoutes: Routes.NC_REVIEW,
      offlineRoutes: Routes.NC_REVIEW,
      progressColor: Colors.grey.shade200,
    ),
    DashboardItemDataModel(
      title: "Audit",
      subtitle: "Site Inspection",
      pending: 0,
      total: 0,
      offline: 0,
      progressValue: 0,
      assetImage: 'assets/audit_icon.png',
      routes: Routes.SELECT_AUDIT_LOCATION,
      color: 0xFF2196F3,
      pendingRoutes: Routes.REVIEW_AUDIT,
      totalRoutes: Routes.REVIEW_AUDIT,
      offlineRoutes: Routes.REVIEW_AUDIT,
      progressColor: Colors.grey.shade200,
    ),
  ].obs;

  Future<void> loadProjects() async {
    print("loading projects");
    isLoading.value = true;
    final list = await _projectDao.getAll();
    print("project list length ${list.length}");
    projects.clear();
    projects.assignAll(list);
    if(projects.isNotEmpty){
      selectedProject.value = projects[0];
      print("setting selected project value ${selectedProject.value}");
    }
    getProjectDetails();
    isLoading.value = false;
  }

  Future<void> addProject(Project project) async {
    final id = await _projectDao.insert(project);
    project.sembastId = id;
    projects.add(project);

  }

  Future<void> updateProject(Project project) async {
    await _projectDao.update(project);
    final index = projects.indexWhere((p) => p.sembastId == project.sembastId);
    if (index != -1) {
      projects[index] = project;
      projects.refresh();
    }
  }

  Future<void> deleteProject(Project project) async {
    await _projectDao.delete(project);
    projects.removeWhere((p) => p.sembastId == project.sembastId);
  }

  Future<void> selectProjectByServerId(int intId) async {
    final proj = await _projectDao.getByServerId(intId);
    selectedProject.value = proj;
  }

  Future<Project?> getBySembastId(int sembastId) async {
    final proj = await _projectDao.getBySembastId(sembastId);
    return proj;
  }


  void getProjectDetails() {
    projectLevelTotals.value = 0;
    projectLevelPendings.value = 0;
    dashboardItems.forEach((element) {
      projectLevelPendings.value = projectLevelPendings.value + element.pending;
      projectLevelTotals.value = projectLevelTotals.value + element.total;
    },);

    overallProjectStatus();


  }

  void overallProjectStatus() {
    projectCompletionStatusColorCode = Colors.grey.shade200;
    print("projectLevelTotals.value>>> ${projectLevelTotals.value}>>>>${projectLevelPendings.value}");
    print("overallProjectStatus>>>> ${(((projectLevelTotals.value - projectLevelPendings.value) /  projectLevelTotals.value) * 100)}");
    if (projectLevelTotals.value > 0 && (((projectLevelTotals.value - projectLevelPendings.value) /  projectLevelTotals.value) * 100).round() <= 33) {
        projectCompletionStatusColorCode = Colors.red;
    }else if (projectLevelTotals.value > 0 && (((projectLevelTotals.value - projectLevelPendings.value) /  projectLevelTotals.value) * 100).round() > 33 && (((projectLevelTotals.value - projectLevelPendings.value) /  projectLevelTotals.value) * 100).round() <= 67) {
      projectCompletionStatusColorCode = Colors.amber;
    }else  if (projectLevelTotals.value > 0 && (((projectLevelTotals.value - projectLevelPendings.value) /  projectLevelTotals.value) * 100).round() > 67) {
      projectCompletionStatusColorCode = Colors.green;
    }
  }
  void ncProjectStatus({pendingNc,totalNc}) {

    dashboardItems.forEach((element) {
      if(element.title=="NC"){
        element.progressColor = Colors.grey.shade200;
        if(totalNc > 0) {
          element.progressValue = (((totalNc - pendingNc) / totalNc));
          print("qwerty>>>> ${element.progressValue}");
          if ((((totalNc - pendingNc) / totalNc) * 100).round() <= 33) {
            element.progressColor = Colors.red;
          } else if ((((totalNc - pendingNc) / totalNc) * 100).round() > 33 &&
              (((totalNc - pendingNc) / totalNc) * 100).round() <= 67) {
            element.progressColor = Colors.amber;
          } else if ((((totalNc - pendingNc) / totalNc) * 100).round() > 67) {
            element.progressColor = Colors.green;
          }
        }
      }
    },);


  }
  void auditProjectStatus({pendingAudit,totalAudit}) {

    dashboardItems.forEach((element) {
      if(element.title=="Audit") {
        element.progressColor = Colors.grey.shade200;
        if (totalAudit > 0) {
          element.progressValue = (((totalAudit - pendingAudit) / totalAudit));
          if ((((totalAudit - pendingAudit) / totalAudit) * 100).round() <= 33) {
            element.progressColor = Colors.green;
          } else if ((((totalAudit - pendingAudit) / totalAudit) * 100).round() > 33 &&
              (((totalAudit - pendingAudit) / totalAudit) * 100).round() <= 67) {
            element.progressColor = Colors.amber;
          } else if ((((totalAudit - pendingAudit) / totalAudit) * 100).round() > 67) {
            element.progressColor = Colors.red;
          }
        }
      }
    },);


  }
}
