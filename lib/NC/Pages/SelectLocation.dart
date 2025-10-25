import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:primal_app/Database/Controller/Location4Controller.dart';
import 'package:primal_app/Database/Controller/NcController.dart';
import 'package:primal_app/Database/Controller/ProjectAreaController.dart';
import 'package:primal_app/Database/Controller/ProjectBuildingTowerController.dart';
import 'package:primal_app/Database/Controller/ProjectController.dart';
import 'package:primal_app/Database/Controller/ProjectFloorLevelController.dart';
import 'package:primal_app/Database/Controller/UserController.dart';
import 'package:primal_app/Database/Dao/Location4Dao.dart';
import 'package:primal_app/Database/Dao/ProjectAreaDao.dart';
import 'package:primal_app/Database/Dao/ProjectBuildingTowerDao.dart';
import 'package:primal_app/Database/Dao/ProjectFloorLevelDao.dart';
import 'package:primal_app/Database/Model/Location4.dart';
import 'package:primal_app/Database/Model/ProjectArea.dart';
import 'package:primal_app/Database/Model/ProjectFloorLevel.dart';
import 'package:primal_app/ProjectStructure/CustomDropDownButtonV2.dart';
import 'package:primal_app/ProjectStructure/CustomNavigator.dart';
import 'package:primal_app/ProjectStructure/CustomTypeAheadWidgetV2.dart';
import 'package:primal_app/ProjectStructure/ShowMessages.dart';
import 'package:primal_app/ProjectStructure/Spacers.dart';
import 'package:primal_app/ProjectStructure/TextLabelPrimary.dart';

import '../../Database/Model/ProjectBuildingTower.dart';
import '../../ProjectStructure/AppTheme.dart';
import '../../ProjectStructure/BackgroundContainer.dart';
import '../../ProjectStructure/CustomAppBar.dart';
import '../../ProjectStructure/PrimaryButtonV2.dart';
import '../../Routing/AppRoutes.dart';
import '../../Utils/ThemeConstant.dart';

class SelectLocation extends StatefulWidget {
  const SelectLocation({super.key});

  @override
  State<SelectLocation> createState() => _SelectLocationState();
}

class _SelectLocationState extends State<SelectLocation> {

  String? selectedBuilding;
  String? selectedFloor;
  String? selectedArea;
  ProjectBuildingTowerController projectBuildingTowerController = ProjectBuildingTowerController();
  ProjectFloorLevelController projectFloorLevelController = ProjectFloorLevelController();
  ProjectAreaController projectAreaController = ProjectAreaController();
  Location4Controller location4controller = Location4Controller();
  TextEditingController etLocationSearch = TextEditingController();
  TextEditingController etBuildingName = TextEditingController();
  TextEditingController etFloorName = TextEditingController();
  TextEditingController etAreaName = TextEditingController();
  TextEditingController etLocation4 = TextEditingController();
  NcController ncController = Get.put(NcController());
  UserController userController = Get.put(UserController());
  ProjectController projectController = Get.put(ProjectController());
  final ScrollController _scrollController = ScrollController();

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

  List<MergedLocationSearchModel> mergedLocationList = [];

  Future<void> searchMergedLocation({required String searchText}) async {
    mergedLocationList.clear();

    // Fetch all towers for selected project
    List<ProjectBuildingTower> location1List = await ProjectBuildingTowerDao()
        .getByProjectId(projectController.selectedProject.value!.intId!);

    for (var location1Item in location1List) {
      // Fetch floors under tower
      List<ProjectFloorLevel> location2List =
      await ProjectFloorLevelDao().getByProjectBuildingTowerId(location1Item.intId!);

      for (var location2Item in location2List) {
        // Fetch areas under floor
        List<ProjectArea> location3List =
        await ProjectAreaDao().getByFloorLevelId(location2Item.intId!);

        for (var location3Item in location3List) {
          // Add merged model without Location4
          mergedLocationList.add(
            MergedLocationSearchModel(
              projectBuildingTower: location1Item,
              projectFloorLevel: location2Item,
              projectArea: location3Item,
              location4: null, // keep null but won’t add Location4 entries
            ),
          );

          print("Merged: ${location1Item.buildingTowerName} "
              "-> ${location2Item.buildingFloorLevelName} "
              "-> ${location3Item.projectAreaName}");
        }
      }
    }

    // Optional: Filter by search text while building list
    if (searchText.isNotEmpty) {
      mergedLocationList = mergedLocationList.where((model) {
        final text = "${model.projectBuildingTower?.buildingTowerName ?? ''} "
            "${model.projectFloorLevel?.buildingFloorLevelName ?? ''} "
            "${model.projectArea?.projectAreaName ?? ''}";
        return text.toLowerCase().contains(searchText.toLowerCase());
      }).toList();
    }
  }



  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async{
      await userController.getCurrentUserRole();
      await projectBuildingTowerController.loadAll(Get.put(ProjectController()).selectedProject.value?.sembastId);
      location4controller.locations.clear();
      if(ncController.selectedLocation1.value != null){
        etBuildingName.text = ncController.selectedLocation1.value!.buildingTowerName;
        projectFloorLevelController.loadByProjectBuildingTowerId(ncController.selectedLocation1.value!.intId!);
      }
      if(ncController.selectedLocation2.value != null){
        etFloorName.text  = ncController.selectedLocation2.value!.buildingFloorLevelName;
        projectAreaController.loadByFloorLevelId(ncController.selectedLocation2.value!.intId!);
      }
      if(ncController.selectedLocation3.value != null){
        etAreaName.text  = ncController.selectedLocation3.value!.projectAreaName;
        location4controller.loadByAreaId(ncController.selectedLocation3.value!.intId!);
      }
      if(ncController.selectedLocation4.value != null){
        etLocation4.text  = ncController.selectedLocation4.value!.location4Name;
      }

      _scrollToIndex(0);
    });
  }

  void _scrollToIndex(int index) {
    const double itemWidth = 120;
    double offset = index * (itemWidth + 16);
    _scrollController.animateTo(
      offset,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeIn,
    );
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
          return SingleChildScrollView(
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
                      controller: _scrollController,
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemCount: buttons.length,
                      itemBuilder: (context, index) {
                        final button = buttons[index];
                        return InkWell(
                          onTap: (){
                            print("wertyu>>> ${projectBuildingTowerController.selectedBuilding.value}");
                            if(index == 1){
                              if(projectBuildingTowerController.selectedTower.value != null &&
                                  projectFloorLevelController.selectedFloor.value != null &&
                                  projectAreaController.selectedProjectArea.value != null ){
                                CustomNavigator.pushTo("${Routes.SELECT_CATEGORY}?selectedLocation1=${projectBuildingTowerController.selectedTower.value!.sembastId}&selectedLocation2=${projectFloorLevelController.selectedFloor.value!.sembastId}&selectedLocation3=${projectAreaController.selectedProjectArea.value!.sembastId}");
                              }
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
                Stack(
                  children: [
                    Column(
                      children: [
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

                              const Row(
                                children: [
                                  Icon(
                                    Icons.location_on_outlined,
                                    color: Color(0XFFE34C23),
                                    size: 24,
                                  ),
                                  TextLabelMedium(labelText: "Location Details")
                                ],
                              ),
                              vSpacer(12),
                              const TextLabelMedium(labelText: "Search"),
                              vSpacer(8),
                              CustomTypeAheadWidgetV2<MergedLocationSearchModel>(
                                itemBuilder: (context, model) {
                                  return ListTile(
                                    title: Text('${model.projectBuildingTower!.buildingTowerName} -> ${model.projectFloorLevel!.buildingFloorLevelName} -> ${model.projectArea!.projectAreaName}'),
                                  );
                                },
                                onSelected: (model) {
                                  // print("onc selected ...................");
                                  print("Selected model ${model.projectBuildingTower!.buildingTowerName}");
                                  print("Selected model2 ${model.projectFloorLevel!.buildingFloorLevelName}");
                                  projectBuildingTowerController.selectedTower.value = model.projectBuildingTower!;
                                  etBuildingName.text = model.projectBuildingTower!.buildingTowerName;
                                  projectFloorLevelController.loadByProjectBuildingTowerId(model.projectBuildingTower!.intId!);

                                  projectFloorLevelController.selectedFloor.value = model.projectFloorLevel;
                                  projectFloorLevelController.selectedFloorValue.value = model.projectFloorLevel!.buildingFloorLevelName;
                                  etFloorName.text = model.projectFloorLevel!.buildingFloorLevelName;
                                  projectAreaController.loadByFloorLevelId(model.projectFloorLevel!.intId!);


                                  projectAreaController.selectedProjectArea.value = model.projectArea;
                                  projectAreaController.selectedProjectAreaValue.value = model.projectArea!.projectAreaName;
                                  etAreaName.text = model.projectArea!.projectAreaName;
                                  location4controller.locations.clear();
                                  location4controller.loadByAreaId(model.projectArea!.intId!);

                                  etLocationSearch.text = '${model.projectBuildingTower!.buildingTowerName} -> ${model.projectFloorLevel!.buildingFloorLevelName} -> ${model.projectArea!.projectAreaName}';
                                  setState(() {});
                                },
                                suggestionsCallback: (search) async{
                                  print("Search item $search");
                                  await searchMergedLocation(searchText: search);
                                  if (search.isEmpty) {
                                    return mergedLocationList; // show all if empty
                                  }
                                  return mergedLocationList.where((t) {
                                    final text = "${t.projectBuildingTower?.buildingTowerName ?? ''} "
                                        "${t.projectFloorLevel?.buildingFloorLevelName ?? ''} "
                                        "${t.projectArea?.projectAreaName ?? ''} "
                                        "";

                                    return text.toLowerCase().contains(search.toLowerCase());
                                  }).toList();
                                },
                                textEditingController: etLocationSearch,
                                hintText: "Search",
                              ),

                              vSpacer(12),


                              Row(
                                children: [
                                  const TextLabelMedium(labelText: "Building/Tower"),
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
                              CustomTypeAheadWidgetV2<ProjectBuildingTower>(
                                itemBuilder: (context, tower) {
                                  return ListTile(
                                    title: Text(tower.buildingTowerName),
                                  );
                                },
                                onSelected: (tower) {
                                  print("on selected ${tower}");
                                  projectBuildingTowerController.selectedTower.value = tower;
                                  projectBuildingTowerController.selectedBuilding.value = tower.buildingTowerName;
                                  etBuildingName.text = tower.buildingTowerName;
                                  projectFloorLevelController.loadByProjectBuildingTowerId(tower.intId!);
                                  print("Selected tower ${tower.buildingTowerName}");
                                  setState(() {});
                                },
                                suggestionsCallback: (search) {
                                  // filter towers by search text
                                  if (search.isEmpty) {
                                    return projectBuildingTowerController.towers; // show all if empty
                                  }
                                  return projectBuildingTowerController.towers
                                      .where((t) => t.buildingTowerName
                                      .toLowerCase()
                                      .contains(search.toLowerCase()))
                                      .toList();
                                },
                                textEditingController: etBuildingName,
                                hintText: "Building/Tower",
                              ),

                              if(projectFloorLevelController.floorLevels.isNotEmpty)...[
                                vSpacer(14),
                                Row(
                                  children: [
                                    const TextLabelMedium(labelText: "Floor/Level"),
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
                                CustomTypeAheadWidgetV2<ProjectFloorLevel>(
                                  itemBuilder: (context, floorLevel) {
                                    return ListTile(
                                      title: Text(floorLevel.buildingFloorLevelName),
                                    );
                                  },
                                  onSelected: (floorLevel) {
                                    print("on selected ${floorLevel}");
                                    projectFloorLevelController.selectedFloor.value = floorLevel;
                                    projectFloorLevelController.selectedFloorValue.value = floorLevel.buildingFloorLevelName;
                                    etFloorName.text = floorLevel.buildingFloorLevelName;
                                    projectAreaController.loadByFloorLevelId(floorLevel.intId!);
                                    print("Selected tower ${floorLevel.buildingFloorLevelName}");
                                    setState(() {});
                                  },
                                  suggestionsCallback: (search) {
                                    // filter towers by search text
                                    if (search.isEmpty) {
                                      return projectFloorLevelController.floorLevels; // show all if empty
                                    }
                                    return projectFloorLevelController.floorLevels
                                        .where((t) => t.buildingFloorLevelName
                                        .toLowerCase()
                                        .contains(search.toLowerCase()))
                                        .toList();
                                  },
                                  textEditingController: etFloorName,
                                  hintText: "Floor/Level",
                                ),
                              ],
                              if(projectAreaController.projectAreas.isNotEmpty)...[
                                vSpacer(14),
                                Row(
                                  children: [
                                    const TextLabelMedium(labelText: "Suite/Unit/Apartment"),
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
                                CustomTypeAheadWidgetV2<ProjectArea>(
                                  itemBuilder: (context, area) {
                                    return ListTile(
                                      title: Text(area.projectAreaName),
                                    );
                                  },
                                  onSelected: (area) {
                                    print("on selected ${area}");
                                    projectAreaController.selectedProjectArea.value = area;

                                    // update selected name in controller
                                    projectAreaController.selectedProjectAreaValue.value = area.projectAreaName;
                                    // set text in search box
                                    etAreaName.text = area.projectAreaName;
                                    // location4controller.loadAll();
                                    location4controller.locations.clear();
                                    location4controller.loadByAreaId(area.intId!);
                                    print("Selected tower ${area.projectAreaName}");

                                    setState(() {});
                                  },
                                  suggestionsCallback: (search) {
                                    // filter towers by search text
                                    if (search.isEmpty) {
                                      return projectAreaController.projectAreas; // show all if empty
                                    }
                                    return projectAreaController.projectAreas
                                        .where((t) => t.projectAreaName
                                        .toLowerCase()
                                        .contains(search.toLowerCase()))
                                        .toList();
                                  },
                                  textEditingController: etAreaName,
                                  hintText: "Suite/Unit/Apartment",
                                ),
                              ],

                              if(location4controller.locations.isNotEmpty)...[
                                vSpacer(14),
                                Row(
                                  children: [
                                    const TextLabelMedium(labelText: "Specific Area"),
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
                                CustomTypeAheadWidgetV2<Location4>(
                                  itemBuilder: (context, location4) {
                                    return ListTile(
                                      title: Text(location4.location4Name),
                                    );
                                  },
                                  onSelected: (location4) {

                                    location4controller.selectedLocation.value = location4;

                                    // set text in search box
                                    etLocation4.text = location4.location4Name;
                                    setState(() {});
                                  },
                                  suggestionsCallback: (search) {
                                    // filter towers by search text
                                    if (search.isEmpty) {
                                      return location4controller.locations; // show all if empty
                                    }
                                    return location4controller.locations
                                        .where((t) => t.location4Name
                                        .toLowerCase()
                                        .contains(search.toLowerCase()))
                                        .toList();
                                  },
                                  textEditingController: etLocation4,
                                  hintText: "Specific Area",
                                ),
                              ],

                              vSpacer(32),
                              PrimaryButtonV2(
                                onTap: etBuildingName.text.trim() != "" &&
                                    etFloorName.text.trim() != "" &&
                                    etAreaName.text.trim() != ""?(){
                                  if (location4controller.locations.isNotEmpty && location4controller.selectedLocation.value != null && etLocation4.text.isNotEmpty){
                                    print("location 4 not empty ${location4controller.locations.length} and selected location ${location4controller.selectedLocation.value!.location4Name}");
                                    ncController.selectedLocation1.value = projectBuildingTowerController.selectedTower.value??ncController.selectedLocation1.value;
                                    ncController.selectedLocation2.value = projectFloorLevelController.selectedFloor.value??ncController.selectedLocation2.value;
                                    ncController.selectedLocation3.value = projectAreaController.selectedProjectArea.value??ncController.selectedLocation3.value;
                                    ncController.selectedLocation4.value = location4controller.selectedLocation.value??ncController.selectedLocation4.value;
                                    CustomNavigator.pushTo("${Routes
                                        .SELECT_CATEGORY}?selectedLocation1=${ncController.selectedLocation1.value!
                                        .intId}&selectedLocation2=${ncController.selectedLocation2.value!
                                        .intId}&selectedLocation3=${ncController.selectedLocation3.value!.intId}&location4=${ncController.selectedLocation4.value != null ? ncController.selectedLocation4.value!.intId! : 0}");
                                  }else{
                                    if (location4controller.locations.isNotEmpty){
                                      ShowMessages().showSnackBarRed('', 'Select Location 4');
                                    }else{
                                      print("location sdfsdfs........location length ${location4controller.locations.length} and selectd location ${location4controller.selectedLocation.value}");
                                      ncController.selectedLocation1.value = projectBuildingTowerController.selectedTower.value??ncController.selectedLocation1.value;
                                      ncController.selectedLocation2.value = projectFloorLevelController.selectedFloor.value??ncController.selectedLocation2.value;
                                      ncController.selectedLocation3.value = projectAreaController.selectedProjectArea.value??ncController.selectedLocation3.value;
                                      CustomNavigator.pushTo("${Routes
                                          .SELECT_CATEGORY}?selectedLocation1=${ncController.selectedLocation1.value!
                                          .intId}&selectedLocation2=${ncController.selectedLocation2.value!
                                          .intId}&selectedLocation3=${ncController.selectedLocation3.value!.intId}&location4=0");
                                    }
                                  }


                                }:null,
                                buttonText: "Next",
                              ),
                              vSpacer(24),
                            ],
                          ),
                        ),
                      ],
                    ),

                    userController.currentUserRole.value == "MAKER" ? GestureDetector(
                      onTap: (){
                        ShowMessages().showSnackBarRed('', 'No Access');
                      },
                      child: Container(
                        height: Get.height,
                        width: Get.width,
                        color: Colors.transparent,
                      ),
                    ) : SizedBox.shrink()
                  ],
                )




              ],
            ),
          );
        }
      ),
    );
  }
}

class MergedLocationSearchModel{
  ProjectBuildingTower? projectBuildingTower;
  ProjectFloorLevel? projectFloorLevel;
  ProjectArea? projectArea;
  Location4? location4;

  MergedLocationSearchModel({this.projectBuildingTower, this.projectFloorLevel,
      this.projectArea, this.location4});
}

