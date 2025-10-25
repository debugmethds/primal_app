import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:primal_app/Database/Controller/ActivityCategoryCheckPointController.dart';
import 'package:primal_app/Database/Controller/ActivityCategoryController.dart';
import 'package:primal_app/Database/Controller/ActivityController.dart';
import 'package:primal_app/Database/Controller/Location4Controller.dart';
import 'package:primal_app/Database/Controller/ProjectAreaController.dart';
import 'package:primal_app/Database/Controller/ProjectBuildingTowerController.dart';
import 'package:primal_app/Database/Controller/ProjectController.dart';
import 'package:primal_app/Database/Controller/ProjectFloorLevelController.dart';
import 'package:primal_app/Database/Dao/NcChainDao.dart';
import 'package:primal_app/Database/Dao/NcDao.dart';
import 'package:primal_app/Database/Model/ActivityCategory.dart';
import 'package:primal_app/Database/Model/ActivityCategoryCheckPoint.dart';
import 'package:primal_app/Database/Model/Location4.dart';
import 'package:primal_app/Database/Model/Nc.dart';
import 'package:primal_app/Database/Model/NcChain.dart';
import 'package:primal_app/Database/Model/ProjectArea.dart';
import 'package:primal_app/Database/Model/ProjectFloorLevel.dart';
import 'package:primal_app/Database/Model/User.dart';
import 'package:primal_app/NC/Pages/MediaPage.dart';
import 'package:primal_app/Utils/NcContants.dart';
import 'package:primal_app/Utils/PreferenceManager.dart';

import '../Model/Activity.dart';
import '../Model/ProjectBuildingTower.dart';

class NcController extends GetxController {

  List<String> dropDownList = ["All","Offline","Open","Rectified","Closed","Approved"];
  String selActionType = "All";
  List<Nc> selectedList = [];

  final List<Map<String, dynamic>> buttons = [
    {
      'icon': Icons.location_on,
      'label': 'Select location',
      "isSelected":true
    },
    {
      'icon': Icons.category,
      'label': 'Select Category',
      "isSelected":false
    },
    {
      'icon': Icons.storage,
      'label': 'Connect Server',
      "isSelected":false
    },
    {
      'icon': Icons.library_add_check_rounded,
      'label': 'Check Status',
      "isSelected":false
    },
  ];

  final NcDao _dao = NcDao();

  /// Reactive variables
  var ncList = <Nc>[].obs;
  var ncListStatusFiltered = <Nc>[].obs;
  var selectedNc = Rx<Nc?>(null);
  var selectedUserToIntimate = Rx<User?>(null);
  var selectedUserToApprove = Rx<User?>(null);

  var isLoading = false.obs;
  var isLoadingNcDetails = false.obs;
  // var selectedImageList = <FileInfoModel>[].obs;

  var activityList = <Activity>[].obs;
  var categoryList = <ActivityCategory>[].obs;
  var checkpointList = <ActivityCategoryCheckPoint>[].obs;
  var location1List = <ProjectBuildingTower>[].obs;
  var location2List = <ProjectFloorLevel>[].obs;
  var location3List = <ProjectArea>[].obs;
  var location4List = <Location4>[].obs;

  var selectedLocation1 = Rx<ProjectBuildingTower?>(null);
  var selectedLocation2 = Rx<ProjectFloorLevel?>(null);
  var selectedLocation3 = Rx<ProjectArea?>(null);
  var selectedLocation4 = Rx<Location4?>(null);


  RxInt selectedIndex = 0.obs;

  Future<List<Nc>> getNcFromChainByStatuses(List<String> statusList) async {
    // if no statuses passed → use all statuses
    final filterStatuses = statusList;

    print("Fetching NCs with statuses: $filterStatuses");

    final uniqueMap = <int, NcChain>{};

    // fetch chains for the given statuses
    final ncChains = await NcChainDao().getChainsByUserProjectAndStatus(
      filterStatuses,
      Get.put(ProjectController()).selectedProject.value!.intId!,
      PreferenceManager().getUserId(),
    );

    print("Fetched ${ncChains.length} chains from DB");

    for (var chain in ncChains) {
      uniqueMap[chain.ncId] = chain; // overwrite if duplicate ncId
    }

    final uniqueNcChains = uniqueMap.values.toList();

    final List<Nc> result = [];

    for (var e in uniqueNcChains) {
      print("Fetching NC for chain ncId=${e.ncId}, status=${e.nc_status}");
      Nc? nc = await selectBySembastId(e.ncId);
      if (nc != null) {
        print("Adding NC: ${nc.observation}");
        result.add(nc);
      } else {
        print("NC was null for ncId=${e.ncId}");
      }
    }

    print("✅ Final NC list length=${result.length}");
    return result;
  }


  Future<void> getNcFromAllChains() async {
    // ✅ all statuses
    const allStatuses = NcConstants.NC_STATUS_LIST;

    final uniqueMap = <int, NcChain>{};

    // ✅ fetch chains for each status group
    for (final status in allStatuses) {
      final ncChains = await NcChainDao().getChainsByUserProjectAndStatus(
        [status],
        Get.put(ProjectController()).selectedProject.value!.intId!,
        PreferenceManager().getUserId(),
      );

      print("Fetched ${ncChains.length} chains for status=$status");

      for (var chain in ncChains) {
        uniqueMap[chain.ncId] = chain; // keeps last occurrence
      }
    }

    // ✅ convert to list
    final uniqueNcChains = uniqueMap.values.toList();

    ncListStatusFiltered.clear();
    for (var e in uniqueNcChains) {
      print("Fetching NC for chain ncId=${e.ncId}, status=${e.nc_status}");
      Nc? nc = await selectBySembastId(e.ncId);
      if (nc != null) {
        print("Adding NC: ${nc.observation}");
        ncListStatusFiltered.add(nc);
        ncListStatusFiltered.refresh();
      } else {
        print("NC was null for ncId=${e.ncId}");
      }
    }

    if (ncListStatusFiltered.isNotEmpty) {
      print("✅ Final ncList length=${ncListStatusFiltered.length}, first item status=${ncListStatusFiltered[0].nc_status}");
    } else {
      print("⚠️ No NCs found across statuses");
    }
  }


  Future<void> getNcFromChain() async{
    List<NcChain> ncChain = await NcChainDao()
        .getChainsByUserAndProject(PreferenceManager().getUserId(), Get.put(ProjectController()).selectedProject.value!.intId!);
    List<NcChain> alllist = await NcChainDao().getAll();
    alllist.forEach((e){
      print("nc id from chain ${e.ncId} project id ${e.projectId} createdBy ${e.createdById} updateBy ${e.updatedById} and status  ${e.nc_status} approver ");
    });
    print("nc all list ${alllist.length}");

    print("nc chain list ${ncChain.length}");
    final Map<int, NcChain> uniqueMap = {};
    for (var chain in ncChain) {
      uniqueMap[chain.ncId] = chain; // overwrites if ncId already exists
    }

    ncList.clear();
    List<NcChain> uniqueNcChains = uniqueMap.values.toList();
    for (var e in uniqueNcChains) {
      print("fetching for ${e.ncId} from chain");
      Nc? nc = await selectBySembastId(e.ncId);
      if (nc != null) {
        print("nc adding item to list ${nc.observation}");
        ncList.add(nc);
        ncList.refresh();
      } else {
        print("nc was null from chain");
      }
    }

    print("final nc list from chain ${ncList.length}");
    // uniqueNcChains.forEach((e) async{
    //   print("fetching for ${e.ncId} from chain");
    //   Nc? nc = await selectBySembastId(e.ncId);
    //   if (nc != null){
    //     print("nc adding item to list ${nc.observation}");
    //     ncList.add(nc);
    //     ncList.refresh();
    //   }else{
    //     print("nc was null from chain");
    //   }
    // });
    // print("final nc list from chain ${ncList.length}");
  }


  /// Load all NCs
  Future<List<Nc>> loadAll({projectId}) async {
    isLoading.value = true;
    isLoadingNcDetails.value = true;
    // final list = await _dao.getByProjectId(projectId);
    final list = await _dao.getByProjectAndUser(projectId, PreferenceManager().getUserId());
    // final list = await _dao.getAll();
    ncList.clear();
    ncList.assignAll(list);
    print("ncList>>> load all  $ncList");
    ncList.forEach((e){
      print("NC item project id ${e.projectId} and confirm status ${e.nc_confirm} root ${e.rootCause} "
          "correction ${e.correctionDetail} action ${e.actionPlan} intimate to ${e.intimatedTo} approver to ${e.checkerId}");
    });
    activityList.clear();
    categoryList.clear();
    checkpointList.clear();
    location1List.clear();
    location2List.clear();
    location3List.clear();
    location4List.clear();
    ncList.forEach((e){
      print("nc me cat id ${e.activityCategoryId}");
    });
    await Future.forEach(ncList, (element) async {
      try {
        Activity? activity = await Get.put(ActivityController()).getActivityBySembastId(element.activityId);
        if (activity != null){
          activityList.add(activity);
        }else{
          print("Activity was null");
        }

        ActivityCategory? category = await Get.put(ActivityCategoryController()).getBySembastId(element.activityCategoryId);
        if (category != null){
          categoryList.add(category);
        }else{
          print("Category was null");
        }

        ActivityCategoryCheckPoint checkpoint =
        await Get.put(ActivityCategoryCheckPointController()).getBySembastId(element.activityCategoryCheckPointId);
        checkpointList.add(checkpoint);

        ProjectBuildingTower location1 =
        await Get.put(ProjectBuildingTowerController()).getBySembastId(element.projectBuildingTowerId);
        location1List.add(location1);

        ProjectFloorLevel location2 =
        await Get.put(ProjectFloorLevelController()).getBySembastId(element.projectFloorLevelId);
        location2List.add(location2);

        ProjectArea location3 =
        await Get.put(ProjectAreaController()).getBySembastId(element.projectAreaId);
        location3List.add(location3);

        Location4? location4 = await Get.put(Location4Controller()).getBySembastId(element.location4!);
        if (location4 != null)
        location4List.add(location4);
      } catch (e, st) {
        print("❌ Error while processing element: $e");
        print(st);
      }
    });
    isLoadingNcDetails.value = false;

    print("✅ activityList>>> ${activityList.length}");
    print("✅ categoryList>>> ${categoryList.length}");
    print("✅ checkpointList>>> ${checkpointList.length}");
    print("✅ location1List>>> ${location1List.length}");
    print("✅ location2List>>> ${location2List.length}");
    print("✅ location3List>>> ${location3List.length}");
    print("✅ location4List>>> ${location4List.length}");

    isLoading.value = false;
    return list;
  }

  // Fetch NCs by confirm status
  Future<List<Nc>> getByConfirmStatusAndProjectId({status, projectId}) async {
    print("fetching nc for status $status and projectId $projectId");
    isLoading.value = true;
    final list = await _dao.getByConfirmStatusProjectAndUser(status, projectId, PreferenceManager().getUserId());
    print("fetched nc List $list");
    isLoading.value = false;
    return list;
  }

  Future<List<Nc>> getUnsyncedNc(projectId) async {
    isLoading.value = true;
    final list = await _dao.getUnsyncedNcsByProjectAndUser(projectId, PreferenceManager().getUserId());
    isLoading.value = false;
    return list;
  }


  /// Insert
  Future<dynamic> addNc(Nc nc) async {
    final id = await _dao.insert(nc);
    nc.sembastId = id;
    ncList.add(nc);
    return nc.sembastId;

  }

  /// Update
  Future<void> updateNc(Nc nc) async {
    await _dao.update(nc);

    final index = ncList.indexWhere((n) => n.sembastId == nc.sembastId);
    if (index != -1) {
      ncList[index] = nc;
      ncList.refresh();
    }
  }

  /// Delete
  Future<void> deleteNc(Nc nc) async {
    await _dao.delete(nc);
    ncList.removeWhere((n) => n.sembastId == nc.sembastId);
  }

  /// Get by server intId
  Future<void> selectByServerId(int intId) async {
    final nc = await _dao.getByServerId(intId);
    selectedNc.value = nc;
  }

  Future<Nc?> selectBySembastId(int sambastId) async {
    final nc = await _dao.getBySembastId(sambastId);
    selectedNc.value = nc;
    return nc;
  }

}
