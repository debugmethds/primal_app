import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:primal_app/Database/Controller/ActivityController.dart';
import 'package:primal_app/Database/Controller/FileInfoController.dart';
import 'package:primal_app/Database/Controller/NcController.dart';
import 'package:primal_app/Database/Controller/ProjectController.dart';
import 'package:primal_app/Database/Controller/UserController.dart';
import 'package:primal_app/Database/Dao/ActivityCategoryDao.dart';
import 'package:primal_app/Database/Dao/ActivityDao.dart';
import 'package:primal_app/Database/Dao/NcChainDao.dart';
import 'package:primal_app/Database/Dao/NcDao.dart';
import 'package:primal_app/Database/Model/ActivityCategory.dart';
import 'package:primal_app/Database/Model/Nc.dart';
import 'package:primal_app/Database/Model/NcChain.dart';
import 'package:primal_app/NC/Pages/DetailsPage.dart';
import 'package:primal_app/NC/Pages/HistoryPage.dart';
import 'package:primal_app/NC/Pages/MediaPage.dart';
import 'package:primal_app/ProjectStructure/AppTheme.dart';
import 'package:primal_app/ProjectStructure/BorderButtonV2.dart';
import 'package:primal_app/ProjectStructure/BorderButtonV2Medium.dart';
import 'package:primal_app/ProjectStructure/CustomNavigator.dart';
import 'package:primal_app/ProjectStructure/PrimaryButtonV2.dart';
import 'package:primal_app/ProjectStructure/PrimaryButtonV2Medium.dart';
import 'package:primal_app/ProjectStructure/ShowMessages.dart';
import 'package:primal_app/ProjectStructure/Spacers.dart';
import 'package:primal_app/ProjectStructure/UnderlineButtonV2.dart';
import 'package:primal_app/Utils/NcContants.dart';

import '../../Database/Dao/NcNoteDao.dart';
import '../../Database/Dao/UserDao.dart';
import '../../Database/Model/Activity.dart';
import '../../Database/Model/NcNote.dart';
import '../../Database/Model/User.dart';
import '../../ProjectStructure/BackgroundContainer.dart';
import '../../ProjectStructure/CustomAppBar.dart';
import '../../ProjectStructure/CustomDialogWidgetV2.dart';
import '../../ProjectStructure/CustomTypeAheadWidgetV2.dart';
import '../../ProjectStructure/Loader.dart';
import '../../ProjectStructure/TextFieldPrimaryV2.dart';
import '../../ProjectStructure/TextLabelPrimary.dart';
import '../../Routing/AppRoutes.dart';
import '../../Utils/PreferenceManager.dart';
import '../../Utils/ThemeConstant.dart';

class NcReviewDetailPage extends StatefulWidget {
  final ncId;
  const NcReviewDetailPage({super.key, this.ncId});
  @override
  State<NcReviewDetailPage> createState() => _NcReviewDetailPageState();
}

class _NcReviewDetailPageState extends State<NcReviewDetailPage> {
  int selectedIndex = 0;

  final List<NavigationTabsModel> checkStatusTabs = [
    NavigationTabsModel(
      name: "Details",
      isSelected:true,
    ),
    NavigationTabsModel(
      name: "Media",
      isSelected:false,
    ),
  ];

  NcController ncController = Get.put(NcController());
  UserController userController = Get.put(UserController());
  ActivityController activityController = Get.put(ActivityController());
  ProjectController projectController = Get.put(ProjectController());
  final ScrollController _scrollController = ScrollController();
  TextEditingController notesController = TextEditingController();
  TextEditingController etApprover = TextEditingController();
  bool showReOpenNcPopUp = false;

  Nc? ncItem;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async{
      await userController.getCurrentUserRole();
      ncItem = await NcDao().getBySembastId(int.parse(widget.ncId));
      print("ncItem came on nc review detail page ${ncItem!.sembastId} and checker id ${ncItem!.checkerId} assigned to ${ncItem!.assignedTo}");
      // await ncController.loadAll(projectId: projectController.selectedProject.value!.intId!);
      await ncController.selectBySembastId(int.parse(widget.ncId));
      setState(() {});
    });
  }

  deleteConfirmationPopup({ncItem}){
    Get.dialog(
        CustomDialogWidgetV2(
          onPrimaryTap: () async{
            await ncController.deleteNc(ncItem);
            // await ncController.loadAll(projectId: Get.put(ProjectController()).selectedProject.value!.intId);
            setState(() {});
            Get.back();
          },
          icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.red
              ),
              child: const Icon(
                Icons.delete,
                color: Colors.white,
              )),
          title: "Delete Confirmation",
          description: "Are you sure you want to delete this NC?",
          primaryButtonText: "Yes, Delete",
          secondaryButtonText: "Cancel",
          onSecondaryTap: (){
            CustomNavigator.pop();
          },

        )
    );

  }

  reOpenNCPopup({index,ncItem}){
    notesController.clear();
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
                      const Text("Re-Open NC",
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w400),
                      ),
                      (MediaQuery.of(context).viewInsets.bottom==0)?CustomSpacers.height16:CustomSpacers.height8,
                      Row(
                        children: [
                          const TextLabelMedium(labelText: "Assign To"),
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
                      CustomTypeAheadWidgetV2<User>(
                        itemBuilder: (context, user) {
                          return ListTile(
                            title: Text(user.userName),
                          );
                        },
                        onSelected: (user) {
                          etApprover.text = user.userName;
                          print("selected user ${user.userName}");
                          ncController.selectedUserToApprove.value = user;
                          setState(() {});
                        },
                        suggestionsCallback: (search) {
                          // filter towers by search text
                          if (search.isEmpty) {
                            return userController.approverUserList; // show all if empty
                          }
                          return userController.approverUserList
                              .where((t) => t.userName
                              .toLowerCase()
                              .contains(search.toLowerCase()))
                              .toList();
                        },
                        textEditingController: etApprover,
                        hintText: "Search",
                      ),
                      (MediaQuery.of(context).viewInsets.bottom==0)?CustomSpacers.height16:CustomSpacers.height8,
                      TextFieldPrimaryV2(
                        controller: notesController,
                        hint: "",
                        label: "Notes",
                        isMandatory: true,
                        maxLines: (MediaQuery.of(context).viewInsets.bottom==0)?4:3,

                      ),
                      CustomSpacers.height16,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Expanded(
                            child: BorderButtonV2Medium(
                              onTap: (){
                                Get.back();
                              },
                              buttonText: "Cancel",
                              // hasPrimaryOnRight: true,
                            ),
                          ),

                          CustomSpacers.width12,

                          Expanded(
                            child: PrimaryButtonV2Medium(
                              onTap: () async{
                                Nc ncModel = ncItem;
                                var imageList = await Get.put(FileInfoController()).loadFilesByNcId(ncItem!.sembastId!);
                                userController.getCurrentUserRole();
                                if (notesController.text.trim() != "" && ncController.selectedUserToApprove.value != null){
                                  ncModel.nc_status = NcConstants.NC_STATUS_REOPEN;
                                  // ncModel.assignedTo = ncModel.createdBy!;
                                  ncModel.assignedTo = ncController.selectedUserToApprove.value!.intId;
                                  ncModel.checkerName = ncController.selectedUserToApprove.value!.userName;
                                  ncModel.lastUpdatedByUserId = await PreferenceManager().getUserId();
                                  ncModel.lastUpdatedByUserName = await PreferenceManager().getName();
                                  ncModel.isSynced = false;
                                  await ncController.updateNc(ncModel);
                                  // await ncController.loadAll(projectId: Get.put(ProjectController()).selectedProject.value!.intId);

                                  var ncChainId = await NcChainDao().insert(NcChain(
                                      isSynced: false,
                                      projectId: Get.put(ProjectController()).selectedProject.value!.intId!,
                                      ncId: ncModel.sembastId!,
                                      nc_status: ncModel.nc_status!,
                                      createdById: ncModel.createdBy!,
                                      createdAt: ncModel.ncCreatedDate,
                                      assignedTo: ncController.selectedUserToApprove.value!.intId,
                                      updatedById: PreferenceManager().getUserId(),
                                      updatedAt: DateTime.now()
                                  ));
                                  await saveNCNotes(ncModel);
                                  print("nc chain id $ncChainId");
                                  CustomNavigator.pushReplace(Routes.INFORMATION_SUBMITTED);
                                  // CustomNavigator.pushReplace(Routes.HOME);
                                }else{
                                  ShowMessages().showSnackBarRed('', 'Please fill mandatory fields');
                                }
                                if(mounted) {
                                  setState(() {});
                                }
                              },
                              buttonText: "Confirm",
                            ),
                          )
                        ],
                      )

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

  rectifyNCPopup({ncItem}){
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
                      const Text("Rectify NC",
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w400),
                      ),
                      (MediaQuery.of(context).viewInsets.bottom==0)?CustomSpacers.height16:CustomSpacers.height8,
                      vSpacer(14),
                      Row(
                        children: [
                          const TextLabelMedium(labelText: "Assign To"),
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
                      CustomTypeAheadWidgetV2<User>(
                        itemBuilder: (context, user) {
                          return ListTile(
                            title: Text(user.userName),
                          );
                        },
                        onSelected: (user) {
                          etApprover.text = user.userName;
                          print("selected user ${user.userName}");
                          ncController.selectedUserToApprove.value = user;
                          setState(() {});
                        },
                        suggestionsCallback: (search) {
                          // filter towers by search text
                          if (search.isEmpty) {
                            return userController.approverUserList; // show all if empty
                          }
                          return userController.approverUserList
                              .where((t) => t.userName
                              .toLowerCase()
                              .contains(search.toLowerCase()))
                              .toList();
                        },
                        textEditingController: etApprover,
                        hintText: "Search",
                      ),
                      (MediaQuery.of(context).viewInsets.bottom==0)?CustomSpacers.height16:CustomSpacers.height8,
                      TextFieldPrimaryV2(
                        controller: notesController,
                        hint: "",
                        label: "Notes",
                        isMandatory: true,
                        maxLines: (MediaQuery.of(context).viewInsets.bottom==0)?4:3,

                      ),
                      CustomSpacers.height16,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Expanded(
                            child: BorderButtonV2Medium(
                              onTap: (){
                                Get.back();
                              },
                              buttonText: "Cancel",
                              // hasPrimaryOnRight: true,
                            ),
                          ),

                          CustomSpacers.width12,

                          Expanded(
                            child: PrimaryButtonV2Medium(
                              onTap: () async{
                                Nc ncModel = ncItem;
                                var imageList = await Get.put(FileInfoController()).loadFilesByNcId(ncItem!.sembastId!);
                                await userController.getCurrentUserRole();
                                print(imageList.length);
                                print(ncItem!.checkerId);
                                print(ncItem!.assignedTo);
                                print(ncController.selectedUserToApprove.value);
                                if (ncModel.rootCause != null && ncModel.rootCause!.isNotEmpty
                                    && ncModel.correctionDetail != null
                                    && ncModel.correctionDetail!.isNotEmpty
                                    && ncModel.actionPlan != null && ncModel.actionPlan!.isNotEmpty
                                ){
                                  if (notesController.text.trim() != "" && ncController.selectedUserToApprove.value != null){
                                    ncModel.nc_status = NcConstants.NC_STATUS_RECTIFIED;
                                    ncModel.makerId = PreferenceManager().getUserId();
                                    ncModel.assignedTo = ncController.selectedUserToApprove.value!.intId;
                                    ncModel.checkerName = ncController.selectedUserToApprove.value!.userName;
                                    ncModel.lastUpdatedByUserId = await PreferenceManager().getUserId();
                                    ncModel.lastUpdatedByUserName = await PreferenceManager().getName();
                                    ncModel.isSynced = false;
                                    await ncController.updateNc(ncModel);
                                    // await ncController.loadAll(projectId: Get.put(ProjectController()).selectedProject.value!.intId);

                                    var ncChainId = await NcChainDao().insert(NcChain(
                                        isSynced: false,
                                        projectId: Get.put(ProjectController()).selectedProject.value!.intId!,
                                        ncId: ncModel.sembastId!,
                                        createdById: ncModel.createdBy!,
                                        nc_status: ncModel.nc_status!,
                                        createdAt: ncModel.ncCreatedDate,
                                        assignedTo: ncController.selectedUserToApprove.value!.intId,
                                        updatedById: PreferenceManager().getUserId(),
                                        updatedAt: DateTime.now()
                                    ));
                                    await saveNCNotes(ncModel);
                                    print("nc chain id $ncChainId");
                                    CustomNavigator.pushReplace(Routes.INFORMATION_SUBMITTED);
                                    // CustomNavigator.pushReplace(Routes.HOME);
                                  }else{
                                    // _scrollAndHighlight();
                                    ShowMessages().showSnackBarRed('', 'Please fill mandatory fields');
                                  }
                                }else{
                                  ShowMessages().showSnackBarRed('', 'Root Cause, Correction Detail, Action Plan required');
                                }

                                if(mounted) {
                                  setState(() {});
                                }
                              },
                              buttonText: "Confirm",
                            ),
                          )
                        ],
                      )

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

  closeNCPopup({ncItem,status,title}){
    notesController.clear();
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
                      Text(title??"Close NC",
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w400),
                      ),
                      (MediaQuery.of(context).viewInsets.bottom==0)?CustomSpacers.height16:CustomSpacers.height8,
                      Row(
                        children: [
                          const TextLabelMedium(labelText: "Assign To"),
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
                      CustomTypeAheadWidgetV2<User>(
                        itemBuilder: (context, user) {
                          return ListTile(
                            title: Text(user.userName),
                          );
                        },
                        onSelected: (user) {
                          etApprover.text = user.userName;
                          print("selected user ${user.userName}");
                          ncController.selectedUserToApprove.value = user;
                          setState(() {});
                        },
                        suggestionsCallback: (search) {
                          // filter towers by search text
                          if (search.isEmpty) {
                            return userController.approverUserList; // show all if empty
                          }
                          return userController.approverUserList
                              .where((t) => t.userName
                              .toLowerCase()
                              .contains(search.toLowerCase()))
                              .toList();
                        },
                        textEditingController: etApprover,
                        hintText: "Search",
                      ),
                      (MediaQuery.of(context).viewInsets.bottom==0)?CustomSpacers.height16:CustomSpacers.height8,
                      TextFieldPrimaryV2(
                        controller: notesController,
                        hint: "",
                        label: "Notes",
                        isMandatory: true,
                        maxLines: (MediaQuery.of(context).viewInsets.bottom==0)?4:3,

                      ),
                      CustomSpacers.height16,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Expanded(
                            child: BorderButtonV2Medium(
                              onTap: (){
                                Get.back();
                              },
                              buttonText: "Cancel",
                              // hasPrimaryOnRight: true,
                            ),
                          ),

                          CustomSpacers.width12,

                          Expanded(
                            child: PrimaryButtonV2Medium(
                              onTap: () async{
                                Nc ncModel = ncItem;
                                var imageList = await Get.put(FileInfoController()).loadFilesByNcId(ncItem!.sembastId!);
                                userController.getCurrentUserRole();
                                if (notesController.text.trim() != "" && ncController.selectedUserToApprove.value != null){
                                  ncModel.nc_status = status;
                                  ncModel.checkerName = ncController.selectedUserToApprove.value!.userName;
                                  ncModel.assignedTo = ncController.selectedUserToApprove.value!.intId;
                                  ncModel.lastUpdatedByUserId = await PreferenceManager().getUserId();
                                  ncModel.lastUpdatedByUserName = await PreferenceManager().getName();
                                  if(ncController.selectedUserToApprove.value!.roleEnum == "APPROVER"){
                                    ncModel.approverId = ncController.selectedUserToApprove.value!.intId;
                                  }
                                  if(ncController.selectedUserToApprove.value!.roleEnum == "CHECKER"){
                                    ncModel.checkerId = ncController.selectedUserToApprove.value!.intId;
                                  }

                                  if(ncController.selectedUserToApprove.value!.roleEnum == "MAKER"){
                                    ncModel.makerId = ncController.selectedUserToApprove.value!.intId;
                                  }

                                  if(userController.currentUserRole.value == "CHECKER"){
                                    ncModel.checkerId = PreferenceManager().getUserId();
                                  }
                                  ncModel.isSynced = false;
                                  await ncController.updateNc(ncModel);
                                  // await ncController.loadAll(projectId: Get.put(ProjectController()).selectedProject.value!.intId);

                                  var ncChainId = await NcChainDao().insert(NcChain(
                                      isSynced: false,
                                      projectId: Get.put(ProjectController()).selectedProject.value!.intId!,
                                      ncId: ncModel.sembastId!,
                                      createdById: ncModel.createdBy!,
                                      nc_status: ncModel.nc_status!,
                                      createdAt: ncModel.ncCreatedDate,
                                      assignedTo: ncController.selectedUserToApprove.value!.intId,
                                      updatedById: PreferenceManager().getUserId(),
                                      updatedAt: DateTime.now()
                                  ));
                                  print("nc chain id $ncChainId");
                                  await saveNCNotes(ncModel);
                                  CustomNavigator.pushReplace(Routes.INFORMATION_SUBMITTED);
                                  // CustomNavigator.pushReplace(Routes.HOME);
                                }else{
                                  ShowMessages().showSnackBarRed('', 'Please fill mandatory fields');
                                }
                              },
                              buttonText: "Confirm",
                            ),
                          )
                        ],
                      )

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

  confirmNCPopup({ncItem}){
    notesController.clear();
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
                      const Text("Confirm NC",
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w400),
                      ),
                      (MediaQuery.of(context).viewInsets.bottom==0)?CustomSpacers.height16:CustomSpacers.height8,
                      Row(
                        children: [
                          const TextLabelMedium(labelText: "Assign To"),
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
                      CustomTypeAheadWidgetV2<User>(
                        itemBuilder: (context, user) {
                          return ListTile(
                            title: Text(user.userName),
                          );
                        },
                        onSelected: (user) {
                          etApprover.text = user.userName;
                          print("selected user ${user.userName}");
                          ncController.selectedUserToApprove.value = user;
                          setState(() {});
                        },
                        suggestionsCallback: (search) {
                          // filter towers by search text
                          if (search.isEmpty) {
                            return userController.approverUserList; // show all if empty
                          }
                          return userController.approverUserList
                              .where((t) => t.userName
                              .toLowerCase()
                              .contains(search.toLowerCase()))
                              .toList();
                        },
                        textEditingController: etApprover,
                        hintText: "Search",
                      ),
                      (MediaQuery.of(context).viewInsets.bottom==0)?CustomSpacers.height16:CustomSpacers.height8,
                      TextFieldPrimaryV2(
                        controller: notesController,
                        hint: "",
                        label: "Notes",
                        isMandatory: false,
                        maxLines: (MediaQuery.of(context).viewInsets.bottom==0)?4:3,

                      ),
                      CustomSpacers.height16,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Expanded(
                            child: BorderButtonV2Medium(
                              onTap: (){
                                Get.back();
                              },
                              buttonText: "Cancel",
                              // hasPrimaryOnRight: true,
                            ),
                          ),

                          CustomSpacers.width12,

                          Expanded(
                            child: PrimaryButtonV2Medium(
                              onTap: () async{
                                Nc ncModel = ncItem;
                                var imageList = await Get.put(FileInfoController()).loadFilesByNcId(ncItem!.sembastId!);
                                await userController.getCurrentUserRole();
                                if (ncController.selectedUserToApprove.value != null){
                                  ncModel.nc_status = "OPEN";
                                  if(userController.currentUserRole.value == "CHECKER"){
                                    ncModel.checkerId =  PreferenceManager().getUserId();
                                  }
                                  if(ncController.selectedUserToApprove.value!.roleEnum == "MAKER"){
                                    ncModel.makerId = ncController.selectedUserToApprove.value!.intId;
                                  }

                                  if(ncController.selectedUserToApprove.value!.roleEnum == "APPROVER"){
                                    ncModel.approverId = ncController.selectedUserToApprove.value!.intId;
                                  }
                                  print("ncModel.checkerId>>> ${ncModel.checkerId} >>>> ${ncModel.makerId}");

                                  ncModel.checkerName = ncController.selectedUserToApprove.value!.userName;
                                  ncModel.assignedTo = ncController.selectedUserToApprove.value!.intId;
                                  ncModel.lastUpdatedByUserId = await PreferenceManager().getUserId();
                                  ncModel.lastUpdatedByUserName = await PreferenceManager().getName();
                                  ncModel.isSynced = false;
                                  await ncController.updateNc(ncModel);
                                  // await ncController.loadAll(projectId: Get.put(ProjectController()).selectedProject.value!.intId);

                                  var ncChainId = await NcChainDao().insert(NcChain(
                                      isSynced: false,
                                      projectId: Get.put(ProjectController()).selectedProject.value!.intId!,
                                      ncId: ncModel.sembastId!,
                                      nc_status: ncModel.nc_status!,
                                      createdById: PreferenceManager().getUserId(),
                                      createdAt: DateTime.now(),
                                      assignedTo: ncController.selectedUserToApprove.value!.intId,
                                      updatedById: PreferenceManager().getUserId(),
                                      updatedAt: DateTime.now()
                                  ));
                                  print("nc chain id $ncChainId");
                                  await saveNCNotes(ncModel);
                                  if(ncModel.audit_id != null && ncModel.audit_id != 0){
                                    CustomNavigator.pop();
                                    CustomNavigator.pop();
                                    CustomNavigator.pop(result: "NC");
                                  }else{
                                    CustomNavigator.pushReplace(Routes.INFORMATION_SUBMITTED);
                                  }
                                  // CustomNavigator.pushReplace(Routes.HOME);
                                }else{
                                  // _scrollAndHighlight();
                                  ShowMessages().showSnackBarRed('', 'Please fill mandatory fields');
                                }
                              },
                              buttonText: "Confirm",
                            ),
                          )
                        ],
                      )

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

  confirmApproverNCPopup({ncItem}){
    notesController.clear();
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
                      const Text("Confirm NC",
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w400),
                      ),
                      (MediaQuery.of(context).viewInsets.bottom==0)?CustomSpacers.height16:CustomSpacers.height8,
                      Row(
                        children: [
                          const TextLabelMedium(labelText: "Assign To"),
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
                      CustomTypeAheadWidgetV2<User>(
                        itemBuilder: (context, user) {
                          return ListTile(
                            title: Text(user.userName),
                          );
                        },
                        onSelected: (user) {
                          etApprover.text = user.userName;
                          print("selected user ${user.userName}");
                          ncController.selectedUserToApprove.value = user;
                          setState(() {});
                        },
                        suggestionsCallback: (search) {
                          // filter towers by search text
                          if (search.isEmpty) {
                            return userController.approverUserList; // show all if empty
                          }
                          return userController.approverUserList
                              .where((t) => t.userName
                              .toLowerCase()
                              .contains(search.toLowerCase()))
                              .toList();
                        },
                        textEditingController: etApprover,
                        hintText: "Search",
                      ),
                      (MediaQuery.of(context).viewInsets.bottom==0)?CustomSpacers.height16:CustomSpacers.height8,
                      TextFieldPrimaryV2(
                        controller: notesController,
                        hint: "",
                        label: "Notes",
                        isMandatory: false,
                        maxLines: (MediaQuery.of(context).viewInsets.bottom==0)?4:3,

                      ),
                      CustomSpacers.height16,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Expanded(
                            child: BorderButtonV2Medium(
                              onTap: (){
                                Get.back();
                              },
                              buttonText: "Cancel",
                              // hasPrimaryOnRight: true,
                            ),
                          ),

                          CustomSpacers.width12,

                          Expanded(
                            child: PrimaryButtonV2Medium(
                              onTap: () async{
                                Nc ncModel = ncItem;
                                var imageList = await Get.put(FileInfoController()).loadFilesByNcId(ncItem!.sembastId!);
                                await userController.getCurrentUserRole();
                                if (imageList.isNotEmpty  && ncController.selectedUserToApprove.value != null){
                                  ncModel.nc_status = NcConstants.NC_STATUS_APPROVER_OPEN;
                                  if(ncController.selectedUserToApprove.value!.roleEnum == "CHECKER"){
                                    ncModel.checkerId = ncController.selectedUserToApprove.value!.intId;
                                  }
                                  ncModel.checkerName = ncController.selectedUserToApprove.value!.userName;
                                  ncModel.assignedTo = ncController.selectedUserToApprove.value!.intId;
                                  ncModel.lastUpdatedByUserId = await PreferenceManager().getUserId();
                                  ncModel.lastUpdatedByUserName = await PreferenceManager().getName();
                                  ncModel.isSynced = false;
                                  await ncController.updateNc(ncModel);
                                  // await ncController.loadAll(projectId: Get.put(ProjectController()).selectedProject.value!.intId);

                                  var ncChainId = await NcChainDao().insert(NcChain(
                                      isSynced: false,
                                      projectId: Get.put(ProjectController()).selectedProject.value!.intId!,
                                      ncId: ncModel.sembastId!,
                                      createdById: PreferenceManager().getUserId(),
                                      createdAt: DateTime.now(),
                                      nc_status: ncModel.nc_status!,
                                      assignedTo: ncController.selectedUserToApprove.value!.intId,
                                      updatedById: PreferenceManager().getUserId(),
                                      updatedAt: DateTime.now()
                                  ));
                                  print("nc chain id $ncChainId");
                                  await saveNCNotes(ncModel);
                                  CustomNavigator.pushReplace(Routes.INFORMATION_SUBMITTED);
                                  // CustomNavigator.pushReplace(Routes.HOME);
                                }else{
                                  // _scrollAndHighlight();
                                  ShowMessages().showSnackBarRed('', 'Please fill mandatory fields');
                                }
                              },
                              buttonText: "Confirm",
                            ),
                          )
                        ],
                      )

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

  // confirmCloseNCPopup({ncItem}){
  //   notesController.clear();
  //   Get.dialog(
  //     StatefulBuilder(
  //         builder: (context, setState) {
  //           return AlertDialog(
  //             insetPadding: const EdgeInsets.all(16),
  //             contentPadding: const EdgeInsets.all(16),
  //             content: SizedBox(
  //               width: Get.width * 0.9,
  //               child: SingleChildScrollView(
  //                 child: Column(
  //                   mainAxisSize: MainAxisSize.min,
  //                   crossAxisAlignment: CrossAxisAlignment.center,
  //                   children: [
  //                     const Text("Confirm NC",
  //                       style: TextStyle(fontSize: 24, fontWeight: FontWeight.w400),
  //                     ),
  //                     (MediaQuery.of(context).viewInsets.bottom==0)?CustomSpacers.height16:CustomSpacers.height8,
  //                     Row(
  //                       children: [
  //                         const TextLabelMedium(labelText: "Assign To"),
  //                         Text(
  //                           '*',
  //                           style: AppTheme.textThemeV2.titleMedium!.copyWith(
  //                               fontSize: 13,
  //                               color: ThemeConstant.ERROR_WARNING,
  //                               fontWeight: FontWeight.w600),
  //                         )
  //                       ],
  //                     ),
  //                     vSpacer(8),
  //                     CustomTypeAheadWidgetV2<User>(
  //                       itemBuilder: (context, user) {
  //                         return ListTile(
  //                           title: Text(user.userName),
  //                         );
  //                       },
  //                       onSelected: (user) {
  //                         etApprover.text = user.userName;
  //                         print("selected user ${user.userName}");
  //                         ncController.selectedUserToApprove.value = user;
  //                         setState(() {});
  //                       },
  //                       suggestionsCallback: (search) {
  //                         // filter towers by search text
  //                         if (search.isEmpty) {
  //                           return userController.approverUserList; // show all if empty
  //                         }
  //                         return userController.approverUserList
  //                             .where((t) => t.userName
  //                             .toLowerCase()
  //                             .contains(search.toLowerCase()))
  //                             .toList();
  //                       },
  //                       textEditingController: etApprover,
  //                       hintText: "Search",
  //                     ),
  //                     (MediaQuery.of(context).viewInsets.bottom==0)?CustomSpacers.height16:CustomSpacers.height8,
  //                     TextFieldPrimaryV2(
  //                       controller: notesController,
  //                       hint: "",
  //                       label: "Notes",
  //                       isMandatory: false,
  //                       maxLines: (MediaQuery.of(context).viewInsets.bottom==0)?4:3,
  //
  //                     ),
  //                     CustomSpacers.height16,
  //                     Row(
  //                       mainAxisAlignment: MainAxisAlignment.end,
  //                       children: [
  //                         Expanded(
  //                           child: BorderButtonV2Medium(
  //                             onTap: (){
  //                               Get.back();
  //                             },
  //                             buttonText: "Cancel",
  //                             // hasPrimaryOnRight: true,
  //                           ),
  //                         ),
  //
  //                         CustomSpacers.width12,
  //
  //                         Expanded(
  //                           child: PrimaryButtonV2Medium(
  //                             onTap: () async{
  //                               Nc ncModel = ncItem;
  //                               var imageList = await Get.put(FileInfoController()).loadFilesByNcId(ncItem!.sembastId!);
  //                               userController.getCurrentUserRole();
  //                               if (ncController.selectedUserToApprove.value != null){
  //                                 if (ncModel.nc_status == NcConstants.NC_STATUS_DUPLICATE_CLOSED){
  //                                   ncModel.nc_status = NcConstants.NC_STATUS_DUPLICATE_APPROVED;
  //                                 }else if (ncModel.nc_status == NcConstants.NC_STATUS_IMCOMPLETE_CLOSED){
  //                                   ncModel.nc_status = NcConstants.NC_STATUS_IMCOMPLETE_APPROVED;
  //                                 }else {
  //                                   ncModel.nc_status = NcConstants.NC_STATUS_CONFIIRM_CLOSED;
  //                                 }
  //                                 if(userController.currentUserRole.value == "CHECKER"){
  //                                   ncModel.checkerId =  PreferenceManager().getUserId();
  //                                 }
  //                                 if(ncController.selectedUserToApprove.value!.roleEnum == "MAKER"){
  //                                   ncModel.makerId = ncController.selectedUserToApprove.value!.intId;
  //                                 }
  //                                 print("ncModel.checkerId>>> ${ncModel.checkerId} >>>> ${ncModel.makerId}");
  //
  //                                 ncModel.checkerName = ncController.selectedUserToApprove.value!.userName;
  //                                 ncModel.assignedTo = ncController.selectedUserToApprove.value!.intId;
  //                                 ncModel.lastUpdatedByUserId = await PreferenceManager().getUserId();
  //                                 ncModel.lastUpdatedByUserName = await PreferenceManager().getName();
  //                                 ncModel.isSynced = false;
  //                                 await ncController.updateNc(ncModel);
  //                                 // await ncController.loadAll(projectId: Get.put(ProjectController()).selectedProject.value!.intId);
  //
  //                                 var ncChainId = await NcChainDao().insert(NcChain(
  //                                     isSynced: false,
  //                                     projectId: Get.put(ProjectController()).selectedProject.value!.intId!,
  //                                     ncId: ncModel.sembastId!,
  //                                     createdById: ncModel.createdBy!,
  //                                     nc_status: ncModel.nc_status!,
  //                                     createdAt: ncModel.ncCreatedDate,
  //                                     assignedTo: ncController.selectedUserToApprove.value!.intId,
  //                                     updatedById: PreferenceManager().getUserId(),
  //                                     updatedAt: DateTime.now()
  //                                 ));
  //                                 print("nc chain id $ncChainId");
  //                                 await saveNCNotes(ncModel);
  //                                 CustomNavigator.pushReplace(Routes.INFORMATION_SUBMITTED);
  //                                 // CustomNavigator.pushReplace(Routes.HOME);
  //                               }else{
  //                                 ShowMessages().showSnackBarRed('', 'Image and Details are required');
  //                               }
  //                             },
  //                             buttonText: "Confirm",
  //                           ),
  //                         )
  //                       ],
  //                     )
  //
  //                   ],
  //                 ),
  //               ),
  //             ),
  //           );
  //         }
  //     ),
  //     barrierDismissible: false,
  //   );
  //
  // }
  confirmCloseNCPopup({index,ncItem}){
    notesController.clear();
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
                      const Text("Confirm NC",
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w400),
                      ),
                      // (MediaQuery.of(context).viewInsets.bottom==0)?CustomSpacers.height16:CustomSpacers.height8,
                      // Row(
                      //   children: [
                      //     const TextLabelMedium(labelText: "Assign To"),
                      //     Text(
                      //       '*',
                      //       style: AppTheme.textThemeV2.titleMedium!.copyWith(
                      //           fontSize: 13,
                      //           color: ThemeConstant.ERROR_WARNING,
                      //           fontWeight: FontWeight.w600),
                      //     )
                      //   ],
                      // ),
                      // vSpacer(8),
                      // CustomTypeAheadWidgetV2<User>(
                      //   itemBuilder: (context, user) {
                      //     return ListTile(
                      //       title: Text(user.userName),
                      //     );
                      //   },
                      //   onSelected: (user) {
                      //     etApprover.text = user.userName;
                      //     print("selected user ${user.userName}");
                      //     ncController.selectedUserToApprove.value = user;
                      //     setState(() {});
                      //   },
                      //   suggestionsCallback: (search) {
                      //     // filter towers by search text
                      //     if (search.isEmpty) {
                      //       return userController.approverUserList; // show all if empty
                      //     }
                      //     return userController.approverUserList
                      //         .where((t) => t.userName
                      //         .toLowerCase()
                      //         .contains(search.toLowerCase()))
                      //         .toList();
                      //   },
                      //   textEditingController: etApprover,
                      //   hintText: "Search",
                      // ),
                      // (MediaQuery.of(context).viewInsets.bottom==0)?CustomSpacers.height16:CustomSpacers.height8,
                      CustomSpacers.height16,
                      TextFieldPrimaryV2(
                        controller: notesController,
                        hint: "",
                        label: "Notes",
                        isMandatory: true,
                        maxLines: (MediaQuery.of(context).viewInsets.bottom==0)?4:3,

                      ),
                      CustomSpacers.height16,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Expanded(
                            child: BorderButtonV2Medium(
                              onTap: (){
                                Get.back();
                              },
                              buttonText: "Cancel",
                              // hasPrimaryOnRight: true,
                            ),
                          ),

                          CustomSpacers.width12,

                          Expanded(
                            child: PrimaryButtonV2Medium(
                              onTap: () async{
                                Nc ncModel = ncItem;
                                userController.getCurrentUserRole();
                                if (notesController.text.trim() != ""){
                                  ncModel.nc_status = NcConstants.NC_STATUS_CONFIIRM_CLOSED;
                                  ncModel.isSynced = false;
                                  await ncController.updateNc(ncModel);
                                  await ncController.loadAll(projectId: Get.put(ProjectController()).selectedProject.value!.intId);

                                  var ncChainId = await NcChainDao().insert(NcChain(
                                      isSynced: false,
                                      projectId: Get.put(ProjectController()).selectedProject.value!.intId!,
                                      ncId: ncModel.sembastId!,
                                      nc_status: ncModel.nc_status!,
                                      createdById: ncModel.createdBy!,
                                      createdAt: ncModel.ncCreatedDate,
                                      assignedTo: ncModel.assignedTo,
                                      updatedById: PreferenceManager().getUserId(),
                                      updatedAt: DateTime.now()
                                  ));
                                  print("nc chain id $ncChainId");
                                  await saveNCNotes(ncModel);
                                  CustomNavigator.pushReplace(Routes.INFORMATION_SUBMITTED);
                                  // CustomNavigator.pushReplace(Routes.HOME);
                                }
                                else{
                                  ShowMessages().showSnackBarRed('', 'Please fill mandatory fields');
                                }
                              },
                              buttonText: "Confirm",
                            ),
                          )
                        ],
                      )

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
  saveNCPopup({index,ncItem}) {
    notesController.clear();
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
                      const Text("Save NC",
                        style: TextStyle(
                            fontSize: 24, fontWeight: FontWeight.w400),
                      ),
                      (MediaQuery
                          .of(context)
                          .viewInsets
                          .bottom == 0) ? CustomSpacers.height16 : CustomSpacers
                          .height8,
                      Row(
                        children: [
                          const TextLabelMedium(labelText: "Assign To"),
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
                      CustomTypeAheadWidgetV2<User>(
                        itemBuilder: (context, user) {
                          return ListTile(
                            title: Text(user.userName),
                          );
                        },
                        onSelected: (user) {
                          etApprover.text = user.userName;
                          print("selected user ${user.userName}");
                          ncController.selectedUserToApprove.value = user;
                          setState(() {});
                        },
                        suggestionsCallback: (search) {
                          // filter towers by search text
                          if (search.isEmpty) {
                            return userController
                                .approverUserList; // show all if empty
                          }
                          return userController.approverUserList
                              .where((t) =>
                              t.userName
                                  .toLowerCase()
                                  .contains(search.toLowerCase()))
                              .toList();
                        },
                        textEditingController: etApprover,
                        hintText: "Search",
                      ),
                      (MediaQuery
                          .of(context)
                          .viewInsets
                          .bottom == 0) ? CustomSpacers.height16 : CustomSpacers
                          .height8,
                      TextFieldPrimaryV2(
                        controller: notesController,
                        hint: "",
                        label: "Notes",
                        isMandatory: false,
                        maxLines: (MediaQuery
                            .of(context)
                            .viewInsets
                            .bottom == 0) ? 4 : 3,

                      ),
                      CustomSpacers.height16,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Expanded(
                            child: BorderButtonV2Medium(
                              onTap: () {
                                Get.back();
                              },
                              buttonText: "Cancel",
                              // hasPrimaryOnRight: true,
                            ),
                          ),

                          CustomSpacers.width12,

                          Expanded(
                            child: PrimaryButtonV2Medium(
                              onTap: () async {
                                Nc ncModel = ncItem;
                                // var imageList = await Get.put(FileInfoController()).loadFilesByNcId(ncItem.sembastId!);
                                userController.getCurrentUserRole();
                                // if (imageList.isNotEmpty && ncItem.checkerId != null && ncItem.assignedTo != null && ncController.selectedUserToApprove.value != null){
                                if (ncController.selectedUserToApprove.value != null) {
                                  ncModel.nc_status = NcConstants.NC_STATUS_APPROVER_OPEN;
                                  if(userController.currentUserRole.value == "CHECKER"){
                                    ncModel.checkerId =  PreferenceManager().getUserId();
                                  }
                                  if(userController.currentUserRole.value == "APPROVER"){
                                    ncModel.approverId =  PreferenceManager().getUserId();
                                  }
                                  if(ncController.selectedUserToApprove.value!.roleEnum == "MAKER"){
                                    ncModel.makerId = ncController.selectedUserToApprove.value!.intId;
                                  }

                                  if(ncController.selectedUserToApprove.value!.roleEnum == "CHECKER"){
                                    ncModel.checkerId = ncController.selectedUserToApprove.value!.intId;
                                  }
                                  print("ncModel.checkerId>>> ${ncModel.checkerId} >>>> ${ncModel.makerId}");

                                  ncModel.checkerName = ncController.selectedUserToApprove.value!.userName;
                                  ncModel.assignedTo = ncController.selectedUserToApprove.value!.intId;
                                  ncModel.lastUpdatedByUserId = await PreferenceManager().getUserId();
                                  ncModel.lastUpdatedByUserName = await PreferenceManager().getName();
                                  ncModel.isSynced = false;
                                  await ncController.updateNc(ncModel);
                                  await ncController.loadAll(projectId: Get.put(ProjectController()).selectedProject.value!.intId);

                                  var ncChainId = await NcChainDao().insert(
                                      NcChain(
                                          isSynced: false,projectId: Get.put(ProjectController()).selectedProject.value!.intId!,
                                          ncId: ncModel.sembastId!,
                                          nc_status: ncModel.nc_status!,
                                          createdById: ncModel.createdBy!,
                                          createdAt: ncModel.ncCreatedDate,
                                          assignedTo: ncController.selectedUserToApprove.value!.intId,
                                          updatedById: PreferenceManager().getUserId(),
                                          updatedAt: DateTime.now()
                                      ));
                                  print("nc chain id $ncChainId");
                                  if (notesController.text.trim().isNotEmpty) {
                                    await saveNCNotes(ncModel);
                                  }
                                  CustomNavigator.pushReplace(Routes.INFORMATION_SUBMITTED);
                                  // CustomNavigator.pushReplace(Routes.HOME);
                                } else {
                                  ShowMessages().showSnackBarRed('', 'Please fill mandatory fields');
                                }
                              },
                              buttonText: "Confirm",
                            ),
                          )
                        ],
                      )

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

  Future<void> saveNCNotes(Nc ncModel) async {
    if (notesController.text.trim().isNotEmpty){
      var noteId = await NcNoteDao().insert(NcNote(isSynced: false, ncId: ncModel.sembastId!, noteText: notesController.text.trim(), createdAt: DateTime.now(), createdBy: PreferenceManager().getUserId()));
      print("note inserted with id $noteId");
    }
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
      appBar:  const CustomAppBar(
        title: "Back To Dashboard",
        showBackButton: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ncItem != null ? Column(
            children: [
              InkWell(
                onTap: (){
                  selectedIndex = 0;
                  checkStatusTabs[0].isSelected = true;
                  checkStatusTabs[1].isSelected = false;

                  if(ncItem!.isSelectedNc!){
                    ncItem!.isSelectedNc = false;
                  }else {
                    ncController.ncList.forEach((element) => element.isSelectedNc = false,);
                    ncItem!.isSelectedNc = true;
                  }
                  setState(() {});
                },
                child: Container(
                  padding: EdgeInsets.only(top: 12, bottom: 8, left: 16, right: 16),
                  margin: EdgeInsets.symmetric(vertical: 4),
                  decoration: BoxDecoration(
                    // color: Colors.grey.shade700,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          // color: ncItem!.isSelectedNc! ? ThemeConstant.COLOR_ENABLED : Colors.grey.shade400,
                          width: 1
                      )
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                                color: Colors.black,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                    color:Colors.grey.shade700,
                                    width: 1
                                )
                            ),
                            child: Text("ID: ${ncItem!.intId??ncItem!.sembastId}", style: TextStyle(color: Colors.white, fontSize: 12)),
                          ),
                          Column(
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.green,
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                    child: Text("${NcConstants.getStatusName(ncItem!.nc_status!)}" ?? "--", style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                        fontSize: 12,
                                        color: Colors.white
                                    ),),
                                  ),
                                  SizedBox(width: 8),
                                  userController.currentUserRole.value == "MAKER"?
                                  (ncItem!.nc_status == NcConstants.NC_STATUS_RECTIFIED || ncItem!.nc_status == NcConstants.NC_STATUS_CLOSED ) && userController.currentUserRole.value == "MAKER" ? SizedBox.shrink() : ncItem!.nc_status != NcConstants.NC_STATUS_CONFIIRM_CLOSED ? GestureDetector(
                                    onTap: () async{
                                      final result = await CustomNavigator.pushTo("${Routes.ADD_NC_DETAILS}?ncId=${ncItem!.sembastId}&indexOfNc=${ncController.ncList.indexOf(ncItem!)}");
                                      if(result){
                                        await userController.getCurrentUserRole();
                                        ncItem = await NcDao().getBySembastId(int.parse(widget.ncId));
                                        print("ncItem came after Add detail ${ncItem!.sembastId}");
                                        // await ncController.loadAll(projectId: projectController.selectedProject.value!.intId!);
                                        await ncController.selectBySembastId(int.parse(widget.ncId));
                                        setState(() {});
                                      }
                                    },
                                    child: Container(
                                      height: 40,
                                      padding: EdgeInsets.only(left: 22, right: 22),
                                      decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(25),
                                          border: Border.all(color: ThemeConstant.COLOR_ENABLED.withOpacity(0.7))
                                      ),
                                      child: Center(
                                        child: Text("Add Detail",
                                          style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ) : SizedBox.shrink(): SizedBox.shrink()
                                ],
                              ),

                              // ncItem!.isSynced == false ? Column(
                              //   children: [
                              //     CustomSpacers.height4,
                              //
                              //     Padding(
                              //       padding: const EdgeInsets.only(right: 8.0),
                              //       child: Text("Offline",
                              //         style: AppTheme.textThemeV2.titleMedium!.copyWith(
                              //             fontSize: 12,
                              //             fontWeight: FontWeight.w600,
                              //             color: Colors.grey
                              //
                              //         ),
                              //       ),
                              //     )
                              //   ],
                              // ) : SizedBox.shrink()
                            ],
                          )
                        ],
                      ),
                      SizedBox(height: 12),
                      FutureBuilder<Activity?>(
                        future: ActivityDao().getByServerId(ncItem!.activityId), // only one !
                        builder: (BuildContext context, AsyncSnapshot<Activity?> snapshot) {
                          return snapshot.hasData ? Text(snapshot.data!.activityName,
                            style: AppTheme.textThemeV2.titleMedium!.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ) : SizedBox.shrink();
                        },
                      ),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          FutureBuilder<ActivityCategory?>(
                            future: ActivityCategoryDao().getByServerId(ncItem!.activityCategoryId), // only one !
                            builder: (BuildContext context, AsyncSnapshot<ActivityCategory?> snapshot) {
                              return snapshot.hasData ? Text(snapshot.data!.activityCategoryName,
                                style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,

                                ),
                              ) : SizedBox.shrink();
                            },
                          ),
                        ],
                      ),
                      // SizedBox(height: 6),

                      const SizedBox(height: 8),

                      // if(ncItem!.isSelectedNc!)...[
                        // tabs
                        Container(
                          // height: BasicFunctions.getResponsiveHt(46),
                          margin: EdgeInsets.only(top: 20),
                          alignment: Alignment.centerLeft,
                          child: DecoratedBox(
                              decoration:  BoxDecoration(
                                  border: Border(bottom: BorderSide(color: ThemeConstant.COLOR_BORDER)),
                                  borderRadius: BorderRadius.circular(10)
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: checkStatusTabs.map((e) =>
                                    Expanded(
                                      child: InkWell(
                                        onTap: () {
                                          checkStatusTabs.forEach((element) => element.isSelected=false);
                                          e.isSelected = true;
                                          selectedIndex = checkStatusTabs.indexOf(e);
                                          setState(() {});
                                        },
                                        child: Container(
                                          padding: EdgeInsets.only(
                                              left: Get.textScaleFactor>1?10: 20,
                                              right: Get.textScaleFactor>1?10:20,
                                              bottom: 6,top: 6
                                          ),
                                          decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(10),
                                              color: e.isSelected
                                                  ? const Color(0XFFFEE2E2)
                                                  : Colors.transparent,
                                              border: Border(
                                                bottom: BorderSide(
                                                    color: e.isSelected
                                                        ? ThemeConstant.COLOR_ENABLED
                                                        : Colors.transparent,
                                                    width: 2
                                                ),

                                              )
                                          ),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                e.name,
                                                style: AppTheme.textThemeV2.titleSmall?.copyWith(
                                                  color: e.isSelected
                                                      ? ThemeConstant.COLOR_ENABLED
                                                      : ThemeConstant.COLOR_TEXT_BODY,
                                                  fontWeight: e.isSelected?FontWeight.w600:FontWeight.w500,
                                                  fontSize: 14,
                                                ),

                                              ),


                                            ],
                                          ),
                                        ),
                                      ),
                                    )).toList(),
                              )
                          ),
                        ),

                        const SizedBox(height: 20),


                        // selected tab layout
                        selectedIndex == 0 ? DetailsPage(
                          selIndex: ncController.ncList.indexOf(ncItem!),
                          ncId: ncItem!.sembastId,
                        ) : MediaPage(
                          key: ValueKey(DateTime.now().millisecondsSinceEpoch),
                          ncId: ncItem!.sembastId!,
                          mediaUpdated: (){
                            print("Media updated called");

                            setState(() {});

                          },
                        ),

                        // confirm button
                        ncItem!.nc_status == NcConstants.NC_STATUS_NEW ? Container(
                          padding: const EdgeInsets.only(top: 12,bottom: 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: checkToShowDeleteAction(ncItem!) ? BorderButtonV2Medium(
                                  onTap: () {
                                    deleteConfirmationPopup(ncItem: ncItem);
                                  },
                                  buttonText: "Delete",
                                ) : Container(),
                              ),
                              hSpacer(18),
                              Expanded(
                                child: checkToShowConfirmAction(ncItem!) ?
                                PrimaryButtonV2Medium(
                                  onTap: () async{
                                    if (ncItem!.audit_id != null && ncItem!.audit_id != 0){
                                      await userController.getUsersToApprove(ncStatus: ncItem!.nc_status,ctaEnum: 'ASSIGN');
                                      if(userController.currentUserRole.value == "APPROVER"){
                                        confirmApproverNCPopup(ncItem: ncItem);
                                      }else{
                                        confirmNCPopup(ncItem: ncItem);
                                      }
                                    }else{
                                      var imageList = await Get.put(FileInfoController()).loadFilesByNcId(ncItem!.sembastId!);
                                      if(imageList.isNotEmpty){
                                        await userController.getUsersToApprove(ncStatus: ncItem!.nc_status,ctaEnum: 'ASSIGN');
                                        if(userController.currentUserRole.value == "APPROVER"){
                                          confirmApproverNCPopup(ncItem: ncItem);
                                        }else{
                                          confirmNCPopup(ncItem: ncItem);
                                        }
                                      }else{
                                        ShowMessages().showSnackBarGreen("", "Please upload a image");
                                      }
                                    }


                                  },
                                  buttonText: "Assign",
                                ) : Container(),
                              )
                            ],
                          ),
                        ) : SizedBox.shrink(),
                      (ncItem!.nc_status == NcConstants.NC_STATUS_OPEN || ncItem!.nc_status == NcConstants.NC_STATUS_REOPEN) && userController.currentUserRole.value == "MAKER" ? Container(
                        padding: const EdgeInsets.only(top: 12,bottom: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Container(),
                            ),
                            hSpacer(18),
                            Expanded(
                              child: checkToShowConfirmAction(ncItem!) ?
                              PrimaryButtonV2Medium(
                                onTap: () async{
                                  if(ncItem!.rootCause != null &&
                                      ncItem!.actionPlan != null &&
                                      ncItem!.correctionDetail != null &&
                                      ncItem!.rootCause != "" &&
                                      ncItem!.actionPlan != "" &&
                                      ncItem!.correctionDetail != "") {
                                    var imageList = await Get.put(FileInfoController()).loadFilesByNcId(ncItem!.sembastId!);
                                    if(imageList.isNotEmpty){
                                      await userController.getUsersToApprove(ncStatus: ncItem!.nc_status,ctaEnum: 'RECTIFY');
                                      print("checker id in nc ${ncItem!.checkerId}");
                                      print("ncItem!.checkerId>>> ${ncItem!.checkerId}");
                                      if(ncItem!.checkerId != null){
                                        User? selUser = await UserDao().getBySembastId(ncItem!.checkerId!);
                                        print("ncItem!.selUser>>> ${selUser!.userName}");
                                        if(selUser != null){
                                          etApprover.text = selUser.userName;
                                          ncController.selectedUserToApprove.value = selUser;
                                        }
                                      }
                                      rectifyNCPopup(ncItem: ncItem);
                                    }else{
                                      ShowMessages().showSnackBarGreen("", "Please upload a image");
                                    }

                                  }else{
                                    ShowMessages().showSnackBarGreen("", "Please add details");
                                  }
                                },
                                buttonText: "Rectify",
                              ) : Container(),
                            )
                          ],
                        ),
                      ) : SizedBox.shrink(),

                      (ncItem!.nc_status == NcConstants.NC_STATUS_REOPEN) && userController.currentUserRole.value == "CHECKER" && ncItem!.assignedTo == PreferenceManager().getUserId()? Container(
                        padding: const EdgeInsets.only(top: 12,bottom: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: BorderButtonV2Medium(onTap: () async{
                                await userController.getUsersToApprove(ncStatus: ncItem!.nc_status,ctaEnum: 'CLOSE');
                                closeNCPopup(ncItem: ncItem,status: NcConstants.NC_STATUS_CLOSED);
                              }, buttonText: 'Close'),
                            ),
                            hSpacer(18),
                            Expanded(
                              child: checkToShowConfirmAction(ncItem!) ?
                              PrimaryButtonV2Medium(
                                onTap: () async{

                                  await userController.getUsersToApprove(ncStatus: ncItem!.nc_status,ctaEnum: 'ASSIGN');
                                  reOpenNCPopup(ncItem: ncItem);
                                },
                                buttonText: "Assign",
                              ) : Container(),
                            )
                          ],
                        ),
                      ) : SizedBox.shrink(),

                      ncItem!.nc_status == NcConstants.NC_STATUS_RECTIFIED  && userController.currentUserRole.value == "CHECKER" ? Container(
                        padding: const EdgeInsets.only(top: 12,bottom: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: checkToShowDeleteAction(ncItem!) ? BorderButtonV2Medium(
                                onTap: () async{
                                  var imageList = await Get.put(FileInfoController()).loadFilesByNcId(ncItem!.sembastId!);
                                  if(imageList.isNotEmpty){
                                    await userController.getUsersToApprove(ncStatus: ncItem!.nc_status,ctaEnum: 'REOPEN');
                                    if(ncItem!.makerId != null){
                                      User? selUser = await UserDao().getBySembastId(ncItem!.makerId!);
                                      if(selUser != null){
                                        etApprover.text = selUser.userName;
                                        ncController.selectedUserToApprove.value = selUser;
                                      }
                                    }
                                    reOpenNCPopup(ncItem: ncItem);
                                  }else{
                                    ShowMessages().showSnackBarGreen("", "Please upload a image");
                                  }


                                },
                                buttonText: "Re-Open",
                              ) : Container(),
                            ),
                            hSpacer(18),
                            Expanded(
                              child: checkToShowConfirmAction(ncItem!) ? PrimaryButtonV2Medium(
                                onTap: () async{
                                  var imageList = await Get.put(FileInfoController()).loadFilesByNcId(ncItem!.sembastId!);
                                  if(imageList.isNotEmpty){
                                    await userController.getUsersToApprove(ncStatus: ncItem!.nc_status, ctaEnum: 'CLOSE');
                                    etApprover.text = "";
                                    ncController.selectedUserToApprove.value = null;
                                    closeNCPopup(ncItem: ncItem,status: NcConstants.NC_STATUS_CLOSED);
                                  }else{
                                    ShowMessages().showSnackBarGreen("", "Please upload a image");
                                  }


                                },
                                buttonText: "Close",
                              ) : Container(),
                            )
                          ],
                        ),
                      ) : SizedBox.shrink(),

                      ncItem!.nc_status == NcConstants.NC_STATUS_CLOSED  && userController.currentUserRole.value == "APPROVER" ? Container(
                        padding: const EdgeInsets.only(top: 12,bottom: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: checkToShowDeleteAction(ncItem!) ? BorderButtonV2Medium(
                                onTap: () async{
                                  var imageList = await Get.put(FileInfoController()).loadFilesByNcId(ncItem!.sembastId!);
                                  if(imageList.isNotEmpty){
                                    await userController.getUsersToApprove(ncStatus: ncItem!.nc_status,ctaEnum: 'REOPEN');
                                    reOpenNCPopup(ncItem: ncItem!);
                                  }else{
                                    ShowMessages().showSnackBarGreen("", "Please upload a image");
                                  }

                                },
                                buttonText: "Re-Open",
                              ) : Container(),
                            ),
                            hSpacer(18),
                            Expanded(
                              child: checkToShowConfirmAction(ncItem!) ? PrimaryButtonV2Medium(
                                onTap: () async{
                                  Nc ncModel = ncItem!;
                                  var imageList = await Get.put(FileInfoController()).loadFilesByNcId(ncItem!.sembastId!);
                                  if(imageList.isNotEmpty){
                                    userController.getCurrentUserRole();
                                    confirmCloseNCPopup(
                                        ncItem: ncItem,
                                    );
                                    // if (ncItem!.assignedTo != null){
                                    //   ncModel.nc_status = NcConstants.NC_STATUS_CONFIIRM_CLOSED;
                                    //   ncModel.isSynced = false;
                                    //   await ncController.updateNc(ncModel);
                                    //   await ncController.loadAll(projectId: Get.put(ProjectController()).selectedProject.value!.intId);
                                    //
                                    //   var ncChainId = await NcChainDao().insert(NcChain(
                                    //       isSynced: false,
                                    //       projectId: Get.put(ProjectController()).selectedProject.value!.intId!,
                                    //       ncId: ncModel.sembastId!,
                                    //       nc_status: ncModel.nc_status!,
                                    //       createdById: ncModel.createdBy!,
                                    //       createdAt: ncModel.ncCreatedDate,
                                    //       assignedTo: ncModel.assignedTo,
                                    //       updatedById: PreferenceManager().getUserId(),
                                    //       updatedAt: DateTime.now()
                                    //   ));
                                    //   print("nc chain id $ncChainId");
                                    //   CustomNavigator.pushReplace(Routes.INFORMATION_SUBMITTED);
                                    //   // CustomNavigator.pushReplace(Routes.HOME);
                                    // }else{
                                    //   ShowMessages().showSnackBarRed('', 'Please fill mandatory fields');
                                    // }
                                  }else{
                                    ShowMessages().showSnackBarGreen("", "Please upload a image");
                                  }


                                },
                                buttonText: "Confirm Close",
                              ) : Container(),
                            )
                          ],
                        ),
                      ) : SizedBox.shrink(),

                      (ncItem!.nc_status == NcConstants.NC_STATUS_OPEN && ncItem!.nc_status != NcConstants.NC_STATUS_APPROVER_OPEN)  && userController.currentUserRole.value == "APPROVER" ? Container(
                        padding: const EdgeInsets.only(top: 12,bottom: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Container(),
                            ),
                            hSpacer(18),
                            Expanded(
                              child: checkToShowConfirmAction(ncItem!) ? PrimaryButtonV2Medium(
                                onTap: () async{
                                  await userController.getUsersToApprove(ncStatus: ncItem!.nc_status,ctaEnum: 'SAVE');
                                  saveNCPopup(
                                      ncItem: ncItem
                                  );
                                },
                                buttonText: "Save",
                              ) : Container(),
                            )
                          ],
                        ),
                      ) : SizedBox.shrink(),

                      ncItem!.nc_status == NcConstants.NC_STATUS_APPROVER_OPEN  && userController.currentUserRole.value == "CHECKER" ? Container(
                        padding: const EdgeInsets.only(top: 12,bottom: 12),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: BorderButtonV2Medium(
                                    onTap: () async{
                                      await userController.getUsersToApprove(ncStatus: ncItem!.nc_status,ctaEnum: 'CLOSE_DUPLICATE');
                                      closeNCPopup(
                                          ncItem: ncItem,

                                          status: NcConstants.NC_STATUS_DUPLICATE_CLOSED
                                      );

                                    },
                                    buttonText: "Close Duplicate",
                                  ),
                                ),
                                hSpacer(8),
                                Expanded(
                                  child: BorderButtonV2Medium(
                                    onTap: () async{
                                      var imageList = await Get.put(FileInfoController()).loadFilesByNcId(ncItem!.sembastId!);
                                      if(imageList.isNotEmpty){
                                        await userController.getUsersToApprove(ncStatus: ncItem!.nc_status,ctaEnum: 'CLOSE_INCOMPLETE');
                                        closeNCPopup(
                                            ncItem: ncItem,

                                            status: NcConstants.NC_STATUS_IMCOMPLETE_CLOSED
                                        );
                                      }else{
                                        ShowMessages().showSnackBarGreen("", "Please upload a image");
                                      }

                                    },
                                    buttonText: "Close Incomplete",
                                  ),
                                ),

                              ],
                            ),

                            CustomSpacers.height24,

                            checkToShowConfirmAction(ncItem!) ? PrimaryButtonV2Medium(
                              onTap: () async{
                                // Make notes optional
                                await userController.getUsersToApprove(ncStatus: ncItem!.nc_status,ctaEnum: 'SAVE_ASSIGN');
                                closeNCPopup(
                                    ncItem: ncItem,

                                    status: NcConstants.NC_STATUS_OPEN,
                                    title: "Save & Assign"

                                );

                              },
                              buttonText: "Save & Assign",
                            ) : SizedBox.shrink()
                          ],
                        ),
                      ) : SizedBox.shrink(),

                      (ncItem!.nc_status == NcConstants.NC_STATUS_IMCOMPLETE_CLOSED || ncItem!.nc_status == NcConstants.NC_STATUS_DUPLICATE_CLOSED)  && userController.currentUserRole.value == "APPROVER" ? Container(
                        padding: const EdgeInsets.only(top: 12,bottom: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: checkToShowDeleteAction(ncItem!) ?
                              BorderButtonV2Medium(
                                onTap: () async{
                                  var imageList = await Get.put(FileInfoController()).loadFilesByNcId(ncItem!.sembastId!);
                                  if(imageList.isNotEmpty){
                                    await userController.getUsersToApprove(ncStatus: ncItem!.nc_status,ctaEnum: 'REOPEN');
                                    reOpenNCPopup(ncItem: ncItem,);
                                  }else{
                                    ShowMessages().showSnackBarGreen("", "Please upload a image");
                                  }

                                },
                                buttonText: "Re-Open",
                              ) : Container(),
                            ),
                            hSpacer(18),
                            Expanded(
                              child: checkToShowConfirmAction(ncItem!) ? PrimaryButtonV2Medium(
                                onTap: () async{
                                  // await userController.getUsersToApprove(ncStatus: ncItem!.nc_status);
                                  // confirmCloseNCPopup(ncItem: ncItem,index: index);
                                  Nc ncModel = ncItem!;
                                  var imageList = await Get.put(FileInfoController()).loadFilesByNcId(ncItem!.sembastId!);
                                  userController.getCurrentUserRole();
                                  if (imageList.isNotEmpty){
                                    confirmCloseNCPopup(
                                        ncItem: ncItem,
                                    );
                                  }
                                  else{
                                    ShowMessages().showSnackBarGreen("", "Please upload a image");
                                  }
                                },
                                buttonText: "Confirm Close",
                              ) : Container(),
                            )
                          ],
                        ),
                      ) : SizedBox.shrink(),

                        // (ncItem!.nc_status == NcConstants.NC_STATUS_OPEN || ncItem!.nc_status == NcConstants.NC_STATUS_REOPEN) && userController.currentUserRole.value == "MAKER" ? Container(
                        //   padding: const EdgeInsets.only(top: 12,bottom: 12),
                        //   child: Row(
                        //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        //     children: [
                        //       Expanded(
                        //         child: Container(),
                        //       ),
                        //       hSpacer(18),
                        //       Expanded(
                        //         child: checkToShowConfirmAction(ncItem!) ?
                        //         PrimaryButtonV2Medium(
                        //           onTap: () async{
                        //             print("ncItem!.rootCause>>> ${ncItem!.rootCause}");
                        //             if(ncItem!.rootCause != null &&
                        //                 ncItem!.actionPlan != null &&
                        //                 ncItem!.correctionDetail != null &&
                        //                 ncItem!.rootCause != "" &&
                        //                 ncItem!.actionPlan != "" &&
                        //                 ncItem!.correctionDetail != "") {
                        //               await userController.getUsersToApprove(ncStatus: ncItem!.nc_status,ctaEnum: "RECTIFY");
                        //               print("checker id in nc ${ncItem!.checkerId}");
                        //               print("ncItem!.checkerId>>> ${ncItem!.checkerId}");
                        //               if(ncItem!.checkerId != null){
                        //                 User? selUser = await UserDao().getBySembastId(ncItem!.checkerId!);
                        //                 print("ncItem!.selUser>>> ${selUser!.userName}");
                        //                 if(selUser != null){
                        //                   etApprover.text = selUser.userName;
                        //                   ncController.selectedUserToApprove.value = selUser;
                        //                 }
                        //               }
                        //               rectifyNCPopup( ncItem: ncItem);
                        //             }else{
                        //               ShowMessages().showSnackBarGreen("", "Please add details");
                        //             }
                        //           },
                        //           buttonText: "Rectify",
                        //         ) : Container(),
                        //       )
                        //     ],
                        //   ),
                        // ) : SizedBox.shrink(),
                        //
                        // (ncItem!.nc_status == NcConstants.NC_STATUS_REOPEN) && userController.currentUserRole.value == "CHECKER" && ncItem!.assignedTo == PreferenceManager().getUserId()? Container(
                        //   padding: const EdgeInsets.only(top: 12,bottom: 12),
                        //   child: Row(
                        //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        //     children: [
                        //       Expanded(
                        //         child: BorderButtonV2Medium(onTap: () async{
                        //           await userController.getUsersToApprove(ncStatus: ncItem!.nc_status,ctaEnum: 'CLOSE');
                        //           closeNCPopup(ncItem: ncItem,status: NcConstants.NC_STATUS_CLOSED);
                        //         }, buttonText: 'Close'),
                        //       ),
                        //       hSpacer(18),
                        //       Expanded(
                        //         child: checkToShowConfirmAction(ncItem!) ?
                        //         PrimaryButtonV2Medium(
                        //           onTap: () async{
                        //
                        //             await userController.getUsersToApprove(ncStatus: ncItem!.nc_status,ctaEnum: 'ASSIGN');
                        //             reOpenNCPopup(ncItem: ncItem);
                        //           },
                        //           buttonText: "Assign",
                        //         ) : Container(),
                        //       )
                        //     ],
                        //   ),
                        // ) : SizedBox.shrink(),
                        //
                        // ncItem!.nc_status == NcConstants.NC_STATUS_RECTIFIED  && userController.currentUserRole.value == "CHECKER" ? Container(
                        //   padding: const EdgeInsets.only(top: 12,bottom: 12),
                        //   child: Row(
                        //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        //     children: [
                        //       Expanded(
                        //         child: checkToShowDeleteAction(ncItem!) ? BorderButtonV2Medium(
                        //           onTap: () async{
                        //             await userController.getUsersToApprove(ncStatus: ncItem!.nc_status,ctaEnum: 'REOPEN');
                        //             if(ncItem!.makerId != null){
                        //               User? selUser = await UserDao().getBySembastId(ncItem!.makerId!);
                        //               if(selUser != null){
                        //                 etApprover.text = selUser.userName;
                        //                 ncController.selectedUserToApprove.value = selUser;
                        //               }
                        //             }
                        //             reOpenNCPopup(ncItem: ncItem);
                        //           },
                        //           buttonText: "Re-Open",
                        //         ) : Container(),
                        //       ),
                        //       hSpacer(18),
                        //       Expanded(
                        //         child: checkToShowConfirmAction(ncItem!) ? PrimaryButtonV2Medium(
                        //           onTap: () async{
                        //             await userController.getUsersToApprove(ncStatus: ncItem!.nc_status,ctaEnum: 'CLOSE');
                        //             etApprover.text = "";
                        //             ncController.selectedUserToApprove.value = null;
                        //             closeNCPopup(ncItem: ncItem,status: NcConstants.NC_STATUS_CLOSED);
                        //           },
                        //           buttonText: "Close",
                        //         ) : Container(),
                        //       )
                        //     ],
                        //   ),
                        // ) : SizedBox.shrink(),
                        //
                        // ncItem!.nc_status == NcConstants.NC_STATUS_CLOSED  && userController.currentUserRole.value == "APPROVER" ? Container(
                        //   padding: const EdgeInsets.only(top: 12,bottom: 12),
                        //   child: Row(
                        //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        //     children: [
                        //       Expanded(
                        //         child: checkToShowDeleteAction(ncItem!) ? BorderButtonV2Medium(
                        //           onTap: () async{
                        //             await userController.getUsersToApprove(ncStatus: ncItem!.nc_status,ctaEnum: 'REOPEN');
                        //             reOpenNCPopup(ncItem: ncItem);
                        //           },
                        //           buttonText: "Re-Open",
                        //         ) : Container(),
                        //       ),
                        //       hSpacer(18),
                        //       Expanded(
                        //         child: checkToShowConfirmAction(ncItem!) ? PrimaryButtonV2Medium(
                        //           onTap: () async{
                        //             // await userController.getUsersToApprove(ncStatus: ncItem!.nc_status);
                        //             // confirmCloseNCPopup(index: index, ncItem: ncItem);
                        //             Nc ncModel = ncItem!;
                        //             var imageList = await Get.put(FileInfoController()).loadFilesByNcId(ncModel.sembastId!);
                        //             userController.getCurrentUserRole();
                        //             if (ncModel.assignedTo != null){
                        //               ncModel.nc_status = NcConstants.NC_STATUS_CONFIIRM_CLOSED;
                        //               ncModel.isSynced = false;
                        //               await ncController.updateNc(ncModel);
                        //               // await ncController.loadAll(projectId: Get.put(ProjectController()).selectedProject.value!.intId);
                        //
                        //               var ncChainId = await NcChainDao().insert(NcChain(
                        //                   isSynced: false,
                        //                   projectId: Get.put(ProjectController()).selectedProject.value!.intId!,
                        //                   ncId: ncModel.sembastId!,
                        //                   createdById: ncModel.createdBy!,
                        //                   nc_status: ncModel.nc_status!,
                        //                   createdAt: ncModel.ncCreatedDate,
                        //                   assignedTo: ncModel.assignedTo,
                        //                   updatedById: PreferenceManager().getUserId(),
                        //                   updatedAt: DateTime.now()
                        //               ));
                        //               print("nc chain id $ncChainId");
                        //               CustomNavigator.pushReplace(Routes.INFORMATION_SUBMITTED);
                        //               // CustomNavigator.pushReplace(Routes.HOME);
                        //             }else{
                        //               ShowMessages().showSnackBarRed('', 'Image and Details are required');
                        //             }
                        //           },
                        //           buttonText: "Confirm Close",
                        //         ) : Container(),
                        //       )
                        //     ],
                        //   ),
                        // ) : SizedBox.shrink(),
                        //
                        // (ncItem!.nc_status == NcConstants.NC_STATUS_OPEN && ncItem!.nc_status != NcConstants.NC_STATUS_APPROVER_OPEN)  && userController.currentUserRole.value == "APPROVER" ? Container(
                        //   padding: const EdgeInsets.only(top: 12,bottom: 12),
                        //   child: Row(
                        //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        //     children: [
                        //       Expanded(
                        //         child: Container(),
                        //       ),
                        //       hSpacer(18),
                        //       Expanded(
                        //         child: checkToShowConfirmAction(ncItem!) ? PrimaryButtonV2Medium(
                        //           onTap: () async{
                        //             await userController.getUsersToApprove(ncStatus: ncItem!.nc_status,ctaEnum: "SAVE");
                        //             saveNCPopup(ncItem: ncItem);
                        //           },
                        //           buttonText: "Save",
                        //         ) : Container(),
                        //       )
                        //     ],
                        //   ),
                        // ) : SizedBox.shrink(),
                        //
                        // ncItem!.nc_status == NcConstants.NC_STATUS_APPROVER_OPEN  && userController.currentUserRole.value == "CHECKER" ? Container(
                        //   padding: const EdgeInsets.only(top: 12,bottom: 12),
                        //   child: Column(
                        //     children: [
                        //       Row(
                        //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        //         children: [
                        //           Expanded(
                        //             child: BorderButtonV2Medium(
                        //               onTap: () async{
                        //                 await userController.getUsersToApprove(ncStatus: ncItem!.nc_status,ctaEnum: 'CLOSE_DUPLICATE');
                        //                 closeNCPopup(
                        //                   ncItem: ncItem,
                        //                   status: NcConstants.NC_STATUS_DUPLICATE_CLOSED
                        //                 );
                        //
                        //               },
                        //               buttonText: "Close Duplicate",
                        //             ),
                        //           ),
                        //           hSpacer(8),
                        //           Expanded(
                        //             child: BorderButtonV2Medium(
                        //               onTap: () async{
                        //                 await userController.getUsersToApprove(ncStatus: ncItem!.nc_status,ctaEnum: 'CLOSE_INCOMPLETE');
                        //                 closeNCPopup(
                        //                     ncItem: ncItem,
                        //                     status: NcConstants.NC_STATUS_IMCOMPLETE_CLOSED,
                        //                 );
                        //
                        //               },
                        //               buttonText: "Close Incomplete",
                        //             ),
                        //           ),
                        //
                        //         ],
                        //       ),
                        //
                        //       CustomSpacers.height24,
                        //
                        //       checkToShowConfirmAction(ncItem!) ? PrimaryButtonV2Medium(
                        //         onTap: () async{
                        //           await userController.getUsersToApprove(ncStatus: ncItem!.nc_status,ctaEnum: 'SAVE_ASSIGN');
                        //           closeNCPopup(ncItem: ncItem, status: NcConstants.NC_STATUS_OPEN,title: "Save & Assign");
                        //         },
                        //         buttonText: "Save & Assign",
                        //       ) : SizedBox.shrink()
                        //     ],
                        //   ),
                        // ) : SizedBox.shrink(),
                        //
                        // (ncItem!.nc_status == NcConstants.NC_STATUS_IMCOMPLETE_CLOSED || ncItem!.nc_status == NcConstants.NC_STATUS_DUPLICATE_CLOSED)  && userController.currentUserRole.value == "APPROVER" ? Container(
                        //   padding: const EdgeInsets.only(top: 12,bottom: 12),
                        //   child: Row(
                        //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        //     children: [
                        //       Expanded(
                        //         child: checkToShowDeleteAction(ncItem!) ?
                        //         BorderButtonV2Medium(
                        //           onTap: () async{
                        //             await userController.getUsersToApprove(ncStatus: ncItem!.nc_status,ctaEnum: 'REOPEN');
                        //             reOpenNCPopup(ncItem: ncItem);
                        //           },
                        //           buttonText: "Re-Open",
                        //         ) : Container(),
                        //       ),
                        //       hSpacer(18),
                        //       Expanded(
                        //         child: checkToShowConfirmAction(ncItem!) ? PrimaryButtonV2Medium(
                        //           onTap: () async{
                        //             Nc ncModel = ncItem!;
                        //             var imageList = await Get.put(FileInfoController()).loadFilesByNcId(ncModel.sembastId!);
                        //             userController.getCurrentUserRole();
                        //             if (ncModel.assignedTo != null){
                        //               if (ncModel.nc_status == NcConstants.NC_STATUS_DUPLICATE_CLOSED){
                        //                 ncModel.nc_status = NcConstants.NC_STATUS_DUPLICATE_APPROVED;
                        //               }else if (ncModel.nc_status == NcConstants.NC_STATUS_IMCOMPLETE_CLOSED){
                        //                 ncModel.nc_status = NcConstants.NC_STATUS_IMCOMPLETE_APPROVED;
                        //               }
                        //               ncModel.isSynced = false;
                        //               await ncController.updateNc(ncModel);
                        //               // await ncController.loadAll(projectId: Get.put(ProjectController()).selectedProject.value!.intId);
                        //
                        //               var ncChainId = await NcChainDao().insert(NcChain(
                        //                   isSynced: false,
                        //                   projectId: Get.put(ProjectController()).selectedProject.value!.intId!,
                        //                   ncId: ncModel.sembastId!,
                        //                   nc_status: ncModel.nc_status!,
                        //                   createdById: ncModel.createdBy!,
                        //                   createdAt: ncModel.ncCreatedDate,
                        //                   assignedTo: ncModel.assignedTo,
                        //                   updatedById: PreferenceManager().getUserId(),
                        //                   updatedAt: DateTime.now()
                        //               ));
                        //               print("nc chain id $ncChainId");
                        //               CustomNavigator.pushReplace(Routes.INFORMATION_SUBMITTED);
                        //               // CustomNavigator.pushReplace(Routes.HOME);
                        //             }else{
                        //               ShowMessages().showSnackBarRed('', 'Image and Details are required');
                        //             }
                        //           },
                        //           buttonText: "Confirm Close",
                        //         ) : Container(),
                        //       )
                        //     ],
                        //   ),
                        // ) : SizedBox.shrink(),


                    ],
                  ),
                ),
              ),

            ],
          ) : SizedBox.shrink(),
        )
        ),

    );
  }

  bool checkToShowConfirmAction(Nc ncItem){
    var show = true;
    if (ncItem!.createdBy! == PreferenceManager().getUserId() && ncItem!.nc_status == "OPEN"){
      show = false;
    }
    return show;
  }

  bool checkToShowDeleteAction(Nc ncItem){
    var show = true;
    if (ncItem!.createdBy! == PreferenceManager().getUserId() && ncItem!.nc_status == "OPEN"){
      show = false;
    }
    return show;
  }

}


class NavigationTabsModel {
  final String name;
  bool isSelected;

  NavigationTabsModel(
      {required this.name, required this.isSelected});
}
