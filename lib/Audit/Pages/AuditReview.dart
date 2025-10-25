import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:primal_app/Database/Model/AuditDetail.dart';
import 'package:primal_app/ProjectStructure/Spacers.dart';

import '../../Database/Controller/ActivityCategoryCheckPointController.dart';
import '../../Database/Controller/ActivityCategoryController.dart';
import '../../Database/Controller/ActivityController.dart';
import '../../Database/Controller/CategoryMasterController.dart';
import '../../Database/Controller/FileInfoController.dart';
import '../../Database/Controller/ProjectController.dart';
import '../../Database/Dao/ActivityDao.dart';
import '../../Database/Dao/AuditCycleDao.dart';
import '../../Database/Dao/AuditDetailDao.dart';
import '../../Database/Dao/CategoryMasterDao.dart';
import '../../Database/Dao/Location4Dao.dart';
import '../../Database/Dao/ProjectAreaDao.dart';
import '../../Database/Dao/ProjectBuildingTowerDao.dart';
import '../../Database/Dao/ProjectFloorLevelDao.dart';
import '../../Database/Dao/UserDao.dart';
import '../../Database/Model/Activity.dart';
import '../../Database/Model/CategoryMaster.dart';
import '../../Database/Model/Location4.dart';
import '../../Database/Model/ProjectArea.dart';
import '../../Database/Model/ProjectBuildingTower.dart';
import '../../Database/Model/ProjectFloorLevel.dart';
import '../../Database/Model/User.dart';
import '../../ProjectStructure/AppTheme.dart';
import '../../ProjectStructure/CustomAppBar.dart';
import '../../ProjectStructure/CustomNavigator.dart';
import '../../ProjectStructure/DropDownSecondary.dart';
import '../../Routing/AppRoutes.dart';
import '../../Utils/PreferenceManager.dart';
import '../../Utils/dateformat.dart';
import '../Controller/AuditController.dart';

class AuditReview extends StatefulWidget {
  const AuditReview({super.key});

  @override
  State<AuditReview> createState() => _AuditReviewState();
}

class _AuditReviewState extends State<AuditReview> {

  List<String> dropDownList = ["All","Offline","Pending","Completed"];
  String selActionType = "All";
  List<Future<List<dynamic>>> allCategoryFutures = [];
  CategoryMasterController categoryMasterController = CategoryMasterController();
  ActivityController activityController = ActivityController();
  ProjectController projectController = Get.put(ProjectController());
  FileInfoController fileInfoController = Get.put(FileInfoController());
  ActivityCategoryController categoryController = ActivityCategoryController();
  AuditController auditController = Get.put(AuditController());
  ActivityCategoryCheckPointController checkpointController = ActivityCategoryCheckPointController();
  var passCheckpointValue = 0;
  var ncCheckpointValue = 0;
  var naCheckpointValue = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      await auditController.getAuditList();
      setState(() {});
    });
  }


  Color _getColorByType(String type) {
    switch (type) {
      case "Pass":
        return Colors.green;
      case "NC":
        return Colors.orange;
      case "NA":
        return Colors.blue;
      case "Pending Checkpoints":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Future<List<List<dynamic>>> fetchAllCategoryData() async {

    await categoryController.loadByActivityId(activityController.selectedActivity.value!.intId!);
    List<int> categoryIds = [];
    categoryController.categories.forEach((element) => categoryIds.add(element.intId!),);
    print("categoryIds>>> ${categoryIds.length}");
    allCategoryFutures.clear();

    for (var categoryId in categoryIds) {
      allCategoryFutures.add(
        Future.wait([
          AuditDetailDao().getByActivityCategoryIdAndResults(auditController.activeAuditCycleDateModel.value!.intId!,categoryId, ['PASS']),
          AuditDetailDao().getByActivityCategoryIdAndResults(auditController.activeAuditCycleDateModel.value!.intId!,categoryId, ['NA']),
          AuditDetailDao().getByActivityCategoryIdAndResults(auditController.activeAuditCycleDateModel.value!.intId!,categoryId, ['NC']),
          checkpointController.getCheckpointListByCategoryId(categoryId),
        ]),
      );
    }
    print("allCategoryFutures>>> ${allCategoryFutures.length}");

    return Future.wait(allCategoryFutures);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: "Back to dashboard",
      ),
      body: Container(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            vSpacer(24),
            DropDownSecondary(
              value: selActionType,
              typeList: dropDownList,
              title: "Audit Status",
              mandatory: false,
              borderColor: Colors.grey.shade400,
              onChanged: (v) async{
                selActionType = v;
                print("dropdown selected $v");
                if(selActionType == "Pending"){
                  auditController.auditList.value = await AuditCycleDao().getPendingAuditForUser(projectController.selectedProject.value!.intId!, PreferenceManager().getUserId());
                }else if(selActionType == "All"){
                  await auditController.getAuditList();
                }else if(selActionType == "Completed"){
                  auditController.auditList.value = await AuditCycleDao().getCompletedAuditForUser(projectController.selectedProject.value!.intId!, PreferenceManager().getUserId());
                }else if(selActionType == "Offline"){
                  auditController.auditList.value = await AuditCycleDao().getPendingAuditForUser(projectController.selectedProject.value!.intId!, PreferenceManager().getUserId());
                }
                setState(() {});
              },
            ),
            vSpacer(12),
            Expanded(
              child: auditController.auditList.isNotEmpty?
              ListView.builder(
                itemCount: auditController.auditList.length,
                itemBuilder: (context, index){
                  var auditItem = auditController.auditList[index];
                  return GestureDetector(
                    onTap: (){
                      if(auditController.auditList[index].status == "ACTIVE"){
                      if (auditItem.location4 != null && auditItem.location4 != 0){
                        CustomNavigator.pushTo("${Routes.SELECT_AUDIT_CATEGORY}?selectedLocation1=${auditItem.projectBuildingTowerId}&selectedLocation2=${auditItem.projectFloorLevelId}&selectedLocation3=${auditItem.projectAreaId}&location4=${auditItem.location4}&comingFrom=reviewPage");
                      }
                      else{
                        CustomNavigator.pushTo("${Routes.SELECT_AUDIT_CATEGORY}?selectedLocation1=${auditItem.projectBuildingTowerId}&selectedLocation2=${auditItem.projectFloorLevelId}&selectedLocation3=${auditItem.projectAreaId}&comingFrom=reviewPage");
                      }
                      }
                    },
                    child: Container(
                      padding:EdgeInsets.all(12),
                      margin: EdgeInsets.only(top: 12),
                      decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8)
                      ),
                      child: Column(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    FutureBuilder<CategoryMaster?>(
                                      future: CategoryMasterDao().getByServerId(auditItem.intId!), // only one !
                                      builder: (BuildContext context, AsyncSnapshot<CategoryMaster?> snapshot) {
                                        return snapshot.hasData ? Text(snapshot.data!.categoryName,
                                          style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                            fontSize: 12,
                                            color: Colors.grey,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ) : SizedBox.shrink();
                                      },
                                    ),
                                    FutureBuilder<Activity?>(
                                      future: ActivityDao().getByServerId(auditItem.intId!), // only one !
                                      builder: (BuildContext context, AsyncSnapshot<Activity?> snapshot) {
                                        return snapshot.hasData ? Text(snapshot.data!.activityName,
                                          style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ) : SizedBox.shrink();
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  CustomSpacers.height4,
                                  Container(
                                    padding: EdgeInsets.only(left: 12, right: 12, top: 4, bottom: 4),
                                    decoration: BoxDecoration(
                                        color: Colors.amber.shade200,
                                        borderRadius: BorderRadius.circular(8)
                                    ),
                                    child: Text(
                                      (auditItem.status == 'ACTIVE')?"In-Progress":auditItem.status??"",
                                      style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,

                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          CustomSpacers.height4,
                          Row(
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    Icon(Icons.maps_home_work_outlined,size: 16,),

                                    CustomSpacers.width4,

                                    FutureBuilder<ProjectBuildingTower?>(
                                      future: ProjectBuildingTowerDao().getByServerId(auditItem.projectBuildingTowerId!), // only one !
                                      builder: (BuildContext context, AsyncSnapshot<ProjectBuildingTower?> snapshot) {
                                        return snapshot.hasData ? Text(snapshot.data!.buildingTowerName,
                                          style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w400,

                                          ),
                                        ) : SizedBox.shrink();
                                      },
                                    ),


                                  ],
                                ),
                              ),

                            ],
                          ),

                          CustomSpacers.height8,

                          Row(
                            children: [

                              Expanded(
                                child: Row(
                                  children: [
                                    const Icon(Icons.location_on_outlined,size: 18,),
                                    CustomSpacers.width4,
                                    Wrap(
                                      children: [
                                        FutureBuilder<ProjectFloorLevel?>(
                                          future: ProjectFloorLevelDao().getByServerId(auditItem.projectFloorLevelId!), // only one !
                                          builder: (BuildContext context, AsyncSnapshot<ProjectFloorLevel?> snapshot) {
                                            return snapshot.hasData ? Row(
                                              children: [
                                                Text(snapshot.data!.buildingFloorLevelName,
                                                  style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w400,

                                                  ),
                                                ),
                                              ],
                                            ) : SizedBox.shrink();
                                          },
                                        ),
                                        FutureBuilder<ProjectArea?>(
                                          future: ProjectAreaDao().getByServerId(auditItem.projectAreaId!),
                                          builder: (BuildContext context, AsyncSnapshot<ProjectArea?> snapshot) {
                                            return snapshot.hasData ? Row(
                                              children: [
                                                Icon(Icons.arrow_forward_outlined, size: 12,),
                                                Text(snapshot.data!.projectAreaName,
                                                  style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w400,

                                                  ),
                                                ),

                                              ],
                                            ) : SizedBox.shrink();
                                          },
                                        ),
                                        FutureBuilder<Location4?>(
                                          future: Location4Dao().getByServerId(auditItem.location4!), // only one !
                                          builder: (BuildContext context, AsyncSnapshot<Location4?> snapshot) {
                                            return snapshot.hasData ? Row(
                                              children: [
                                                Icon(Icons.arrow_forward_outlined, size: 12,),
                                                Text(snapshot.data!.location4Name,
                                                  style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w400,

                                                  ),
                                                ),
                                              ],
                                            ) : SizedBox.shrink();
                                          },
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                            ],
                          ),

                          CustomSpacers.height8,
                          CustomSpacers.height4,
                          const Divider(
                            color: Colors.black,
                            thickness: 1,
                          ),
                          CustomSpacers.height4,

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            FutureBuilder(
                              future:  AuditDetailDao().getByAuditIdAndResults(auditController.auditList[index].intId!, ['PASS']),
                              builder: (context, AsyncSnapshot<List<dynamic>> snapshot) {
                                if (snapshot.connectionState == ConnectionState.waiting) {
                                  return const Center(child: Text(''));
                                } else if (snapshot.hasError) {
                                  return Center(child: Text(''));
                                }
                                final allCategoryData = snapshot.data!;
                                print("allCategoryData>>> ${allCategoryData.length}");


                                return Expanded(
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(horizontal: 6),
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    decoration: BoxDecoration(
                                      color: _getColorByType('Pass')
                                          .withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: _getColorByType("Pass"),
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Column(
                                      children: [
                                        Text(
                                          "${allCategoryData.length}",
                                          style: TextStyle(
                                              fontSize: 22,
                                              fontWeight: FontWeight.bold,
                                              color:
                                              _getColorByType("Pass")),
                                        ),
                                        const SizedBox(height: 6),
                                        const Text(
                                          "PASS",
                                          textAlign: TextAlign.center,
                                          style: TextStyle(fontSize: 14),
                                        ),
                                      ],
                                    ),
                                  ),
                                );

                              },
                            ),
                            FutureBuilder(
                              future:  AuditDetailDao().getByAuditIdAndResults(auditController.auditList[index].intId!, ['NC']),
                              builder: (context, AsyncSnapshot<List<dynamic>> snapshot) {
                                if (snapshot.connectionState == ConnectionState.waiting) {
                                  return const Center(child: CircularProgressIndicator());
                                } else if (snapshot.hasError) {
                                  return Center(child: Text(''));
                                }
                                final allCategoryData = snapshot.data!;
                                print("allCategoryData>>> ${allCategoryData.length}");


                                return Expanded(
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(horizontal: 6),
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    decoration: BoxDecoration(
                                      color: _getColorByType('NC')
                                          .withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: _getColorByType("NC"),
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Column(
                                      children: [
                                        Text(
                                          "${allCategoryData.length}",
                                          style: TextStyle(
                                              fontSize: 22,
                                              fontWeight: FontWeight.bold,
                                              color:
                                              _getColorByType("NC")),
                                        ),
                                        const SizedBox(height: 6),
                                        const Text(
                                          "NC",
                                          textAlign: TextAlign.center,
                                          style: TextStyle(fontSize: 14),
                                        ),
                                      ],
                                    ),
                                  ),
                                );

                              },
                            ),
                            FutureBuilder(
                              future:  AuditDetailDao().getByAuditIdAndResults(auditController.auditList[index].intId!, ['NA']),
                              builder: (context, AsyncSnapshot<List<dynamic>> snapshot) {
                                if (snapshot.connectionState == ConnectionState.waiting) {
                                  return const Center(child: Text(''));
                                } else if (snapshot.hasError) {
                                  return Center(child: Text(''));
                                }
                                final allCategoryData = snapshot.data!;
                                print("allCategoryData>>> ${allCategoryData.length}");


                                return Expanded(
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(horizontal: 6),
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    decoration: BoxDecoration(
                                      color: _getColorByType('NA')
                                          .withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: _getColorByType("NA"),
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Column(
                                      children: [
                                        Text(
                                          "${allCategoryData.length}",
                                          style: TextStyle(
                                              fontSize: 22,
                                              fontWeight: FontWeight.bold,
                                              color:
                                              _getColorByType("NA")),
                                        ),
                                        const SizedBox(height: 6),
                                        const Text(
                                          "NA",
                                          textAlign: TextAlign.center,
                                          style: TextStyle(fontSize: 14),
                                        ),
                                      ],
                                    ),
                                  ),
                                );

                              },
                            ),
                          ],
                        ),
                          CustomSpacers.height4,
                          const Divider(
                            color: Colors.black,
                            thickness: 1,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [

                              FutureBuilder<AuditDetail?>(
                                future: AuditDetailDao().getLatestByUpdatedDate(),
                                builder: (BuildContext context, AsyncSnapshot<AuditDetail?> snapshot) {
                                  if (snapshot.connectionState == ConnectionState.waiting) {
                                    return const Center(child: Text(''));
                                  } else if (snapshot.hasError) {
                                    return Center(child: Text(''));
                                  }
                                  return snapshot.hasData ? Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text("Submitted At",
                                        style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                          fontSize: 12,
                                          color: Colors.grey,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),

                                      Text(
                                        formatDate(snapshot.data?.updatedDate),
                                        style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ],
                                  ) : SizedBox.shrink();
                                },
                              ),

                              FutureBuilder<User?>(
                                future: UserDao().getByServerId(PreferenceManager().getUserId()),
                                builder: (BuildContext context, AsyncSnapshot<User?> snapshot) {
                                  return snapshot.hasData ? Column(
                                    children: [
                                      Text("Submitted By",
                                        style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                          fontSize: 12,
                                          color: Colors.grey,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                      Text(snapshot.data!.userName,
                                        style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w400,

                                        ),
                                      ),
                                    ],
                                  ) : SizedBox.shrink();
                                },
                              ),

                            ],
                          ),

                        ],
                      ),
                    ),
                  );
                },
              ) : SizedBox.shrink(),
            )
          ],
        ),
      ),
    );
  }
}
