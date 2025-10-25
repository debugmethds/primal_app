import 'package:get/get.dart';
import 'package:primal_app/Audit/Model/AuditInspectionSummaryDataModel.dart';
import 'package:primal_app/Database/Dao/AuditCycleDao.dart';
import 'package:primal_app/Database/Model/AuditCycleModel.dart';
import 'package:primal_app/Database/Model/AuditDetail.dart';
import 'package:primal_app/Utils/PreferenceManager.dart';

class AuditController extends GetxController {
  var isLoading = false.obs;
  RxInt resultSelColorCode = 0XFFFFFFFF.obs;
  final AuditCycleDao _dao = AuditCycleDao();
  var auditList = <AuditCycle>[].obs;
  var activeAuditList = <AuditCycle>[].obs;
  RxBool isAuditCycleActive = false.obs;
  var hasAuditCompletedList = <bool>[].obs;
  RxBool isAllCheckpointHasNA = false.obs;
  // var isAllCheckpointHasNA = <bool>[].obs;
  Rxn<AuditCycle> activeAuditCycleDateModel = Rxn<AuditCycle>();
  var auditDetails = <AuditDetail>[].obs;

  RxList<AuditInspectionSummaryDataModel> auditSummaryList = <AuditInspectionSummaryDataModel>[].obs;


  Future<List<AuditCycle>> getAuditList() async {
    isLoading.value = true;
    auditList.value = await _dao.getAll();
    print("fetched audit List ${auditList.length}");
    auditList.forEach((element) {
      print("auditListData ${element.intId}");
    },);
    isLoading.value = false;
    return auditList;
  }

  Future<bool> checkActiveAuditByUserId() async {
    bool isAuditCycleFound = false;
    isLoading.value = true;
    auditList.value = await _dao.getAll();
    print("fetched audit List ${auditList.length}");

    auditList.forEach((element) {
      print("element.status>>> ${element.status}");
      if(element.user_id == PreferenceManager().getUserId()){
        isAuditCycleFound = true;
      }

    },);
    print("isAuditCycleFound>>> $isAuditCycleFound}");
    isLoading.value = false;
    return isAuditCycleFound;
  }

  Future<List<AuditCycle>> getActiveAuditList({buildingId}) async {
    isLoading.value = true;
    auditList.value = await _dao.getAll();
    print("fetched audit List ${auditList.length}");
    isAuditCycleActive.value = false;
    auditList.forEach((element) {
      print("element.status>>> ${element.status}");
      if(element.status == "ACTIVE"){
        activeAuditList.add(element);
        print("buildingId>>> $buildingId");
        print("element.projectBuildingTowerId>>> ${element.projectBuildingTowerId}");
        if(buildingId.toString().trim() == element.projectBuildingTowerId.toString().trim()){
          print("element.projectBuildingTowerId>if>> ${element.projectBuildingTowerId}");
          isAuditCycleActive.value = true;
          activeAuditCycleDateModel.value = element;
        }else{
          print("element.projectBuildingTowerId>else>> ${element.projectBuildingTowerId}");
        }
      }

    },);
    print("activeAuditCycleDateModel.value>>> ${activeAuditCycleDateModel.value}");
    isLoading.value = false;
    return auditList;
  }

}