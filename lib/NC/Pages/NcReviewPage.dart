import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:primal_app/Database/Controller/ActivityController.dart';
import 'package:primal_app/Database/Controller/FileInfoController.dart';
import 'package:primal_app/Database/Controller/NcController.dart';
import 'package:primal_app/Database/Controller/ProjectController.dart';
import 'package:primal_app/Database/Dao/ActivityCategoryCheckPointDao.dart';
import 'package:primal_app/Database/Dao/ActivityCategoryDao.dart';
import 'package:primal_app/Database/Dao/ActivityDao.dart';
import 'package:primal_app/Database/Dao/CategoryMasterDao.dart';
import 'package:primal_app/Database/Dao/Location4Dao.dart';
import 'package:primal_app/Database/Dao/NcDao.dart';
import 'package:primal_app/Database/Dao/ProjectAreaDao.dart';
import 'package:primal_app/Database/Dao/ProjectBuildingTowerDao.dart';
import 'package:primal_app/Database/Dao/ProjectFloorLevelDao.dart';
import 'package:primal_app/Database/Dao/UserDao.dart';
import 'package:primal_app/Database/Model/Activity.dart';
import 'package:primal_app/Database/Model/ActivityCategory.dart';
import 'package:primal_app/Database/Model/ActivityCategoryCheckPoint.dart';
import 'package:primal_app/Database/Model/CategoryMaster.dart';
import 'package:primal_app/Database/Model/Location4.dart';
import 'package:primal_app/Database/Model/Nc.dart';
import 'package:primal_app/Database/Model/ProjectArea.dart';
import 'package:primal_app/Database/Model/ProjectBuildingTower.dart';
import 'package:primal_app/Database/Model/ProjectFloorLevel.dart';
import 'package:primal_app/Database/Model/User.dart';
import 'package:primal_app/ProjectStructure/AppTheme.dart';
import 'package:primal_app/ProjectStructure/CustomAppBar.dart';
import 'package:primal_app/ProjectStructure/CustomNavigator.dart';
import 'package:primal_app/ProjectStructure/DropDownSecondary.dart';
import 'package:primal_app/ProjectStructure/Spacers.dart';
import 'package:primal_app/Routing/AppRoutes.dart';
import 'package:primal_app/Utils/NcContants.dart';
import 'package:primal_app/Utils/PreferenceManager.dart';

class NcReviewPage extends StatefulWidget {
  const NcReviewPage({super.key});

  @override
  State<NcReviewPage> createState() => _NcReviewPageState();
}

class _NcReviewPageState extends State<NcReviewPage> {


  NcController ncController = Get.put(NcController());
  ProjectController projectController = Get.put(ProjectController());
  FileInfoController fileInfoController = Get.put(FileInfoController());
  // List<Nc> allList = [];
  // List<Nc> newList = [];
  // List<Nc> reopenList = [];
  // List<Nc> completedList = [];
  // List<Nc> openList = [];
  // List<Nc> closedList = [];



  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      await ncController.loadAll(projectId: projectController.selectedProject.value!.intId);
      await fileInfoController.loadAllFiles();
      if (ncController.selActionType == "Offline"){
        ncController.selectedList = await NcDao().getUnsyncedNcsByProjectAndUser(projectController.selectedProject.value!.intId!, PreferenceManager().getUserId());
        setState(() {});
      }else if (ncController.selActionType == "Open"){
        ncController.selectedList = await NcDao().getByConfirmStatusProjectAndUser([
          "OPEN",
          "APPROVER-OPEN",
          "REOPEN",
        ], projectController.selectedProject.value!.intId!, PreferenceManager().getUserId());
        print("All nc list length on review page ${ncController.selectedList.length} ");
        setState(() {});
      }else{
        ncController.selectedList = await NcDao().getByConfirmStatusProjectAndUser([
          "NEW",
          "OPEN",
          "APPROVER-OPEN",
          "REOPEN",
          "RECTIFIED",
          "COMPLETED",
          "CLOSED",
          "CONFIRM-CLOSED",
          "DUPLICATED-CLOSED",
          "DUPLICATED-APPROVED",
          "INCOMPLETE-CLOSED",
          "INCOMPLETE-APPROVED"
        ], projectController.selectedProject.value!.intId!, PreferenceManager().getUserId());
        print("All nc list length on review page ${ncController.selectedList.length} ");
        setState(() {});
      }


    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: "Back to dashboard",
      ),
      body: Container(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [

            DropDownSecondary(
              value: ncController.selActionType,
              typeList: ncController.dropDownList,
              title: "Status",
              mandatory: false,
              borderColor: Colors.grey.shade400,
              onChanged: (v) async {
                ncController.selActionType = v;
                print("dropdown selected $v");


                ncController.selectedList.clear();

                if (v == "All") {
                  ncController.selectedList = await NcDao().getByConfirmStatusProjectAndUser([
                    "NEW",
                    "OPEN",
                    "APPROVER-OPEN",
                    "REOPEN",
                    "RECTIFIED",
                    "COMPLETED",
                    "CLOSED",
                    "CONFIRM-CLOSED",
                    "DUPLICATED-CLOSED",
                    "DUPLICATED-APPROVED",
                    "INCOMPLETE-CLOSED",
                    "INCOMPLETE-APPROVED"
                  ], projectController.selectedProject.value!.intId!, PreferenceManager().getUserId());
                  setState(() {});
                }else if (v == "Offline") {
                  ncController.selectedList = await NcDao().getUnsyncedNcsByProjectAndUser(projectController.selectedProject.value!.intId!, PreferenceManager().getUserId());
                  setState(() {});
                } if (v == "Open") {
                  ncController.selectedList = await NcDao().getByConfirmStatusProjectAndUser([
                    "OPEN",
                    "APPROVER-OPEN",
                    "REOPEN",
                  ], projectController.selectedProject.value!.intId!, PreferenceManager().getUserId());
                  setState(() {});
                }else if (v == "Rectified") {
                  // ncController.selectedList = await ncController.getNcFromChainByStatuses(["RECTIFIED"]);
                  ncController.selectedList = await NcDao().getByConfirmStatusProjectAndUser([
                    "RECTIFIED",
                  ], projectController.selectedProject.value!.intId!, PreferenceManager().getUserId());
                  setState(() {});
                } else if (v == "Closed") {
                  await ncController.getNcFromAllChains();
                  ncController.selectedList = await NcDao().getByConfirmStatusProjectAndUser([
                    "COMPLETED",
                    "CLOSED",
                    "DUPLICATED-CLOSED",
                    "INCOMPLETE-CLOSED",
                  ], projectController.selectedProject.value!.intId!, PreferenceManager().getUserId());
                  setState(() {});
                }else if (v == "Approved") {
                  ncController.selectedList = await NcDao().getByConfirmStatusProjectAndUser([
                    "DUPLICATED-APPROVED",
                    "INCOMPLETE-APPROVED",
                    "CONFIRM-CLOSED",
                  ], projectController.selectedProject.value!.intId!, PreferenceManager().getUserId());
                  setState(() {});
                }

                setState(() {});
              },
            ),

            Expanded(
              child: ncController.selectedList.isNotEmpty && !ncController.isLoadingNcDetails.value?
              ListView.builder(
                itemCount: ncController.selectedList.length,
                itemBuilder: (context, index){
                  var ncItem = ncController.selectedList[index];
                  print("location 4 item ${ncItem.location4} ${ncController.location4List.length}");
                  return GestureDetector(
                    onTap: (){
                      CustomNavigator.pushTo("${Routes.NC_REVIEW_DETAIL}?ncId=${ncItem.sembastId}");
                      // CustomNavigator.pushTo(Routes.CHECK_STATUS);
                      print("sending sembast id ${ncItem.sembastId}");
                    },
                    child: Container(
                      padding: EdgeInsets.all(12),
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
                            //   fileInfoController.files.firstWhereOrNull((f) => f.ncId == ncItem.sembastId)!.cdnUrl!.isNotEmpty ? Container(
                            //   height: 60,
                            //   width: 60,
                            //   decoration: BoxDecoration(
                            //     borderRadius: BorderRadius.circular(8),
                            //     image: DecorationImage(image: CachedNetworkImageProvider(fileInfoController.files.firstWhereOrNull((f) => f.ncId == ncItem.sembastId)!.filePath!),
                            //         fit: BoxFit.cover
                            //     )
                            //   ),
                            // ) : ClipRRect(
                            //     borderRadius: BorderRadius.circular(6),
                            //     child: Image.file(
                            //       File(fileInfoController.files.firstWhereOrNull((f) => f.ncId == ncItem.sembastId)!.filePath!),
                            //       width: 80,
                            //       height: 80,
                            //       fit: BoxFit.cover,
                            //     ),
                            //   ),

                              CustomSpacers.width10,

                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [

                                    FutureBuilder<CategoryMaster?>(
                                      future: CategoryMasterDao().getByServerId(ncItem.tradeId), // only one !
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
                                      future: ActivityDao().getByServerId(ncItem.activityId), // only one !
                                      builder: (BuildContext context, AsyncSnapshot<Activity?> snapshot) {
                                        return snapshot.hasData ? Text(snapshot.data!.activityName,
                                          style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ) : SizedBox.shrink();
                                      },
                                    ),

                                    CustomSpacers.height4,

                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.only(top: 6.0),
                                          child: Container(
                                            height: 6,
                                            width: 6,
                                            decoration: BoxDecoration(
                                                color: Colors.red,
                                                borderRadius: BorderRadius.circular(10)
                                            ),
                                          ),
                                        ),

                                        CustomSpacers.width4,

                                        Flexible(
                                          child: FutureBuilder<ActivityCategoryCheckPoint?>(
                                            future: ActivityCategoryCheckPointDao().getByServerId(ncItem.activityCategoryCheckPointId), // only one !
                                            builder: (BuildContext context, AsyncSnapshot<ActivityCategoryCheckPoint?> snapshot) {
                                              return snapshot.hasData ? Text(snapshot.data!.checkPointName,
                                                style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w400,
                                          
                                                ),
                                              ) : SizedBox.shrink();
                                            },
                                          ),
                                        ),

                                      ],
                                    ),

                                    CustomSpacers.height4,

                                    FutureBuilder<ActivityCategory?>(
                                      future: ActivityCategoryDao().getByServerId(ncItem.activityId), // only one !
                                      builder: (BuildContext context, AsyncSnapshot<ActivityCategory?> snapshot) {
                                        return snapshot.hasData ? Text(snapshot.data!.activityCategoryName,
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
                                    child: Text(NcConstants.getStatusName(ncItem.nc_status!),
                                      style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,

                                      ),
                                    ),
                                  ),

                                  (ncItem.isSynced == false && NcConstants.getStatusName(ncItem.nc_status!) != "Offline") ? Column(
                                    children: [
                                      CustomSpacers.height4,

                                      Padding(
                                        padding: const EdgeInsets.only(right: 8.0),
                                        child: Text("Offline",
                                          style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.grey

                                          ),
                                        ),
                                      )
                                    ],
                                  ) : SizedBox.shrink()

                                ],
                              ),
                            ],
                          ),


                          CustomSpacers.height4,

                          Padding(
                            padding: const EdgeInsets.only(left: 6.0),
                            child: Row(
                              children: [

                                Expanded(
                                  child: Row(
                                    children: [
                                      Icon(Icons.maps_home_work_outlined,size: 16,),

                                      CustomSpacers.width4,

                                      // Flexible(
                                      //   child: FutureBuilder<ProjectBuildingTower?>(
                                      //     future: ProjectBuildingTowerDao().getByServerId(ncItem.activityCategoryCheckPointId), // only one !
                                      //     builder: (BuildContext context, AsyncSnapshot<ProjectBuildingTower?> snapshot) {
                                      //       return snapshot.hasData ? Text(snapshot.data!.buildingTowerName,
                                      //         style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                      //           fontSize: 12,
                                      //           fontWeight: FontWeight.w400,
                                      //
                                      //         ),
                                      //       ) : SizedBox.shrink();
                                      //     },
                                      //   ),
                                      // ),

                                      FutureBuilder<ProjectBuildingTower?>(
                                        future: ProjectBuildingTowerDao().getByServerId(ncItem.projectBuildingTowerId), // only one !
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

                                CustomSpacers.width6,

                                Container(
                                  padding: EdgeInsets.only(left: 12, right: 12, top: 6, bottom: 6),

                                  decoration: BoxDecoration(
                                      color: Colors.red.shade100,
                                      borderRadius: BorderRadius.circular(20)
                                  ),
                                  child: Text(
                                    (ncItem.audit_id != null && ncItem.audit_id != 0)?"AUDIT-NC":"NC",
                                    style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,

                                    ),
                                  ),
                                ),

                              ],
                            ),
                          ),

                          CustomSpacers.height8,

                          Padding(
                            padding: const EdgeInsets.only(left: 2.0),
                            child: Row(
                              children: [

                                Expanded(
                                  child: Row(
                                    children: [
                                      Icon(Icons.location_on_outlined,size: 18,),

                                      CustomSpacers.width4,

                                      Wrap(
                                        children: [
                                          FutureBuilder<ProjectFloorLevel?>(
                                            future: ProjectFloorLevelDao().getByServerId(ncItem.projectFloorLevelId), // only one !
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
                                            future: ProjectAreaDao().getByServerId(ncItem.projectAreaId),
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
                                            future: Location4Dao().getByServerId(ncItem.location4!), // only one !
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

                                      // Text("${ncController.location2List[index].buildingFloorLevelName} -> ${ncController.location3List[index].projectAreaName} ${ncItem.location4! > 0 ? '-> '+ncController.location4List[index].location4Name:'' }",
                                      //   style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                      //     fontSize: 12,
                                      //     fontWeight: FontWeight.w400,
                                      //
                                      //   ),
                                      // ),
                                    ],
                                  ),
                                ),

                              ],
                            ),
                          ),

                          CustomSpacers.height4,

                          Padding(
                            padding: const EdgeInsets.only(left: 4.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [

                                Expanded(
                                  child: Row(

                                    children: [
                                      Icon(CupertinoIcons.chat_bubble_2, size: 18, color: Colors.blue,),

                                      CustomSpacers.width4,

                                      Text("Comments",
                                        style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                          fontSize: 12,
                                          color: Colors.blue,
                                          fontWeight: FontWeight.w400,

                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text("Submitted",
                                      style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                        fontSize: 12,
                                        color: Colors.grey,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),

                                    Text(DateFormat("dd MMM, yyyy").format(ncItem.ncCreatedDate),
                                      style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w400,

                                      ),
                                    ),
                                  ],
                                )

                              ],
                            ),
                          ),

                          // FutureBuilder<User?>(
                          //   future: UserDao().getByServerId(ncItem.createdBy), // only one !
                          //   builder: (BuildContext context, AsyncSnapshot<User?> snapshot) {
                          //     return snapshot.hasData ? Text(snapshot.data!.userName,
                          //       style: AppTheme.textThemeV2.titleMedium!.copyWith(
                          //         fontSize: 12,
                          //         fontWeight: FontWeight.w400,
                          //
                          //       ),
                          //     ) : SizedBox.shrink();
                          //   },
                          // ),
                          //
                          // FutureBuilder<User?>(
                          //   future: UserDao().getByServerId(ncItem.assignedTo), // only one !
                          //   builder: (BuildContext context, AsyncSnapshot<User?> snapshot) {
                          //     return snapshot.hasData ? Text(snapshot.data!.userName,
                          //       style: AppTheme.textThemeV2.titleMedium!.copyWith(
                          //         fontSize: 12,
                          //         fontWeight: FontWeight.w400,
                          //
                          //       ),
                          //     ) : SizedBox.shrink();
                          //   },
                          // ),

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
