import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:primal_app/Database/Controller/ActivityCategoryCheckPointController.dart';
import 'package:primal_app/Database/Controller/ActivityCategoryController.dart';
import 'package:primal_app/Database/Controller/ActivityController.dart';
import 'package:primal_app/Database/Controller/CategoryMasterController.dart';
import 'package:primal_app/Database/Controller/ProjectController.dart';
import 'package:primal_app/Database/Controller/UserController.dart';
import 'package:primal_app/Database/Dao/CategoryMasterDao.dart';
import 'package:primal_app/Database/Dao/NcChainDao.dart';
import 'package:primal_app/Database/Dao/NcDao.dart';
import 'package:primal_app/Database/Model/CategoryMaster.dart';
import 'package:primal_app/Database/Model/NcChain.dart';
import 'package:primal_app/ProjectStructure/PrimaryButtonV2.dart';
import 'package:primal_app/ProjectStructure/TextFieldPrimaryV2.dart';
import 'package:primal_app/Utils/NcContants.dart';
import 'package:primal_app/Utils/PreferenceManager.dart';

import '../../Database/Controller/NcController.dart';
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
import '../../ProjectStructure/Spacers.dart';
import '../../ProjectStructure/TextLabelPrimary.dart';
import '../../Routing/AppRoutes.dart';
import '../../Utils/ThemeConstant.dart';

class SelectCategory extends StatefulWidget {
  final String selectedTowerId;
  final String selectedFloorId;
  final String selectedAreaId;
  final String? location4;
  const SelectCategory({super.key,this.location4, required this.selectedTowerId,required this.selectedFloorId,required this.selectedAreaId});

  @override
  State<SelectCategory> createState() => _SelectCategoryState();
}

class _SelectCategoryState extends State<SelectCategory> {
  CategoryMasterController categoryMasterController = CategoryMasterController();
  ActivityController activityController = ActivityController();
  ActivityCategoryController categoryController = ActivityCategoryController();
  ActivityCategoryCheckPointController checkpointController = ActivityCategoryCheckPointController();
  UserController userController = Get.put(UserController());
  TextEditingController etTrade = TextEditingController();
  TextEditingController etActivity = TextEditingController();
  TextEditingController etCategory = TextEditingController();
  TextEditingController etCheckPoint = TextEditingController();
  TextEditingController etObservations = TextEditingController();
  NcController ncController = NcController();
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
    },
    {
      'icon': Icons.library_add_check_rounded,
      'label': 'Check Status',
      "isSelected":false
    },
  ];
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_){
      print("location 4 init ${widget.location4}");
      userController.getCurrentUserRole();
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
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // vSpacer(44),
            Container(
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
                          CustomNavigator.pushTo(Routes.SELECT_LOCATION);
                        }else if(index == 2){
                          CustomNavigator.pushTo(Routes.CONNECT_SERVER);
                        }else if(index == 3){
                            CustomNavigator.pushTo(Routes.CHECK_STATUS);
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
            ),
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
                  const TextLabelRegular(labelText: "NC",textColor: Color(0XFFE34C23),),
                ],
              ),
            ),
            vSpacer(16),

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
                          "NC",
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
                  FutureBuilder<List<CategoryMaster>?>(
                    future: CategoryMasterDao().getAll(), // only one !
                    builder: (BuildContext context, AsyncSnapshot<List<CategoryMaster>?> snapshot) {
                      return snapshot.hasData ? CustomTypeAheadWidgetV2<CategoryMaster>(
                        itemBuilder: (context, category) {
                          return ListTile(
                            title: Text(category.categoryName),
                          );
                        },
                        onSelected: (category) {
                          print("on selected ${category.categoryName}");
                          categoryMasterController.selectedCategory.value = category;
                          etTrade.text = category.categoryName;
                          activityController.selectedActivity.value = null;
                          activityController.selectedActivityValue.value = "";
                          etActivity.text = "";
                          categoryController.selectedCategory.value = null;
                          categoryController.selectedCategoryValue.value = "";
                          etCategory.text = "";
                          categoryController.categories.clear();
                          checkpointController.selectedCheckPoint.value = null;
                          checkpointController.selectedCheckPointValue.value = "";
                          etCheckPoint.text = "";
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
                  ),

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
                  CustomTypeAheadWidgetV2<Activity>(
                    itemBuilder: (context, activity) {
                      return ListTile(
                        title: Text(activity.activityName),
                      );
                    },
                    onSelected: (activity) {
                      print("on selected ${activity}");
                      activityController.selectedActivity.value = activity;
                      activityController.selectedActivityValue.value = activity.activityName;
                      etActivity.text = activity.activityName;
                      categoryController.selectedCategory.value = null;
                      categoryController.selectedCategoryValue.value = "";
                      etCategory.text = "";
                      categoryController.categories.clear();
                      checkpointController.selectedCheckPoint.value = null;
                      checkpointController.selectedCheckPointValue.value = "";
                      etCheckPoint.text = "";
                      categoryController.loadByActivityId(activity.intId!);
                      print("Selected tower ${activity.activityName}");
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
                  vSpacer(14),

                  Obx(()=>
                      categoryController.categories.isNotEmpty ?  Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const TextLabelMedium(labelText: "Category"),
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
                          CustomTypeAheadWidgetV2<ActivityCategory>(
                            itemBuilder: (context, category) {
                              return ListTile(
                                title: Text(category.activityCategoryName),
                              );
                            },
                            onSelected: (category) {
                              print("on selected ${category}");
                              categoryController.selectedCategory.value = category;
                              categoryController.selectedCategoryValue.value = category.activityCategoryName;
                              etCategory.text = category.activityCategoryName;
                              checkpointController.selectedCheckPoint.value = null;
                              checkpointController.selectedCheckPointValue.value = "";
                              etCheckPoint.text = "";
                              checkpointController.loadByCategoryId(
                                  category.intId!
                              );
                              print("Selected tower ${category.activityCategoryName}");
                              setState(() {});
                            },
                            suggestionsCallback: (search) {
                              // filter towers by search text
                              if (search.isEmpty) {
                                return categoryController.categories; // show all if empty
                              }
                              return categoryController.categories
                                  .where((t) => t.activityCategoryName
                                  .toLowerCase()
                                  .contains(search.toLowerCase()))
                                  .toList();
                            },
                            textEditingController: etCategory,
                            hintText: "Search Category",
                          ),
                        ],
                      ) : SizedBox.shrink(),
                  ),


                  vSpacer(14),
                  Row(
                    children: [
                      const TextLabelMedium(labelText: "Check-Point"),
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
                  CustomTypeAheadWidgetV2<ActivityCategoryCheckPoint>(
                    itemBuilder: (context, checkpoint) {
                      return ListTile(
                        title: Text(checkpoint.checkPointName),
                      );
                    },
                    onSelected: (checkpoint) {
                      print("on selected ${checkpoint}");
                      checkpointController.selectedCheckPoint.value = checkpoint;
                      checkpointController.selectedCheckPointValue.value = checkpoint.checkPointName;
                      etCheckPoint.text = checkpoint.checkPointName;
                      print("Selected tower ${checkpoint.checkPointName}");
                      setState(() {});
                    },
                    suggestionsCallback: (search) {
                      // filter towers by search text
                      if (search.isEmpty) {
                        return checkpointController.checkPoints; // show all if empty
                      }
                      return checkpointController.checkPoints
                          .where((t) => t.checkPointName
                          .toLowerCase()
                          .contains(search.toLowerCase()))
                          .toList();
                    },
                    textEditingController: etCheckPoint,
                    hintText: "Search Check-Point",
                  ),

                  vSpacer(14),
                  Row(
                    children: [
                      const TextLabelMedium(labelText: "Observations"),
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

                  TextFieldPrimaryV2(
                    controller: etObservations,
                    onChanged: (v){
                      setState(() {
                      });
                    },
                    hint: "Observations",
                    isLabelNeeded: false,
                    maxLines: 3,
                  ),
                  vSpacer(32),

                  PrimaryButtonV2(
                    onTap: activityController.selectedActivity.value  != null &&
                        categoryController.selectedCategory.value != null &&
                        checkpointController.selectedCheckPoint.value != null &&
                        etObservations.text.trim().isNotEmpty
                      ?() async{
                      print("widget.tower>>> ${widget.selectedTowerId}>>> ${widget.selectedFloorId}>>> ${widget.selectedAreaId}");
                      print("activity ${activityController.selectedActivity.value!.activityName}");
                      print("category ${categoryController.selectedCategory.value!.activityCategoryName} and category id ${categoryController.selectedCategory.value!.sembastId}");
                      print("checkpoint ${checkpointController.selectedCheckPoint.value!.checkPointName}");
                      print("estimated days ${checkpointController.selectedCheckPoint.value!.days!}");
                      print("location4 ${widget.location4}");
                      var ncId = await ncController.addNc(Nc(
                          projectId: Get.put(ProjectController()).selectedProject.value!.sembastId!,
                          projectBuildingTowerId: int.parse(widget.selectedTowerId),
                          projectFloorLevelId: int.parse(widget.selectedFloorId),
                          projectAreaId: int.parse(widget.selectedAreaId),
                          activityId: activityController.selectedActivity.value!.sembastId!,
                          activityCategoryId: categoryController.selectedCategory.value!.sembastId!,
                          activityCategoryCheckPointId: checkpointController.selectedCheckPoint.value!.sembastId!,
                          lastUpdatedByUserName:PreferenceManager().getName(),
                          observation: etObservations.text.trim().toString(),
                          assignedTo: PreferenceManager().getUserId(),
                          checkerId: userController.currentUserRole.value == "CHECKER" ? PreferenceManager().getUserId() : null,
                          makerId: null,
                          nc_status: NcConstants.NC_STATUS_NEW,
                          ncCreatedDate: DateTime.now(),
                          location4: widget.location4 != null ? int.parse(widget.location4!) : 0,
                          estimatedDate: checkpointController.selectedCheckPoint.value!.days!,
                          createdBy: PreferenceManager().getUserId(),
                          updated_by: PreferenceManager().getUserId(),
                          tradeId: categoryMasterController.selectedCategory.value!.intId!,
                          isSynced: false,
                      ));
                      print("setting checker id when creating draft ${userController.currentUserRole.value == "CHECKER" ? PreferenceManager().getUserId() : null}");
                      var ncChainId = await NcChainDao().insert(NcChain(
                          isSynced: false,
                          projectId: Get.put(ProjectController()).selectedProject.value!.intId!,
                          ncId: ncId,
                          nc_status: NcConstants.NC_STATUS_NEW,
                          createdById: PreferenceManager().getUserId(),
                          createdAt: DateTime.now(),
                          assignedTo: PreferenceManager().getUserId(),
                          updatedById: PreferenceManager().getUserId()));
                      print("nc chain id $ncChainId");
                      print("ncID>>> ${ncId.toString()}");
                      CustomNavigator.pushTo(Routes.CHECK_STATUS,arguments:  {"ncId" : ncId});
                    }:null,
                    buttonText: "Next",
                  ),
                  vSpacer(24),
                ],
              ),
            ),



          ],
        ),
      ),
    );
  }
}
