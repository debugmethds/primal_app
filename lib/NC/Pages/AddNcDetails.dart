import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:primal_app/Database/Controller/NcController.dart';
import 'package:primal_app/Database/Controller/ProjectController.dart';
import 'package:primal_app/Database/Controller/UserController.dart';
import 'package:primal_app/Database/Dao/ActivityCategoryCheckPointDao.dart';
import 'package:primal_app/Database/Dao/ActivityCategoryDao.dart';
import 'package:primal_app/Database/Dao/ActivityDao.dart';
import 'package:primal_app/Database/Dao/NcChainDao.dart';
import 'package:primal_app/Database/Dao/NcDao.dart';
import 'package:primal_app/Database/Dao/NcNoteDao.dart';
import 'package:primal_app/Database/Dao/UserRoleMasterDao.dart';
import 'package:primal_app/Database/Model/ActivityCategoryCheckPoint.dart';
import 'package:primal_app/Database/Model/Nc.dart';
import 'package:primal_app/Database/Model/NcChain.dart';
import 'package:primal_app/Database/Model/NcNote.dart';
import 'package:primal_app/Database/Model/User.dart';
import 'package:primal_app/Database/Model/UserRoleMaster.dart';
import 'package:primal_app/ProjectStructure/AppTheme.dart';
import 'package:primal_app/ProjectStructure/CustomAppBar.dart';
import 'package:primal_app/ProjectStructure/CustomNavigator.dart';
import 'package:primal_app/ProjectStructure/DropDownSecondary.dart';
import 'package:primal_app/ProjectStructure/Loader.dart';
import 'package:primal_app/ProjectStructure/PrimaryButtonV2.dart';
import 'package:primal_app/ProjectStructure/ShowMessages.dart';
import 'package:primal_app/ProjectStructure/TextFieldPrimaryV2.dart';
import 'package:primal_app/Utils/NcContants.dart';
import 'package:primal_app/Utils/PreferenceManager.dart';

import '../../Database/Controller/ActivityCategoryController.dart';
import '../../Database/Controller/ActivityController.dart';
import '../../Database/Model/Activity.dart';
import '../../Database/Model/ActivityCategory.dart';
import '../../ProjectStructure/CustomTypeAheadWidgetV2.dart';
import '../../ProjectStructure/Spacers.dart';
import '../../ProjectStructure/TextLabelPrimary.dart';
import '../../Utils/ThemeConstant.dart';

class AddNcDetails extends StatefulWidget {
  final String ncId, indexOfNc;
  final Function? onNcUpdate;
  const AddNcDetails({required this.ncId, required this.indexOfNc,this.onNcUpdate,
    super.key});

  @override
  State<AddNcDetails> createState() => _AddNcDetailsState();
}

class _AddNcDetailsState extends State<AddNcDetails> {

  ActivityController activityController = ActivityController();
  ActivityCategoryController categoryController = ActivityCategoryController();
  UserController userController = UserController();

  TextEditingController etRootCause = TextEditingController();
  TextEditingController etCorrectionDetails = TextEditingController();
  TextEditingController etCorrectiveAction = TextEditingController();
  TextEditingController etIntimateTo = TextEditingController();
  TextEditingController etApprover = TextEditingController();
  TextEditingController etNotes = TextEditingController();

  NcController ncController = Get.put(NcController());
  Nc? ncItem;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async{
      print(">>>${widget.indexOfNc}");
      ncItem = await NcDao().getBySembastId(int.parse(widget.ncId));
      setState(() {});
      userController.getCurrentUserRole();
      // activityController.loadActivities();
      categoryController.loadAll();
      await userController.getUsersToApprove(ncStatus: ncItem!.nc_status, ctaEnum: "");
      // await userController.getUsersToIntimate();

      // await ncController.loadAll(projectId: PreferenceManager().getSelProjectId());
      await ncController.getNcFromChain();
      Nc? nc = await NcDao().getBySembastId(int.parse(widget.ncId));
      etRootCause.text = nc!.rootCause??"";
      etCorrectiveAction.text = nc!.actionPlan??"";
      etCorrectionDetails.text = nc!.correctionDetail??"";

      print("root ${nc!.rootCause}");
      if(ncController.ncList.isNotEmpty){
        print("nc list not empty add nc detail");



        etCorrectiveAction.text = ncItem!.actionPlan??"";
        etCorrectionDetails.text = ncItem!.correctionDetail??"";
        etIntimateTo.text = ncItem!.intimateToName??"";
        // etApprover.text = ncController.ncList[int.parse(widget.indexOfNc)].checkerName??"";

      }

      setState(() {

      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        showBackButton: true,
      ),
      body: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: ncItem != null ? Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Obx(()=>
                    !ncController.isLoadingNcDetails.value ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        vSpacer(24),
                        const TextLabelMedium(labelText: "Category"),
                        vSpacer(8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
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
                        const TextLabelMedium(labelText: "Treatment Type"),
                        vSpacer(8),
                        Container(
                          width: Get.width,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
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
                          child: FutureBuilder<Activity?>(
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

                        ),
                        vSpacer(14),
                        const TextLabelMedium(labelText: "Supervision Type"),
                        vSpacer(8),
                        Container(
                          width: Get.width,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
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
                          child: FutureBuilder<ActivityCategory?>(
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

                        ),
                        vSpacer(14),
                        const TextLabelMedium(labelText: "Item"),
                        vSpacer(8),
                        Container(
                          width: Get.width,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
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
                          child: FutureBuilder<ActivityCategoryCheckPoint?>(
                            future: ActivityCategoryCheckPointDao().getByServerId(ncItem!.activityCategoryCheckPointId), // only one !
                            builder: (BuildContext context, AsyncSnapshot<ActivityCategoryCheckPoint?> snapshot) {
                              return snapshot.hasData ? Text(snapshot.data!.checkPointName,
                                style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,

                                ),
                              ) : SizedBox.shrink();
                            },
                          ),

                        ),
                        vSpacer(14),
                        const TextLabelMedium(labelText: "Observations"),
                        vSpacer(8),
                        Container(
                          width: Get.width,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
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
                          child: Text(
                            "${ncItem!.observation}",
                            style: AppTheme.textThemeV2.titleMedium!.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                            ),
                          ),

                        ),
                        vSpacer(14),
                        Row(
                          children: [
                            const TextLabelMedium(labelText: "Root Cause Analysis"),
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
                        FutureBuilder<Nc?>(
                          future: NcDao().getBySembastId(int.parse(widget.ncId)), // only one !
                          builder: (BuildContext context, AsyncSnapshot<Nc?> snapshot) {
                            return snapshot.hasData ? TextFieldPrimaryV2(
                              controller: etRootCause,
                              hint: '',
                              isLabelNeeded: false,
                              // enabled: snapshot.data!.createdBy != PreferenceManager().getUserId() && !(userController.currentUserRole.value == "APPROVER" && ncItem!.nc_status == NcConstants.NC_STATUS_OPEN),
                              enabled: userController.currentUserRole.value == "MAKER",
                            ) : SizedBox.shrink();
                          },
                        ),

                        vSpacer(14),
                        Row(
                          children: [
                            const TextLabelMedium(labelText: "Correction Details"),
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
                        FutureBuilder<Nc?>(
                          future: NcDao().getBySembastId(int.parse(widget.ncId)), // only one !
                          builder: (BuildContext context, AsyncSnapshot<Nc?> snapshot) {
                            return snapshot.hasData ? TextFieldPrimaryV2(
                              controller: etCorrectionDetails,
                              hint: '',
                              // enabled: snapshot.data!.createdBy != PreferenceManager().getUserId() && !(userController.currentUserRole.value == "APPROVER" && ncItem!.nc_status == NcConstants.NC_STATUS_OPEN),
                              enabled: userController.currentUserRole.value == "MAKER",
                              isLabelNeeded: false,

                            ) : SizedBox.shrink();
                          },
                        ),

                        vSpacer(14),
                        Row(
                          children: [
                            const TextLabelMedium(labelText: "Corrective Action Plan"),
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
                        FutureBuilder<Nc?>(
                          future: NcDao().getBySembastId(int.parse(widget.ncId)), // only one !
                          builder: (BuildContext context, AsyncSnapshot<Nc?> snapshot) {
                            return snapshot.hasData ? TextFieldPrimaryV2(
                              controller: etCorrectiveAction,
                              hint: '',
                              // enabled: snapshot.data!.createdBy != PreferenceManager().getUserId() && !(userController.currentUserRole.value == "APPROVER" && ncItem!.nc_status == NcConstants.NC_STATUS_OPEN),
                              enabled: userController.currentUserRole.value == "MAKER",
                              isLabelNeeded: false,

                            ) : SizedBox.shrink();
                          },
                        ),

                        vSpacer(14),
                        const TextLabelMedium(labelText: "Expected Completion Date"),
                        vSpacer(8),

                        Container(
                          width: Get.width,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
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
                          child: Text(
                            DateFormat("dd MMM, yyyy").format(DateTime.now().add(const Duration(days: 7))),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF4B5563), // muted text
                            ),
                          ),

                        ),

                        // TextFieldPrimaryV2(
                        //   controller: TextEditingController(),
                        //   hint: '',
                        //   enabled: false,
                        //   isLabelNeeded: false,
                        //
                        // ),
                        // vSpacer(14),
                        // const TextLabelMedium(labelText: "Intimate To"),
                        // vSpacer(8),
                        // CustomTypeAheadWidgetV2<User>(
                        //   itemBuilder: (context, user) {
                        //     return ListTile(
                        //       title: Text(user.userName),
                        //     );
                        //   },
                        //   onSelected: (user) {
                        //     etIntimateTo.text = user.userName;
                        //     ncController.selectedUserToIntimate.value = user;
                        //     setState(() {});
                        //   },
                        //   suggestionsCallback: (search) {
                        //     // filter towers by search text
                        //     if (search.isEmpty) {
                        //       return userController.intimateUserList; // show all if empty
                        //     }
                        //     return userController.intimateUserList
                        //         .where((t) => t.userName
                        //         .toLowerCase()
                        //         .contains(search.toLowerCase()))
                        //         .toList();
                        //   },
                        //   textEditingController: etIntimateTo,
                        //   hintText: "Search",
                        // ),


                        // vSpacer(14),
                        // const TextLabelMedium(labelText: "Assign To"),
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
                        //
                        // vSpacer(14),
                        // const TextLabelMedium(labelText: "Notes"),
                        // vSpacer(8),

                        // FutureBuilder<Nc?>(
                        //   future: NcDao().getBySembastId(int.parse(widget.ncId)), // only one !
                        //   builder: (BuildContext context, AsyncSnapshot<Nc?> snapshot) {
                        //     return snapshot.hasData ? TextFieldPrimaryV2(
                        //       controller: etNotes,
                        //       hint: 'Add Notes',
                        //       // minLines: 1,
                        //       maxLines: 4,
                        //       // enabled: snapshot.data!.createdBy != PreferenceManager().getUserId(),
                        //       isLabelNeeded: false,
                        //
                        //     ) : SizedBox.shrink();
                        //   },
                        // ),

                        vSpacer(60),
                      ],
                    ) : Loader()
                ),
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.only(left: 10, right: 10, bottom: 24),
              child: PrimaryButtonV2(onTap: () async{
                print("root cause ${etRootCause.text}");
                print("action plan ${etCorrectiveAction.text}");
                print("correction detail ${etCorrectionDetails.text}");
                Nc? ncModel = await NcDao().getBySembastId(int.parse(widget.ncId));
                if (ncModel != null){
                  if (ncModel.createdBy! != PreferenceManager().getUserId()){
                    if ((userController.currentUserRole.value == "APPROVER" && ncItem!.nc_status == NcConstants.NC_STATUS_OPEN)){
                      updateInitially(ncModel);
                      print("blkajdgklasjdg");
                    }else{
                      saveWhenUserNotSame(ncModel);
                      print("932nj2kh23jk4h");

                    }
                  }else{
                    updateInitially(ncModel);
                    print("987656789");

                  }
                  // widget.onNcUpdate!();
                  // updating notes if any
                }else{
                  print("Nc model is null....");
                }

              }, buttonText: "Save"),
            )
          ],
        ) : SizedBox.shrink(),
      ),
    );
  }

  saveWhenUserNotSame(Nc ncModel) async{
    if (etCorrectionDetails.text.isNotEmpty && etCorrectiveAction.text.isNotEmpty){
      ncModel.rootCause = etRootCause.text;
      ncModel.actionPlan = etCorrectiveAction.text;
      ncModel.correctionDetail = etCorrectionDetails.text;

      ncModel.lastUpdatedByUserId = await PreferenceManager().getUserId();
      ncModel.lastUpdatedByUserName = await PreferenceManager().getName();

      ncModel.checkerId = userController.currentUserRole.value == "CHECKER" ? PreferenceManager().getUserId() : ncModel.checkerId;
      if (userController.currentUserRole.value == "MAKER"){
        ncModel.makerId = PreferenceManager().getUserId();
      }

      // ncModel.assignedTo = ncController.selectedUserToApprove.value!.intId;
      await ncController.updateNc(ncModel);
      // await ncController.loadAll(projectId: Get.put(ProjectController()).selectedProject.value!.intId);
      var ncChainId = await NcChainDao().insert(NcChain(
          isSynced: false,
          projectId: Get.put(ProjectController()).selectedProject.value!.intId!,
          ncId: ncModel.sembastId!,
          nc_status: ncModel.nc_status!,
          createdById: ncModel.createdBy!,
          createdAt: DateTime.now(),
          // assignedTo: ncController.selectedUserToApprove.value!.intId,
          updatedById: PreferenceManager().getUserId()));
      print("nc chain id $ncChainId");

      await ncController.getNcFromChain();

      if (etNotes.text.isNotEmpty){
        var noteId = await NcNoteDao().insert(NcNote(isSynced: false, ncId: ncModel.sembastId!, noteText: etNotes.text, createdAt: DateTime.now(), createdBy: PreferenceManager().getUserId()));
        print("note inserted with id $noteId");
      }

      CustomNavigator.pop(result: true);
    }else{
      ShowMessages().showSnackBarGreen('', "Add mandatory fields");
    }
  }

  updateInitially(Nc ncModel) async{
    // if (etApprover.text.isNotEmpty){
      ncModel.rootCause = etRootCause.text;
      ncModel.actionPlan = etCorrectiveAction.text;
      ncModel.correctionDetail = etCorrectionDetails.text;
      // ncModel.intimatedTo = ncController.selectedUserToIntimate.value!.intId;
      ncModel.checkerName = ncController.selectedUserToApprove.value!.userName;
      // ncModel.intimateToName = ncController.selectedUserToIntimate.value!.userName;
      ncModel.lastUpdatedByUserId = await PreferenceManager().getUserId();
      ncModel.lastUpdatedByUserName = await PreferenceManager().getName();

      ncModel.checkerId = userController.currentUserRole.value == "CHECKER" ? PreferenceManager().getUserId() : ncModel.checkerId;
      if (userController.currentUserRole.value == "MAKER"){
        ncModel.makerId = PreferenceManager().getUserId();
      }
      // else if (userController.currentUserRole.value == "CHECKER"){
      //   UserRoleMaster? userRoleMaster = await UserRoleMasterDao().getByServerId(ncModel.assignedTo!);
      //   if (userRoleMaster != null && userRoleMaster.roleName == "MAKER"){
      //     ncModel.makerId = ncModel.assignedTo;
      //   }
      // }
      // ncModel.assignedTo = ncController.selectedUserToApprove.value!.intId;

      await ncController.updateNc(ncModel);
      // await ncController.loadAll(projectId: Get.put(ProjectController()).selectedProject.value!.intId);
      var ncChainId = await NcChainDao().insert(NcChain(
          isSynced: false,
          projectId: Get.put(ProjectController()).selectedProject.value!.intId!,
          ncId: ncModel.sembastId!,
          nc_status: ncModel.nc_status!,
          createdById: ncModel.createdBy!,
          createdAt: DateTime.now(),
          // assignedTo: ncController.selectedUserToApprove.value!.intId,
          updatedById: PreferenceManager().getUserId()));
      print("nc chain id $ncChainId");

      await ncController.getNcFromChain();

      if (etNotes.text.isNotEmpty){
        var noteId = await NcNoteDao().insert(NcNote(isSynced: false, ncId: ncModel.sembastId!, noteText: etNotes.text, createdAt: DateTime.now(), createdBy: PreferenceManager().getUserId()));
        print("note inserted with id $noteId");
      }

      CustomNavigator.pop(result: true);
    // }else{
    //   ShowMessages().showSnackBarGreen('', "All fields are mandatory");
    // }
  }
}
