import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:primal_app/Audit/Controller/AuditController.dart';
import 'package:primal_app/Database/Controller/ActivityCategoryCheckPointController.dart';
import 'package:primal_app/Database/Controller/ActivityCategoryController.dart';
import 'package:primal_app/Database/Controller/ActivityController.dart';
import 'package:primal_app/Database/Controller/CategoryMasterController.dart';
import 'package:primal_app/Database/Controller/ProjectController.dart';
import 'package:primal_app/Database/Controller/UserController.dart';
import 'package:primal_app/Database/Dao/ActivityCategoryDao.dart';
import 'package:primal_app/Database/Dao/AuditCycleDao.dart';
import 'package:primal_app/Database/Dao/AuditDetailDao.dart';
import 'package:primal_app/Database/Dao/CategoryMasterDao.dart';
import 'package:primal_app/Database/Dao/NcChainDao.dart';
import 'package:primal_app/Database/Dao/NcDao.dart';
import 'package:primal_app/Database/Model/AuditCycleModel.dart';
import 'package:primal_app/Database/Model/AuditDetail.dart';
import 'package:primal_app/Database/Model/CategoryMaster.dart';
import 'package:primal_app/Database/Model/NcChain.dart';
import 'package:primal_app/ProjectStructure/Loader.dart';
import 'package:primal_app/ProjectStructure/PrimaryButtonV2.dart';
import 'package:primal_app/ProjectStructure/ShowMessages.dart';
import 'package:primal_app/ProjectStructure/TextFieldPrimaryV2.dart';
import 'package:primal_app/ProjectStructure/UnderlineButtonV2.dart';
import 'package:primal_app/Utils/NcContants.dart';
import 'package:primal_app/Utils/PreferenceManager.dart';

import '../../Database/Controller/NcController.dart';
import '../../Database/Dao/ActivityDao.dart';
import '../../Database/Model/Activity.dart';
import '../../Database/Model/ActivityCategory.dart';
import '../../Database/Model/ActivityCategoryCheckPoint.dart';
import '../../Database/Model/Nc.dart';
import '../../Database/Model/ProjectBuildingTower.dart';
import '../../ProjectStructure/AppTheme.dart';
import '../../ProjectStructure/BackgroundContainer.dart';
import '../../ProjectStructure/CustomAppBar.dart';
import '../../ProjectStructure/CustomDropDownButtonV2.dart';
import '../../ProjectStructure/CustomNavigator.dart';
import '../../ProjectStructure/CustomTypeAheadWidgetV2.dart';
import '../../ProjectStructure/PrimaryButtonV2Medium.dart';
import '../../ProjectStructure/Spacers.dart';
import '../../ProjectStructure/TextLabelPrimary.dart';
import '../../Routing/AppRoutes.dart';
import '../../Utils/ThemeConstant.dart';
import '../Model/AuditInspectionSummaryDataModel.dart';

class SelectAuditCategory extends StatefulWidget {
  final String selectedTowerId;
  final String selectedFloorId;
  final String selectedAreaId;
  final String? location4;
  final String? comingFrom;
  const SelectAuditCategory({super.key,this.location4,
    required this.selectedTowerId,required this.selectedFloorId,
    required this.selectedAreaId,this.comingFrom
  });

  @override
  State<SelectAuditCategory> createState() => _SelectAuditCategoryState();
}

class _SelectAuditCategoryState extends State<SelectAuditCategory> {
  CategoryMasterController categoryMasterController = CategoryMasterController();
  ActivityController activityController = ActivityController();
  ActivityCategoryController categoryController = ActivityCategoryController();
  ActivityCategoryCheckPointController checkpointController = ActivityCategoryCheckPointController();
  UserController userController = Get.put(UserController());
  AuditController auditController = Get.put(AuditController());
  TextEditingController etTrade = TextEditingController();
  TextEditingController etActivity = TextEditingController();
  TextEditingController etCategory = TextEditingController();
  TextEditingController etCheckPoint = TextEditingController();
  TextEditingController etFinalObservations = TextEditingController();
  TextEditingController etFinalAreaOfImprovement = TextEditingController();
  NcController ncController = NcController();
  List<Future<List<dynamic>>> allCategoryFutures = [];



  final List<Map<String, dynamic>> buttons = [
    {
      'icon': Icons.location_on,
      'label': 'Select location',
      "isSelected":false
    },
    {
      'icon': Icons.category,
      'label': 'Select Category',
      "isSelected":true
    },
    {
      'icon': Icons.storage,
      'label': 'Connect Server',
      "isSelected":false
    }
  ];
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async{
      print("location 4 init ${widget.location4}");
      userController.getCurrentUserRole();
      auditController.isAllCheckpointHasNA.value = false;
      await auditController.getActiveAuditList(buildingId:widget.selectedTowerId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: "Back To Dashboard",
        showBackButton: true,
        onBack: (){
          CustomNavigator.pushReplace(Routes.HOME);
        },
      ),
      body: Obx(() {
          return auditController.activeAuditCycleDateModel.value != null?
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // vSpacer(44),
                (widget.comingFrom != "reviewPage")?Container(
                  height: 80,
                  color: const Color(0XFFFEF2F2),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemCount: buttons.length,
                      itemBuilder: (context, index) {
                        final button = buttons[index];
                        return InkWell(
                          onTap: (){
                            print("wertyu>>> ${activityController.selectedActivity.value}");
                            if(index == 0){
                              CustomNavigator.pushTo(Routes.SELECT_AUDIT_LOCATION);
                            }else if(index == 2){
                              CustomNavigator.pushTo(Routes.CONNECT_SERVER);
                            }
                          },
                          child: BackGroundContainer(
                              color: button["isSelected"]?const Color(0XFFE34C23):Color(0XFFF9FAFB),
                              borderRadius: 32,
                              borderColor: button["isSelected"]?null:const Color(0XFFE5E7EB),
                              boxShadow: [BoxShadow(
                                color: Colors.grey.shade300,
                                blurRadius: 5.0,
                              ),],
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                                child: Row(
                                  children: [
                                    Icon(
                                      button["icon"],
                                      size: 20,
                                      color: button["isSelected"]? Colors.white:Color(0XFF6B7280),
                                    ),
                                    hSpacer(6),
                                    TextLabelMedium(
                                      labelText: button["label"],
                                      copyWith: AppTheme.textThemeV2.titleMedium!.copyWith(
                                        fontSize: 14,
                                        color: button["isSelected"]? Colors.white:Color(0XFF6B7280),
                                      ),
                                    )

                                  ],
                                ),
                              )
                          ),
                        );
                      },
                      separatorBuilder: (BuildContext context, int index) {
                        return hSpacer(16);
                      },
                    ),
                  ),
                ):SizedBox.shrink(),
                vSpacer(16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    children: [
                      const TextLabelRegular(labelText: "Dashboard"),
                      hSpacer(6),
                      const Icon(
                        Icons.chevron_right,
                        size: 20,
                        color: Colors.black54,
                      ),
                      hSpacer(6),
                      const TextLabelRegular(labelText: "AUDIT",textColor: Color(0XFFE34C23),),
                    ],
                  ),
                ),
                vSpacer(16),

                FutureBuilder<List<AuditDetail>?>(
                  future: AuditDetailDao().getByAuditId(auditController.activeAuditCycleDateModel.value!.intId!), // only one !
                  builder: (BuildContext context, AsyncSnapshot<List<AuditDetail>?> snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (snapshot.hasError) {
                      return Center(child: Text(''));
                    }
                    auditController.auditDetails.value = snapshot.data!;
                    return snapshot.hasData ?
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.description_outlined,
                                color: Color(0XFFE34C23),
                                size: 24,
                              ),
                              hSpacer(6),
                              TextLabelMedium(labelText: "Category Details")
                            ],
                          ),
                          vSpacer(24),

                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF9FAFB), // light gray background
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade300), // light border
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.1),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child:  const Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "AUDIT",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF4B5563), // muted text
                                  ),
                                ),
                                Icon(
                                  Icons.keyboard_arrow_down,
                                  color: Color(0xFF374151),
                                ),
                              ],
                            ),

                          ),
                          vSpacer(14),
                          Row(
                            children: [
                              const TextLabelMedium(labelText: "Trade"),
                              Text(
                                '*',
                                style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                    fontSize: 13,
                                    color: ThemeConstant.ERROR_WARNING,
                                    fontWeight: FontWeight.w600),
                              )
                            ],
                          ),
                          vSpacer(8),
                          if(widget.comingFrom != "reviewPage")...[
                            FutureBuilder<List<CategoryMaster>?>(
                              future: CategoryMasterDao().getAll(), // only one !
                              builder: (BuildContext context, AsyncSnapshot<List<CategoryMaster>?> snapshot) {
                                if (snapshot.connectionState == ConnectionState.waiting) {
                                  return const Center(child: CircularProgressIndicator());
                                } else if (snapshot.hasError) {
                                  return Center(child: Text(''));
                                }
                                return snapshot.hasData ? CustomTypeAheadWidgetV2<CategoryMaster>(
                                  itemBuilder: (context, category) {
                                    return ListTile(
                                      title: Text(category.categoryName),
                                    );
                                  },
                                  onSelected: (category) {
                                    print("on category selected ${category.categoryName} >>>> ${category.intId}");
                                    categoryMasterController.selectedCategory.value = category;

                                    etTrade.text = category.categoryName;
                                    activityController.selectedActivity.value = null;
                                    activityController.selectedActivityValue.value = "";
                                    etActivity.text = "";
                                    activityController.loadActivities(categoryId: category.intId);
                                    setState(() {});
                                  },
                                  suggestionsCallback: (search) {
                                    // filter towers by search text
                                    if (search.isEmpty) {
                                      return snapshot.data!; // show all if empty
                                    }
                                    return snapshot.data!
                                        .where((t) => t.categoryName
                                        .toLowerCase()
                                        .contains(search.toLowerCase()))
                                        .toList();
                                  },
                                  textEditingController: etTrade,
                                  hintText: "Search Category",
                                ) : SizedBox.shrink();
                              },
                            )
                          ]
                          else...[
                            FutureBuilder<CategoryMaster?>(
                              future: CategoryMasterDao().getByServerId(auditController.auditDetails[0].intId!),
                              builder: (BuildContext context, AsyncSnapshot<CategoryMaster?> snapshot) {
                                if (snapshot.connectionState == ConnectionState.waiting) {
                                  return const Center(child: CircularProgressIndicator());
                                } else if (snapshot.hasError) {
                                  return Center(child: Text(''));
                                }
                                if(snapshot.hasData) {
                                  categoryMasterController.selectedCategory.value = snapshot.data;
                                  etTrade.text = snapshot.data!.categoryName;
                                }
                                return snapshot.hasData ? TextFieldPrimaryV2(
                                  controller: etTrade,
                                  hint: "",
                                  isLabelNeeded: false,
                                  enabled: false,
                                ) : SizedBox.shrink();
                              },
                            ),
                          ],

                          vSpacer(14),
                          Row(
                            children: [
                              const TextLabelMedium(labelText: "Activity"),
                              Text(
                                '*',
                                style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                    fontSize: 13,
                                    color: ThemeConstant.ERROR_WARNING,
                                    fontWeight: FontWeight.w600),
                              )
                            ],
                          ),
                          vSpacer(8),
                          if(widget.comingFrom != "reviewPage")...[
                            CustomTypeAheadWidgetV2<Activity>(
                              itemBuilder: (context, activity) {
                                return ListTile(
                                  title: Text(activity.activityName),
                                );
                              },
                              onSelected: (activity) async{
                                print("on selected ${activity}");
                                activityController.selectedActivity.value = activity;
                                activityController.selectedActivityValue.value = activity.activityName;
                                etActivity.text = activity.activityName;
                                print("activity Selected  ${activity.activityName}>>>> ${activity.intId}");
                                // List<AuditDetail> categoryResultSummary = await


                                setState(() {});
                              },
                              suggestionsCallback: (search) {
                                // filter towers by search text
                                if (search.isEmpty) {
                                  return activityController.activities; // show all if empty
                                }
                                return activityController.activities
                                    .where((t) => t.activityName
                                    .toLowerCase()
                                    .contains(search.toLowerCase()))
                                    .toList();
                              },
                              textEditingController: etActivity,
                              hintText: "Search Activity",
                            ),
                          ]
                          else...[
                            FutureBuilder<Activity?>(
                              future: ActivityDao().getByServerId(auditController.auditDetails[0].intId!),
                              builder: (BuildContext context, AsyncSnapshot<Activity?> snapshot) {
                                if (snapshot.connectionState == ConnectionState.waiting) {
                                  return const Center(child: CircularProgressIndicator());
                                } else if (snapshot.hasError) {
                                  return Center(child: Text(''));
                                }
                                if(snapshot.hasData) {
                                  print("activityController.selectedActivity.value>>> ${activityController.selectedActivity.value}");
                                  activityController.selectedActivity.value = snapshot.data!;
                                  etActivity.text = snapshot.data!.activityName;
                                }
                                return snapshot.hasData ? TextFieldPrimaryV2(
                                  controller: etActivity,
                                  hint: "",
                                  isLabelNeeded: false,
                                  enabled: false,
                                ) : SizedBox.shrink();
                              },
                            ),
                          ],

                          vSpacer(14),

                          FutureBuilder(
                            future: fetchAllCategoryData(),
                            builder: (context, AsyncSnapshot<List<dynamic>> snapshot) {
                              if (snapshot.connectionState == ConnectionState.waiting) {
                                return const Center(child: CircularProgressIndicator());
                              } else if (snapshot.hasError) {
                                return Center(child: Text(''));
                              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                                return const Center(child: Text(''));
                              }
                              final allCategoryData = snapshot.data!;
                              print("allCategoryData>>> ${allCategoryData.length}");
                              print("categories>>> ${categoryController.categories.length}");

                              return ListView.builder(
                                shrinkWrap: true,
                                physics: ClampingScrollPhysics(),
                                padding: EdgeInsets.zero,
                                itemCount: allCategoryData.length,
                                itemBuilder: (context, index) {
                                  final categoryData = allCategoryData[index];
                                  final passCheckpointList = categoryData[0];
                                  final naCheckpointList = categoryData[1];
                                  final ncCheckpointList = categoryData[2];
                                  final totalCheckpoints = categoryData[3];

                                  if(categoryController.categories[index].is_mandatory==1) {
                                    if ((totalCheckpoints.length -
                                        (passCheckpointList.length +
                                            naCheckpointList.length +
                                            ncCheckpointList.length)) == 0) {
                                      auditController.hasAuditCompletedList.add(true);
                                      if(naCheckpointList.length == totalCheckpoints.length){
                                        auditController.isAllCheckpointHasNA.value = true;
                                      }
                                    } else {
                                      auditController.hasAuditCompletedList.add(false);
                                    }
                                    print("isAllCheckpointHasNA>mandatory Cat>> ${auditController.isAllCheckpointHasNA.value}");
                                  }else{
                                    auditController.hasAuditCompletedList.add(true);
                                    if((totalCheckpoints.length -
                                        (passCheckpointList.length +
                                            naCheckpointList.length +
                                            ncCheckpointList.length)) != totalCheckpoints.length) {
                                      if (naCheckpointList.length == totalCheckpoints.length) {
                                        auditController.isAllCheckpointHasNA.value = true;
                                      }
                                    }
                                    print("isAllCheckpointHasNA>NonMandatory Cat>> ${auditController.isAllCheckpointHasNA.value}");
                                  }
                                  print("hasAuditCompleted>>> ${auditController.hasAuditCompletedList.length}");
                                  print("isAllCheckpointHasNA>total>> ${auditController.isAllCheckpointHasNA.value}");

                                  auditController.auditSummaryList.clear();

                                  for (int i = 0; i < 4; i++) {
                                    String actionType = '';
                                    int actionValue = 0;

                                    if (i == 0) {
                                      actionType = "Pending Checkpoints";
                                      actionValue = totalCheckpoints.length -
                                          (passCheckpointList.length +
                                              naCheckpointList.length +
                                              ncCheckpointList.length);
                                    } else if (i == 1) {
                                      actionType = "Pass";
                                      actionValue = passCheckpointList.length;
                                    } else if (i == 2) {
                                      actionType = "NC";
                                      actionValue = ncCheckpointList.length;
                                    } else if (i == 3) {
                                      actionType = "NA";
                                      actionValue = naCheckpointList.length;
                                    }

                                    auditController.auditSummaryList.add(
                                      AuditInspectionSummaryDataModel(
                                        actionType: actionType,
                                        actionValue: actionValue,
                                        categoryName: categoryController.categories[index].activityCategoryName,
                                      ),
                                    );
                                  }

                                  return InkWell(
                                    onTap: () async{
                                      if(widget.comingFrom != "reviewPage") {
                                        if (widget.location4 != null &&
                                            widget.location4 != "null" &&
                                            widget.location4 != "") {
                                          var result = await CustomNavigator
                                              .pushTo("${Routes
                                              .CHECKPOINTS_LIST}?selCategoryName=${categoryController
                                              .categories[index]
                                              .activityCategoryName}&selCategoryId=${categoryController
                                              .categories[index]
                                              .intId}&selTradeId=${categoryMasterController
                                              .selectedCategory.value!
                                              .intId}&selActivityId=${activityController
                                              .selectedActivity.value!
                                              .intId}&selectedLocation1=${widget
                                              .selectedTowerId} &selectedLocation2=${widget
                                              .selectedFloorId}&selectedLocation3=${widget
                                              .selectedAreaId}&location4=${widget
                                              .location4}",
                                          );
                                          if (result != null ||
                                              result == "backFromCheckpoint") {
                                            auditController.isAllCheckpointHasNA
                                                .value = false;
                                            await fetchAllCategoryData();
                                            setState(() {});
                                          }
                                        } else {
                                          var result = await CustomNavigator
                                              .pushTo("${Routes
                                              .CHECKPOINTS_LIST}?selCategoryName=${categoryController
                                              .categories[index]
                                              .activityCategoryName}&selCategoryId=${categoryController
                                              .categories[index]
                                              .intId}&selTradeId=${categoryMasterController
                                              .selectedCategory.value!
                                              .intId}&selActivityId=${activityController
                                              .selectedActivity.value!
                                              .intId}&selectedLocation1=${widget
                                              .selectedTowerId} &selectedLocation2=${widget
                                              .selectedFloorId}&selectedLocation3=${widget
                                              .selectedAreaId}",
                                          );
                                          if (result != null ||
                                              result == "backFromCheckpoint") {
                                            auditController.isAllCheckpointHasNA
                                                .value = false;
                                            await fetchAllCategoryData();
                                            setState(() {});
                                          }
                                        }
                                      }
                                      else{
                                        if (widget.location4 != null &&
                                            widget.location4 != "null" &&
                                            widget.location4 != "") {
                                          var result = await CustomNavigator
                                              .pushTo("${Routes
                                              .CHECKPOINTS_LIST}?selCategoryName=${categoryController
                                              .categories[index]
                                              .activityCategoryName}&selCategoryId=${categoryController
                                              .categories[index]
                                              .intId}&selTradeId=${categoryMasterController
                                              .selectedCategory.value!
                                              .intId}&selActivityId=${activityController
                                              .selectedActivity.value!
                                              .intId}&selectedLocation1=${widget
                                              .selectedTowerId} &selectedLocation2=${widget
                                              .selectedFloorId}&selectedLocation3=${widget
                                              .selectedAreaId}&location4=${widget
                                              .location4}",
                                          );
                                          if (result != null ||
                                              result == "backFromCheckpoint") {
                                            auditController.isAllCheckpointHasNA
                                                .value = false;
                                            await fetchAllCategoryData();
                                            setState(() {});
                                          }
                                        } else {
                                          var result = await CustomNavigator
                                              .pushTo("${Routes
                                              .CHECKPOINTS_LIST}?selCategoryName=${categoryController
                                              .categories[index]
                                              .activityCategoryName}&selCategoryId=${categoryController
                                              .categories[index]
                                              .intId}&selTradeId=${categoryMasterController
                                              .selectedCategory.value!
                                              .intId}&selActivityId=${activityController
                                              .selectedActivity.value!
                                              .intId}&selectedLocation1=${widget
                                              .selectedTowerId} &selectedLocation2=${widget
                                              .selectedFloorId}&selectedLocation3=${widget
                                              .selectedAreaId}",
                                          );
                                          if (result != null ||
                                              result == "backFromCheckpoint") {
                                            auditController.isAllCheckpointHasNA
                                                .value = false;
                                            await fetchAllCategoryData();
                                            setState(() {});
                                          }
                                        }
                                      }

                                    },
                                    child: Card(
                                      shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12)),
                                      elevation: 3,
                                      color: Colors.grey.shade50,
                                      margin: const EdgeInsets.symmetric(vertical: 10),
                                      child: Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Text(
                                                  categoryController.categories[index].activityCategoryName,
                                                  style: const TextStyle(
                                                      fontSize: 18, fontWeight: FontWeight.bold),
                                                ),
                                                (categoryController.categories[index].is_mandatory==1)?Text(
                                                  ' *',
                                                  style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                                      fontSize: 13,
                                                      color: ThemeConstant.ERROR_WARNING,
                                                      fontWeight: FontWeight.w600),
                                                ):Text(
                                                  ' (Optional)',
                                                  style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                                      fontSize: 13,
                                                      color: Colors.grey.shade700,
                                                      fontWeight: FontWeight.w600),
                                                )
                                              ],
                                            ),
                                            const SizedBox(height: 12),
                                            Row(
                                              children: [
                                                Icon(
                                                  auditController.auditSummaryList[0].actionValue>0?
                                                  Icons.cancel:Icons.check_circle,
                                                  color:  auditController.auditSummaryList[0].actionValue>0?ThemeConstant.ERROR_WARNING:ThemeConstant.COLOR_SUCCESS, size: 22
                                                  ,),

                                                CustomSpacers.width4,

                                                TextLabelRegular(
                                                  labelText: "Pending Checkpoints: ",
                                                  copyWith: Get.textTheme.titleMedium!.copyWith(
                                                      fontSize: 14,
                                                      fontWeight: FontWeight.w500
                                                  ),
                                                ),
                                                CustomSpacers.width4,

                                                TextLabelRegular(
                                                  labelText: auditController.auditSummaryList[0].actionValue.toString(),
                                                  copyWith: Get.textTheme.titleMedium!.copyWith(
                                                      fontSize: 16,
                                                      color: ThemeConstant.ERROR_WARNING,
                                                      fontWeight: FontWeight.w600
                                                  ),
                                                )

                                              ],
                                            ),
                                            const SizedBox(height: 12),
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                              children: List.generate(
                                                  auditController.auditSummaryList.length-1, (i) {
                                                final item = auditController.auditSummaryList[i+1];
                                                return (1>0)?Expanded(
                                                  child: Container(
                                                    margin: const EdgeInsets.symmetric(horizontal: 6),
                                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                                    decoration: BoxDecoration(
                                                      color: _getColorByType(item.actionType)
                                                          .withOpacity(0.1),
                                                      borderRadius: BorderRadius.circular(12),
                                                      border: Border.all(
                                                        color: _getColorByType(item.actionType),
                                                        width: 1.5,
                                                      ),
                                                    ),
                                                    child: Column(
                                                      children: [
                                                        Text(
                                                          "${item.actionValue}",
                                                          style: TextStyle(
                                                              fontSize: 22,
                                                              fontWeight: FontWeight.bold,
                                                              color:
                                                              _getColorByType(item.actionType)),
                                                        ),
                                                        const SizedBox(height: 6),
                                                        Text(
                                                          item.actionType,
                                                          textAlign: TextAlign.center,
                                                          style: const TextStyle(fontSize: 14),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ):SizedBox.shrink();
                                              }),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                          vSpacer(12),
                          PrimaryButtonV2(
                            onTap:() async{
                              if(auditController.hasAuditCompletedList.contains(false)){
                                ShowMessages().showSnackBarGreen("", "Please fill assessment of all checkpoints of mandatory categories");
                              }else {
                                finalAuditSavePopUp();
                              }
                            },
                            buttonText: "Next",
                          ),
                          vSpacer(24),
                        ],
                      ),
                    ) : SizedBox.shrink();
                  },
                ),





              ],
            ),
          ):
          Loader();
        }
      ),
    );
  }

  finalAuditSavePopUp(){
    etFinalObservations.clear();
    etFinalAreaOfImprovement.clear();
    Get.dialog(
      StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              insetPadding: const EdgeInsets.all(16),
              contentPadding: const EdgeInsets.all(16),
              content: SizedBox(
                width: Get.width * 0.9,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      CustomSpacers.height16,
                      const Text("You are about to submit the final audit report for this process.",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400,),
                      ),
                      CustomSpacers.height8,
                      const Text("Once submitted, you won’t be able to make any further changes.",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400,),
                      ),
                      CustomSpacers.height8,
                      const Text("Do you want to continue?",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500,),
                      ),
                      CustomSpacers.height16,
                      (MediaQuery.of(context).viewInsets.bottom==0)?CustomSpacers.height16:CustomSpacers.height8,
                      TextFieldPrimaryV2(
                        controller: etFinalObservations,
                        hint: "Observations",
                        label: "Observations",
                        isMandatory: auditController.isAllCheckpointHasNA.value,
                        maxLines: (MediaQuery.of(context).viewInsets.bottom==0)?3:2,

                      ),
                      CustomSpacers.height8,
                      (MediaQuery.of(context).viewInsets.bottom==0)?CustomSpacers.height16:CustomSpacers.height8,
                      TextFieldPrimaryV2(
                        controller: etFinalAreaOfImprovement,
                        hint: "Area of Improvement",
                        label: "Area of Improvement",
                        isMandatory: false,
                        maxLines: (MediaQuery.of(context).viewInsets.bottom==0)?3:2,

                      ),
                      CustomSpacers.height16,
                      CustomSpacers.height16,
                      PrimaryButtonV2Medium(
                        onTap: () async{
                          print("auditController.isAllCheckpointHasNA>>> ${auditController.isAllCheckpointHasNA.value}");
                          if(auditController.isAllCheckpointHasNA.value){
                            if(etFinalObservations.text.trim().isNotEmpty){
                              AuditCycle? auditCycle = await AuditCycleDao().getByServerId(auditController.activeAuditCycleDateModel.value!.intId!);
                              print("auditCycle>>> $auditCycle");
                              if(auditCycle != null){
                                auditCycle.status = "COMPLETE";
                                auditCycle.isSynced = false;
                                auditCycle.area_of_improvement = etFinalAreaOfImprovement.text.trim();
                                auditCycle.finalObservation = etFinalObservations.text.trim();
                               await AuditCycleDao().update(auditCycle);
                              }else{
                                print("error>>> $auditCycle");
                              }
                              CustomNavigator.pushReplace(Routes.INFORMATION_SUBMITTED);
                            }else{
                              ShowMessages().showSnackBarGreen("", "Please fill final observations");
                            }
                          }else{
                            AuditCycle? auditCycle = await AuditCycleDao().getByServerId(auditController.activeAuditCycleDateModel.value!.intId!);
                            print("auditCycle>>> $auditCycle");
                            if(auditCycle != null){
                              auditCycle.status = "COMPLETE";
                              auditCycle.isSynced = false;
                              auditCycle.area_of_improvement = etFinalAreaOfImprovement.text.trim();
                              auditCycle.finalObservation = etFinalObservations.text.trim();
                             await AuditCycleDao().update(auditCycle);
                            }else{
                              print("error>>> $auditCycle");
                            }
                            CustomNavigator.pushReplace(Routes.INFORMATION_SUBMITTED);
                          }

                        },
                        buttonText: "Submit",
                      ),
                      CustomSpacers.height16,
                      UnderlineButtonV2(
                        buttonText: "Cancel",
                        onTap: (){
                          Get.back();
                        },
                      ),
                      CustomSpacers.height16,


                    ],
                  ),
                ),
              ),
            );
          }
      ),
      barrierDismissible: false,
    );

  }

  Future<List<List<dynamic>>> fetchAllCategoryData() async {
    auditController.hasAuditCompletedList.clear();
    if(widget.comingFrom == "reviewPage"){
      Activity? activity = await ActivityDao().getByServerId(auditController.auditDetails[0].intId!);
      activityController.selectedActivity.value = activity;
    }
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
}
