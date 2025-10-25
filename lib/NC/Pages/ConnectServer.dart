import 'package:flutter/material.dart';
import 'package:primal_app/Database/Controller/ProjectController.dart';
import 'package:get/get.dart';
import 'package:primal_app/Database/Controller/SyncController.dart';
import 'package:primal_app/ProjectStructure/Loader.dart';
import 'package:primal_app/ProjectStructure/Spacers.dart';
import 'package:primal_app/ProjectStructure/TextLabelPrimary.dart';
import 'package:primal_app/Utils/ThemeConstant.dart';

import '../../ProjectStructure/AppTheme.dart';
import '../../ProjectStructure/BackgroundContainer.dart';
import '../../ProjectStructure/CustomAppBar.dart';
import '../../ProjectStructure/CustomNavigator.dart';
import '../../Routing/AppRoutes.dart';

class ConnectServer extends StatefulWidget {
  const ConnectServer({super.key});

  @override
  State<ConnectServer> createState() => _ConnectServerState();
}

class _ConnectServerState extends State<ConnectServer> {

  ProjectController projectController = Get.put(ProjectController());
  SyncController syncController = Get.put(SyncController());
  final ScrollController _scrollController = ScrollController();
  bool usersInfo = false;
  bool checkListInfo = false;
  bool levelsInfo = false;
  bool inspInfo = false;

  final List<Map<String, dynamic>> buttons = [
    {
      'icon': Icons.location_on,
      'label': 'Select location',
      "isSelected":false
    },
    {
      'icon': Icons.category,
      'label': 'Select Category',
      "isSelected":false
    },
    {
      'icon': Icons.storage,
      'label': 'Connect Server',
      "isSelected":true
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

    WidgetsBinding.instance.addPostFrameCallback((_) async{
      // projectController.loadProjects();
      _scrollToIndex(2);
      // ncController.ncList.forEach((e){
      //   ncController.deleteNc(e);
      // });
    });
  }
  void _scrollToIndex(int index) {
    const double itemWidth = 120;
    double offset = index * (itemWidth + 16);
    _scrollController.animateTo(
      offset,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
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
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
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
                            if(index == 0){
                              CustomNavigator.pushTo(Routes.SELECT_LOCATION);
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
                Center(
                  child: Container(
                    margin: const EdgeInsets.all(20),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// Top Row - Tab ID + Button
                        // const Row(
                        //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        //   children: [
                        //     Text(
                        //       "Tab ID : 2099",
                        //       style: TextStyle(
                        //         fontSize: 16,
                        //         fontWeight: FontWeight.w600,
                        //       ),
                        //     ),
                        //   ],
                        // ),
                        // const SizedBox(height: 20),
                        //
                        // /// TextField
                        // TextField(
                        //   decoration: InputDecoration(
                        //     hintText: "Enter project name",
                        //     border: OutlineInputBorder(
                        //       borderRadius: BorderRadius.circular(8),
                        //     ),
                        //   ),
                        //   controller: TextEditingController(text: "Aranya"),
                        // ),
                        // const SizedBox(height: 20),

                        /// Checkboxes
                        CheckboxListTile(
                          value: usersInfo,
                          onChanged: (val) => setState(() => usersInfo = val!),
                          activeColor: ThemeConstant.COLOR_ENABLED,
                          title: const Text("Users Info"),
                          controlAffinity: ListTileControlAffinity.leading,
                        ),
                        CheckboxListTile(
                          value: checkListInfo,
                          onChanged: (val) => setState(() => checkListInfo = val!),
                          activeColor: ThemeConstant.COLOR_ENABLED,
                          title: const Text("CheckList Info"),
                          controlAffinity: ListTileControlAffinity.leading,
                        ),
                        CheckboxListTile(
                          value: levelsInfo,
                          onChanged: (val) => setState(() => levelsInfo = val!),
                          activeColor: ThemeConstant.COLOR_ENABLED,
                          title: const Text("Levels Info"),
                          controlAffinity: ListTileControlAffinity.leading,
                        ),
                        CheckboxListTile(
                          value: inspInfo,
                          onChanged: (val) => setState(() => inspInfo = val!),
                          activeColor: ThemeConstant.COLOR_ENABLED,
                          title: const Text("Insp. Info"),
                          controlAffinity: ListTileControlAffinity.leading,
                        ),
                        const SizedBox(height: 20),

                        /// Download Button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: (usersInfo || checkListInfo || levelsInfo || inspInfo)
                                  ? ThemeConstant.COLOR_ENABLED
                                  : Colors.grey, // ✅ Grey when no checkbox is selected
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            icon: const Icon(Icons.download, color: Colors.white),
                            label: const Text(
                              "Download",
                              style: TextStyle(fontSize: 16, color: Colors.white),
                            ),
                            onPressed: (usersInfo || checkListInfo || levelsInfo || inspInfo)
                                ? () async {
                              // await Get.put(SyncController()).pushLocalData();
                              await Get.put(SyncController()).syncAll();
                            }
                                : null, // ✅ Disabled if nothing selected
                          ),
                        ),

                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          Obx(() {
            return syncController.isDataSyncLoading.value?
            Container(
              height: Get.height,
              width: Get.width,
              color: Colors.black.withOpacity(0.3),
              child: Center(
                child: Column(
                  children: [
                    Container(
                      height: Get.height*0.25,
                      width: Get.width*0.6,
                      margin: const EdgeInsets.only(top: 100),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10)
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Loader(),
                          vSpacer(16),
                          const TextLabelRegular(
                              textAlign: TextAlign.center,
                              labelText: "Downloading data..."

                          )

                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ):const SizedBox.shrink();
          }
          )
        ],
      ),
    );
  }
}
