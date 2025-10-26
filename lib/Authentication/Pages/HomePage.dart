import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:primal_app/Audit/Controller/AuditController.dart';
import 'package:primal_app/Authentication/Controller/AuthController.dart';
import 'package:primal_app/Database/Controller/NcController.dart';
import 'package:primal_app/Database/Controller/SyncController.dart';
import 'package:primal_app/Database/Controller/UserController.dart';
import 'package:primal_app/Database/Dao/AuditCycleDao.dart';
import 'package:primal_app/Database/Dao/AuditDetailDao.dart';
import 'package:primal_app/Database/Dao/NcChainDao.dart';
import 'package:primal_app/Database/Dao/NcDao.dart';
import 'package:primal_app/Database/Model/AuditCycleModel.dart';
import 'package:primal_app/Database/Model/AuditDetail.dart';
import 'package:primal_app/ProjectStructure/BackgroundContainer.dart';
import 'package:primal_app/ProjectStructure/CustomAppBar.dart';
import 'package:primal_app/ProjectStructure/CustomDialogWidgetV2.dart';
import 'package:primal_app/ProjectStructure/CustomNavigator.dart';
import 'package:primal_app/ProjectStructure/LinearProgressBar.dart';
import 'package:primal_app/ProjectStructure/ShowMessages.dart';
import 'package:primal_app/ProjectStructure/TextLabelPrimary.dart';
import 'package:primal_app/Routing/AppRoutes.dart';
import 'package:primal_app/Utils/NcContants.dart';
import 'package:primal_app/Utils/PreferenceManager.dart';
import 'package:primal_app/Utils/ThemeConstant.dart';
import 'package:primal_app/Utils/simmer/loading.dart';

import '../../Database/Controller/ProjectController.dart';
import '../../ProjectStructure/Loader.dart';
import '../../ProjectStructure/Spacers.dart';
import '../Model/DashboardItemDataModel.dart';

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${this.substring(1).toLowerCase()}";
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  ProjectController projectController = Get.put(ProjectController());
  NcController ncController = Get.put(NcController());
  SyncController syncController = Get.put(SyncController());
  AuditController auditController = Get.put(AuditController());
  UserController userController = Get.put(UserController());

  bool isAuditCycleEnabled = false;

  int noOfPendingNc = 0;
  int noOfTotalNc = 0;
  int noOfOfflineNc = 0;

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        // ShowMessages().showSnackBarRed("", "resumed");
        break;
      case AppLifecycleState.inactive:
        break;
      case AppLifecycleState.paused:
        break;
      case AppLifecycleState.detached:
        break;
      case AppLifecycleState.hidden:
      // TODO: Handle this case.
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      // AuditCycle? cycle = await AuditCycleDao().getByServerId(1);
      // cycle!.status = "ACTIVE";
      // AuditCycleDao().update(cycle);
      // await Get.put(SyncController()).syncAll();
      // await Get.put(ProjectController()).loadProjects();
      // PreferenceManager().saveSelProjectId(selProjectId: Get.put(ProjectController()).selectedProject.value?.intId);
      // await syncController.pushLocalData();
      // await syncController.syncAll();
      // ncController.ncList.forEach((e){
      //   ncController.deleteNc(e);
      // });
      if (projectController.selectedProject.value == null) {
        print("selected project on home is null");
        await projectController.loadProjects();
        PreferenceManager().saveSelProjectId(
          selProjectId: projectController.selectedProject.value?.sembastId,
        );
      } else {
        print("selected project on home is not null");
      }

      print(
        "Fetch selected project value ${projectController.selectedProject.value}",
      );
      // await ncController.getNcFromChainByStatus([NcConstants.NC_STATUS_OPEN]);
      // await ncController.getNcFromAllChains();

      await updateDashBoard();

      setState(() {});
    });
  }

  Future<void> updateDashBoard() async {
    await ncController.getNcFromChain();
    int totalNcList = ncController.ncList.length;
    print(
      "nc controller nc list length from chain ${ncController.ncList.length}",
    );
    ncController.ncList.forEach((e) {
      print(
        "Nc item is synced ${e.isSynced} assign ${e.assignedTo} checker ${e.checkerId} maker ${e.makerId}",
      );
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
      projectId: projectController.selectedProject.value!.intId!,
    );
    int pendingCount = 0;
    print("pending list length ${result.length}");
    result.forEach((e) {
      if (e.assignedTo == PreferenceManager().getUserId()) {
        pendingCount += 1;
      }
    });
    setState(() {});
    var unsyncedNc = await ncController.getUnsyncedNc(
      projectController.selectedProject.value!.intId!,
    );

    // var userList = await userController.loadUsersByRoleEnum("MANAGEMENT");
    // print("user list length on home ${userList.length} ${userList[0].userName}");

    List<AuditCycle> pendingList = await AuditCycleDao().getPendingAuditForUser(
      projectController.selectedProject.value!.intId!,
      PreferenceManager().getUserId(),
    );
    List<AuditCycle> totalList = await AuditCycleDao().getAllAuditForUser(
      projectController.selectedProject.value!.intId!,
      PreferenceManager().getUserId(),
    );

    List<AuditDetail> auditDetailsList = await AuditDetailDao().getAll();

    List<AuditDetail> offlineList = [];
    int offlineNo = 0;
    auditDetailsList.forEach((element) {
      if (element.isSynced == false) {
        offlineNo += 1;
      }
    });
    projectController.dashboardItems[1].pending = pendingList.length;
    projectController.dashboardItems[1].total = totalList.length;
    projectController.dashboardItems[1].offline = offlineNo;

    projectController.dashboardItems[0].pending = pendingCount;
    projectController.dashboardItems[0].total = totalNcList;
    projectController.dashboardItems[0].offline = unsyncedNc.length;
    projectController.ncProjectStatus(
      totalNc: projectController.dashboardItems[0].total,
      pendingNc: projectController.dashboardItems[0].pending,
    );
    projectController.getProjectDetails();
    projectController.dashboardItems.refresh();

    setState(() {});
    // var progress = ((totalNcList.length - result.length)/totalNcList.length) * 100;
    // print("progress value $progress");
  }

  final GlobalKey<ScaffoldState> scaffoldKey = new GlobalKey<ScaffoldState>();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      drawer: drawerWidget(),
      appBar: CustomAppBar(
        showBackButton: false,
        primaryWidget: Image.asset("assets/app_logo.png", width: 115),
        rightWidget: Row(
          children: [
            // InkWell(
            //   onTap: () async {
            //     print("Sync clicked");
            //     syncController.isDataSyncLoading.value = true;
            //     await Get.put(SyncController()).pushLocalData();
            //     // await Get.put(SyncController()).pushPendingFiles();
            //     // await Get.put(SyncController()).syncAll();
            //     updateDashBoard();
            //     syncController.isDataSyncLoading.value = false;
            //     // Get.dialog(
            //     //   Scaffold(
            //     //     body: Container(
            //     //       height: Get.height,
            //     //       width: Get.width,
            //     //       color: Colors.black.withOpacity(0.3),
            //     //       child: Center(
            //     //         child: Container(
            //     //           width: Get.width,
            //     //           height: 200,
            //     //           child: Column(
            //     //             children: [
            //     //               Text("Pending Items for sync")
            //     //             ],
            //     //           ),
            //     //         ),
            //     //       ),
            //     //     ),
            //     //   )
            //     // );
            //   },
            //   child: Icon(
            //     CupertinoIcons.arrow_2_circlepath,
            //     size: 24,
            //     color: Colors.grey.shade900.withOpacity(0.7),
            //   ),
            // ),
            // hSpacer(12),
            InkWell(
              onTap: () {
                // Get.put(AuthController()).callLogout();
                if (scaffoldKey.currentState!.isDrawerOpen) {
                  scaffoldKey.currentState!.openEndDrawer();
                } else {
                  scaffoldKey.currentState!.openDrawer();
                }
              },
              child: const BackGroundContainer(
                color: Colors.white,
                borderColor: Colors.grey,
                child: Icon(Icons.person, size: 16),
              ),
            ),
            hSpacer(6),
            InkWell(
              onTap: () {
                if (scaffoldKey.currentState!.isDrawerOpen) {
                  scaffoldKey.currentState!.openEndDrawer();
                } else {
                  scaffoldKey.currentState!.openDrawer();
                }
              },
              child: Text(
                PreferenceManager().getName().length > 4
                    ? "${PreferenceManager().getName().substring(0, 4)}..."
                    : PreferenceManager().getName(),
                style: Get.theme.textTheme.titleMedium?.copyWith(
                  color: Color(0XFF253747),
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      ),
      body: RefreshIndicator(
        // triggerMode: RefreshIndicatorTriggerMode.anywhere,
        onRefresh: () async {
          print("Sync clicked");
          syncController.isDataSyncLoading.value = true;
          await Get.put(SyncController()).pushLocalData();
          // await Get.put(SyncController()).pushPendingFiles();
          // await Get.put(SyncController()).syncAll();
          updateDashBoard();
          syncController.isDataSyncLoading.value = false;
          // Get.dialog(
          //   Scaffold(
          //     body: Container(
          //       height: Get.height,
          //       width: Get.width,
          //       color: Colors.black.withOpacity(0.3),
          //       child: Center(
          //         child: Container(
          //           width: Get.width,
          //           height: 200,
          //           child: Column(
          //             children: [
          //               Text("Pending Items for sync")
          //             ],
          //           ),
          //         ),
          //       ),
          //     ),
          //   )
          // );
        },
        child: ListView(
          // child: Stack(
          children: [
          Obx(() {
            return Shimmer(
              child: ShimmerLoading(
                isLoading: syncController.isDataSyncLoading.value,
                child: (projectController.selectedProject.value != null)
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          vSpacer(16),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: TextLabelMedium(labelText: "Select Projects"),
                          ),
                          vSpacer(6),
                          InkWell(
                            onTap: () {
                              CustomNavigator.pushTo(Routes.SELECT_PROJECT);
                            },
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              child: BackGroundContainer(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                borderColor: Colors.black,
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          TextLabelSemiBold(
                                            labelText: projectController
                                                .selectedProject
                                                .value!
                                                .projectName,
                                          ),
                                          TextLabelRegular(
                                            labelText: projectController
                                                .selectedProject
                                                .value!
                                                .projectLocation,
                                            textColor: Color(0XFF9CA3AF),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(
                                      Icons.keyboard_arrow_down_outlined,
                                      size: 24,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          vSpacer(12),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0),
                            child: BackGroundContainer(
                              color: Color(0XFFF0FDF4),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 18,
                              ),
                              borderColor: Colors.grey.shade400,
                              child: Column(
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      TextLabelSemiBold(
                                        labelText: projectController
                                            .selectedProject
                                            .value!
                                            .projectName,
                                      ),
                                      TextLabelRegular(
                                        labelText: projectController
                                            .selectedProject
                                            .value!
                                            .projectLocation,
                                        textColor: Color(0XFF9CA3AF),
                                      ),
                                      vSpacer(12),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            children: [
                                              Column(
                                                children: [
                                                  TextLabelBold(
                                                    labelText:
                                                        "${projectController.dashboardItems[0].pending}",
                                                    textColor: Color(0XFFE34C23),
                                                  ),
                                                  const TextLabelRegular(
                                                    labelText: "Pending",
                                                    textColor: Color(0XFF9CA3AF),
                                                  ),
                                                ],
                                              ),
                                              hSpacer(16),
                                              Column(
                                                children: [
                                                  TextLabelBold(
                                                    labelText:
                                                        "${projectController.dashboardItems[0].total}",
                                                    textColor: Color(0XFF4B5563),
                                                  ),
                                                  const TextLabelRegular(
                                                    labelText: "Total",
                                                    textColor: Color(0XFF9CA3AF),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                          projectController
                                                      .dashboardItems[0]
                                                      .total >
                                                  0
                                              ? Column(
                                                  children: [
                                                    TextLabelBold(
                                                      labelText:
                                                          "${(((projectController.dashboardItems[0].total - projectController.dashboardItems[0].pending) / projectController.dashboardItems[0].total) * 100).toStringAsFixed(0)}%",
                                                      textColor: Color(
                                                        0XFF4B5563,
                                                      ),
                                                    ),
                                                    const TextLabelRegular(
                                                      labelText: "Complete",
                                                      textColor: Color(
                                                        0XFF9CA3AF,
                                                      ),
                                                    ),
                                                  ],
                                                )
                                              : SizedBox.shrink(),
                                        ],
                                      ),
                                    ],
                                  ),
              
                                  vSpacer(24),
                                  LinearProgressBar(
                                    filledColor: projectController
                                        .projectCompletionStatusColorCode!,
                                    filledValue:
                                        projectController
                                                .dashboardItems[0]
                                                .total >
                                            0
                                        ? (((projectController
                                                      .dashboardItems[0]
                                                      .total -
                                                  projectController
                                                      .dashboardItems[0]
                                                      .pending) /
                                              projectController
                                                  .dashboardItems[0]
                                                  .total))
                                        : 0,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          vSpacer(12),
                          ListView.builder(
                            itemCount: projectController.dashboardItems.length,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemBuilder: (context, index) {
                              // var progress = (((projectController.dashboardItems[index].offline - (projectController.dashboardItems[index].pending)/(projectController.dashboardItems[index].total)))) * 100;
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                child: InkWell(
                                  onTap: () async {
                                    if (index == 1) {
                                      isAuditCycleEnabled = await auditController
                                          .checkActiveAuditByUserId();
                                      if (isAuditCycleEnabled) {
                                        CustomNavigator.pushTo(
                                          projectController
                                              .dashboardItems[index]
                                              .routes,
                                        );
                                      } else {
                                        ShowMessages().showSnackBarGreen(
                                          "",
                                          "Audit Cycle is not enabled for you",
                                        );
                                      }
                                    } else {
                                      CustomNavigator.pushTo(
                                        projectController
                                            .dashboardItems[index]
                                            .routes,
                                      );
                                    }
                                  },
                                  child: BackGroundContainer(
                                    color: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 18,
                                    ),
                                    borderColor: Colors.grey.shade400,
                                    child: Column(
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                BackGroundContainer(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 12,
                                                        vertical: 12,
                                                      ),
                                                  color: Color(
                                                    projectController
                                                        .dashboardItems[index]
                                                        .color,
                                                  ).withOpacity(0.1),
                                                  borderColor: Colors.transparent,
                                                  child: Image(
                                                    height:
                                                        projectController
                                                                .dashboardItems[index]
                                                                .title ==
                                                            "MAT"
                                                        ? 16
                                                        : 24,
                                                    width:
                                                        projectController
                                                                .dashboardItems[index]
                                                                .title ==
                                                            "MAT"
                                                        ? 16
                                                        : 24,
                                                    image: AssetImage(
                                                      projectController
                                                          .dashboardItems[index]
                                                          .assetImage,
                                                    ),
                                                  ),
                                                ),
                                                hSpacer(16),
                                                Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    TextLabelSemiBold(
                                                      labelText: projectController
                                                          .dashboardItems[index]
                                                          .title,
                                                    ),
                                                    TextLabelRegular(
                                                      labelText: projectController
                                                          .dashboardItems[index]
                                                          .subtitle,
                                                      textAlign: TextAlign.center,
                                                      textColor: Color(
                                                        0XFF6B7280,
                                                      ),
                                                    ),
                                                    vSpacer(12),
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment.start,
                                                      children: [
                                                        InkWell(
                                                          onTap: () {
                                                            if (projectController
                                                                    .dashboardItems[index]
                                                                    .offline >
                                                                0) {
                                                              CustomNavigator.pushTo(
                                                                projectController
                                                                    .dashboardItems[index]
                                                                    .offlineRoutes,
                                                              );
                                                              Get.put(
                                                                    NcController(),
                                                                  ).selActionType =
                                                                  "Offline";
                                                            }
                                                          },
                                                          child: Column(
                                                            children: [
                                                              TextLabelBold(
                                                                labelText:
                                                                    projectController
                                                                        .dashboardItems[index]
                                                                        .offline
                                                                        .toString(),
                                                                textColor: Color(
                                                                  0XFF4B5563,
                                                                ),
                                                              ),
                                                              const TextLabelRegular(
                                                                labelText:
                                                                    "Offline",
                                                                textColor: Color(
                                                                  0XFF9CA3AF,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                        hSpacer(16),
                                                        InkWell(
                                                          onTap: () {
                                                            if (projectController
                                                                    .dashboardItems[index]
                                                                    .pending >
                                                                0) {
                                                              CustomNavigator.pushTo(
                                                                projectController
                                                                    .dashboardItems[index]
                                                                    .pendingRoutes,
                                                              );
                                                              Get.put(
                                                                    NcController(),
                                                                  ).selActionType =
                                                                  "Open";
                                                            }
                                                          },
                                                          child: Column(
                                                            children: [
                                                              TextLabelBold(
                                                                labelText:
                                                                    projectController
                                                                        .dashboardItems[index]
                                                                        .pending
                                                                        .toString(),
                                                                textColor: Color(
                                                                  0XFFE34C23,
                                                                ),
                                                              ),
                                                              const TextLabelRegular(
                                                                labelText:
                                                                    "Pending",
                                                                textColor: Color(
                                                                  0XFF9CA3AF,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                        hSpacer(16),
                                                        InkWell(
                                                          onTap: () {
                                                            if (projectController
                                                                    .dashboardItems[index]
                                                                    .total >
                                                                0) {
                                                              CustomNavigator.pushTo(
                                                                projectController
                                                                    .dashboardItems[index]
                                                                    .totalRoutes,
                                                              );
                                                              Get.put(
                                                                    NcController(),
                                                                  ).selActionType =
                                                                  "All";
                                                            }
                                                          },
                                                          child: Column(
                                                            children: [
                                                              TextLabelBold(
                                                                labelText:
                                                                    projectController
                                                                        .dashboardItems[index]
                                                                        .total
                                                                        .toString(),
                                                                textColor: Color(
                                                                  0XFF4B5563,
                                                                ),
                                                              ),
                                                              const TextLabelRegular(
                                                                labelText:
                                                                    "Total",
                                                                textColor: Color(
                                                                  0XFF9CA3AF,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                            const Icon(
                                              Icons.arrow_forward_ios_rounded,
                                              size: 18,
                                            ),
                                          ],
                                        ),
                                        vSpacer(24),
                                        LinearProgressBar(
                                          filledColor: projectController
                                              .dashboardItems[index]
                                              .progressColor,
                                          filledValue: projectController
                                              .dashboardItems[index]
                                              .progressValue
                                              .toDouble(),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      )
                    : SizedBox(
                        height: Get.height,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [Loader(), vSpacer(188)],
                        ),
                      ),
              ),
            );
          }),

          // Obx(() {
          //     return syncController.isDataSyncLoading.value?
          //     Container(
          //       height: Get.height,
          //       width: Get.width,
          //       color: Colors.black.withOpacity(0.3),
          //       child: Center(
          //         child: Container(
          //           height: Get.height*0.25,
          //           width: Get.width*0.6,
          //           margin: EdgeInsets.only(bottom: 100),
          //           decoration: BoxDecoration(
          //             color: Colors.white,
          //             borderRadius: BorderRadius.circular(10)
          //           ),
          //           child: Column(
          //             mainAxisAlignment: MainAxisAlignment.center,
          //             crossAxisAlignment: CrossAxisAlignment.center,
          //             children: [
          //               const Loader(),
          //               vSpacer(16),
          //               const TextLabelRegular(
          //                 textAlign: TextAlign.center,
          //                   labelText: "Syncing data...."

          //               )

          //             ],
          //           ),
          //         ),
          //       ),
          //     ):const SizedBox.shrink();
          //   }
          // )

            ],
          // ),
        ),
      
      ),
    );
  }

  drawerWidget() {
    return Container(
      width: Get.width * 0.7,
      color: Colors.white,
      child: Column(
        children: [
          // Top profile header
          Container(
            width: Get.width,
            color: Colors.grey.shade700,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                vSpacer(64),
                // Circular avatar with small edit icon
                const Stack(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: Colors.grey,
                      child: Icon(Icons.person, size: 32, color: Colors.white),
                    ),
                    // Positioned(
                    //   bottom: 0,
                    //   right: 0,
                    //   child: CircleAvatar(
                    //     radius: 12,
                    //     backgroundColor: Colors.deepOrange,
                    //     child: Icon(Icons.edit,
                    //         size: 14, color: Colors.white),
                    //   ),
                    // ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  PreferenceManager().getName(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                // const SizedBox(height: 4),
                // const Text(
                //   'Quality Inspector',
                //   style: TextStyle(color: Colors.white70),
                // ),
                const SizedBox(height: 4),
                Text(
                  PreferenceManager().getEmail(),
                  style: const TextStyle(color: Colors.white70),
                ),

                vSpacer(24),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Cards/tiles
          // Padding(
          //   padding: const EdgeInsets.symmetric(horizontal: 16.0),
          //   child: Column(
          //     children: [
          //       Card(
          //         shape: RoundedRectangleBorder(
          //             borderRadius: BorderRadius.circular(12)),
          //         elevation: 2,
          //         child: ListTile(
          //           leading: const Icon(Icons.work, color: Colors.deepOrange),
          //           title: const Text('Client'),
          //           subtitle: const Text('Piramal (ID : 1044)'),
          //           onTap: () {},
          //         ),
          //       ),
          //       const SizedBox(height: 12),
          //       Card(
          //         shape: RoundedRectangleBorder(
          //             borderRadius: BorderRadius.circular(12)),
          //         elevation: 2,
          //         child: ListTile(
          //           leading: const Icon(Icons.sync,
          //               color: Colors.deepOrange),
          //           title: const Text('Sync History'),
          //           subtitle: const Text('View synchronization logs'),
          //           trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          //           onTap: () {},
          //         ),
          //       ),
          //     ],
          //   ),
          // ),
          const Spacer(),

          // Logout button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Get.dialog(
                    CustomDialogWidgetV2(
                      onPrimaryTap: () {
                        CustomNavigator.pushTo(Routes.LOGOUT);
                      },
                      icon: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.red,
                        ),
                        child: const Icon(Icons.logout, color: Colors.white),
                      ),
                      title: "Logout Confirmation",
                      description:
                          "Are you sure you want to logout from your account? You'll need to login again to access the dashboard.",
                      primaryButtonText: "Yes, Logout",
                      secondaryButtonText: "Cancel",
                      onSecondaryTap: () {
                        CustomNavigator.pop();
                      },
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.deepOrange,
                  side: const BorderSide(color: Colors.deepOrange),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
              ),
            ),
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }
}
