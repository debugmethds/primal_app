import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:primal_app/Database/Controller/NcController.dart';
import 'package:primal_app/Database/Controller/ProjectController.dart';
import 'package:primal_app/Database/Controller/UserController.dart';
import 'package:primal_app/Database/Dao/NcChainDao.dart';
import 'package:primal_app/Database/Dao/NcDao.dart';
import 'package:primal_app/ProjectStructure/BackgroundContainer.dart';
import 'package:primal_app/ProjectStructure/CustomAppBar.dart';
import 'package:primal_app/ProjectStructure/CustomNavigator.dart';
import 'package:primal_app/ProjectStructure/Spacers.dart';
import 'package:primal_app/ProjectStructure/TextLabelPrimary.dart';
import 'package:primal_app/Utils/NcContants.dart';
import 'package:primal_app/Utils/PreferenceManager.dart';
import 'package:primal_app/Utils/ThemeConstant.dart';

import '../../ProjectStructure/Loader.dart';

class SelectProject extends StatefulWidget {
  const SelectProject({super.key});

  @override
  State<SelectProject> createState() => _SelectProjectState();
}

class _SelectProjectState extends State<SelectProject> {
  ProjectController projectController = Get.put(ProjectController());
  NcController ncController = Get.put(NcController());
  UserController userController = Get.put(UserController());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      // await projectController.loadProjects();
    });


  }

  Future<void> updateDashBoard() async{
    await ncController.getNcFromChain();
    int totalNcList = ncController.ncList.length;
    print("nc controller nc list length from chain ${ncController.ncList.length}");
    ncController.ncList.forEach((e){
      print("Nc item is synced ${e.isSynced} assign ${e.assignedTo} checker ${e.checkerId} maker ${e.makerId}");
    });
    setState(() {});

    var result = await ncController.getByConfirmStatusAndProjectId(
        status: [
          NcConstants.NC_STATUS_OPEN,
          NcConstants.NC_STATUS_NEW,
          NcConstants.NC_STATUS_RECTIFIED,
          NcConstants.NC_STATUS_REOPEN,
          NcConstants.NC_STATUS_APPROVER_OPEN,
          NcConstants.NC_STATUS_CLOSED,
          NcConstants.NC_STATUS_IMCOMPLETE_CLOSED,
          NcConstants.NC_STATUS_DUPLICATE_CLOSED,
        ],
        projectId: projectController.selectedProject.value!.intId!
    );
    int pendingCount = 0;
    print("pending list length ${result.length}");
    result.forEach((e){
      if (e.assignedTo == PreferenceManager().getUserId()) {
        pendingCount+=1;
      }
    });
    setState(() {});
    var unsyncedNc = await ncController.getUnsyncedNc(projectController.selectedProject.value!.intId!);

    // var userList = await userController.loadUsersByRoleEnum("MANAGEMENT");
    // print("user list length on home ${userList.length} ${userList[0].userName}");

    projectController.dashboardItems[0].pending = pendingCount;
    projectController.dashboardItems[0].total = totalNcList;
    projectController.dashboardItems[0].offline = unsyncedNc.length;
    projectController.ncProjectStatus(totalNc: projectController.dashboardItems[0].total,
        pendingNc: projectController.dashboardItems[0].pending);
    projectController.dashboardItems.refresh();
    projectController.getProjectDetails();
    setState(() {});
    // var progress = ((totalNcList.length - result.length)/totalNcList.length) * 100;
    // print("progress value $progress");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        showBackButton: true,
        title: "Back to Dashboard",
      ),
      body: Obx(() {
          return projectController.isLoading.value?Loader():
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16,vertical: 16),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  vSpacer(6),
                  const TextLabelSemiBold(labelText: "Select Projects"),
                  vSpacer(6),
                  ListView.builder(
                    itemCount: projectController.projects.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemBuilder: (context, index) {
                      var projectItem = projectController.projects[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: InkWell(
                          onTap: () async{
                            projectController.selectedProject.value = projectItem;
                            var userList = await userController.loadUsersByRoleEnum("MANAGEMENT");
                            print("user list length on home ${userList.length} ${userList[0].userName}");

                            print("Fetch selected project value ${projectController.selectedProject.value}");
                            updateDashBoard();
                            projectController.dashboardItems.refresh();
                            Get.back();
                          },
                          child: Obx(()=>
                              BackGroundContainer(
                                  padding: EdgeInsets.symmetric(horizontal: 16,vertical: 12),
                                  borderColor: projectController.selectedProject.value! == projectItem ?
                                  ThemeConstant.COLOR_ENABLED:Colors.grey.shade400,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      TextLabelSemiBold(labelText: projectController.projects[index].projectName),
                                      TextLabelRegular(labelText: projectController.projects[index].projectLocation,textColor: Color(0XFF9CA3AF)),
                                      // vSpacer(12),
                                      // Row(
                                      //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      //   children: [
                                      //     Row(
                                      //       children: [
                                      //         const Column(
                                      //           children: [
                                      //             TextLabelLarge(
                                      //               labelText: "10",
                                      //               textColor: Color(0XFFE34C23),
                                      //             ),
                                      //             TextLabelRegular(
                                      //               labelText: "Pending",
                                      //               textColor: Color(0XFF9CA3AF),
                                      //
                                      //             )
                                      //           ],
                                      //         ),
                                      //         hSpacer(16),
                                      //         const Column(
                                      //           children: [
                                      //             TextLabelLarge(
                                      //               labelText: "50",
                                      //               textColor: Color(0XFF4B5563),
                                      //             ),
                                      //             TextLabelRegular(
                                      //               labelText: "Pending",
                                      //               textColor: Color(0XFF9CA3AF),
                                      //
                                      //             )
                                      //           ],
                                      //         ),
                                      //
                                      //       ],
                                      //     ),
                                      //     const Column(
                                      //       children: [
                                      //         TextLabelLarge(
                                      //           labelText: "80%",
                                      //           textColor: Color(0XFF16A34A),
                                      //         ),
                                      //         TextLabelRegular(
                                      //           labelText: "Complete",
                                      //           textColor: Color(0XFF9CA3AF),
                                      //
                                      //         )
                                      //       ],
                                      //     ),
                                      //
                                      //   ],
                                      // )
                                    ],


                                  )
                              )
                          ),
                        ),
                      );
                    },),


                ],
              ),
            ),
          );
        }
      ),
    );
  }
}
