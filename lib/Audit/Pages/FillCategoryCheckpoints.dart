import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart'; // ✅ for app directory
import 'package:primal_app/Audit/Controller/AuditController.dart';
import 'package:primal_app/Database/Controller/NcController.dart';
import 'package:primal_app/Database/Dao/AuditDetailDao.dart';
import 'package:primal_app/Database/Dao/AuditFileInfoDao.dart';
import 'package:primal_app/Database/Model/AuditDetail.dart';
import 'package:primal_app/Database/Model/AuditFileInfoModel.dart';
import 'package:primal_app/NC/Pages/FullScreenImageView.dart';
import 'package:primal_app/ProjectStructure/BorderButtonV2Medium.dart';
import 'package:primal_app/ProjectStructure/CustomNavigator.dart';
import 'package:primal_app/ProjectStructure/PrimaryButtonV2Medium.dart';
import 'package:primal_app/ProjectStructure/ShowMessages.dart';
import 'package:primal_app/ProjectStructure/Spacers.dart';
import 'package:primal_app/ProjectStructure/TextFieldPrimaryV2.dart';
import 'package:primal_app/ProjectStructure/TextLabelPrimary.dart';
import 'package:primal_app/Routing/AppRoutes.dart';
import 'package:pro_image_editor/pro_image_editor.dart';
import '../../Database/Controller/ActivityCategoryCheckPointController.dart';
import '../../Database/Controller/ActivityCategoryController.dart';
import '../../Database/Controller/ActivityController.dart';
import '../../Database/Controller/CategoryMasterController.dart';
import '../../Database/Controller/FileInfoController.dart';
import '../../Database/Controller/ProjectController.dart';
import '../../Database/Controller/UserController.dart';
import '../../Database/Dao/NcChainDao.dart';
import '../../Database/Model/FileInfoModel.dart';
import '../../Database/Model/Nc.dart';
import '../../Database/Model/NcChain.dart';
import '../../ProjectStructure/AppTheme.dart';
import '../../ProjectStructure/CustomAppBar.dart';
import '../../Utils/NcContants.dart';
import '../../Utils/PreferenceManager.dart';
import '../../Utils/ThemeConstant.dart';

class FillCheckPoints extends StatefulWidget {
  final String selCategoryName, selCategoryId,selCheckPointName, selCheckPointId,selTradeId,selActivityId;
  final String selectedLocation1, selectedLocation2,selectedLocation3;
  final String? selectedLocation4,estimatedDays;
  const FillCheckPoints({super.key,required this.selCategoryName,
    required this.selectedLocation1,required this.selectedLocation2,
    required this.selectedLocation3,this.selectedLocation4,this.estimatedDays,
    required this.selCategoryId,required this.selTradeId,required this.selCheckPointName,required this.selCheckPointId,
    required this.selActivityId,});


  @override
  State<FillCheckPoints> createState() => _FillCheckPointsState();
}

class _FillCheckPointsState extends State<FillCheckPoints> {

  final TextEditingController etExtraComments = TextEditingController();
  final TextEditingController etAreaImprovement = TextEditingController();
  final ValueNotifier<int> resultSelColorCode = ValueNotifier<int>(0xFFFFFFFF);
  FileInfoController fileInfoController = Get.put(FileInfoController());
  CategoryMasterController categoryMasterController = CategoryMasterController();
  ActivityController activityController = ActivityController();
  ActivityCategoryController categoryController = ActivityCategoryController();
  ActivityCategoryCheckPointController checkpointController = ActivityCategoryCheckPointController();
  UserController userController = Get.put(UserController());
  NcController ncController = Get.put(NcController());
  AuditController auditController = Get.put(AuditController());
  late List<AuditCheckpointResult> auditCheckpointResultList;
  final ImagePicker _picker = ImagePicker();
  bool isLoadingWatermark = false;
  bool isFound = false;

  @override
  void initState() {
    super.initState();
    auditCheckpointResultList = [
      AuditCheckpointResult(auditResult: "Pass", auditResultEnum: "PASS"),
      AuditCheckpointResult(auditResult: "NC", auditResultEnum: "NC"),
      AuditCheckpointResult(auditResult: "NA", auditResultEnum: "NA"),
    ];
    WidgetsBinding.instance.addPostFrameCallback((_) async{
      var preFilledValue = await AuditDetailDao().getByActivityCategoryIdAndResults(auditController.activeAuditCycleDateModel.value!.intId!, int.parse(widget.selCategoryId), ['All']);
      AuditDetail? foundItem;
      if (preFilledValue.isNotEmpty){
        preFilledValue.forEach((e){
          if (e.activityCategoryCheckPointId == int.parse(widget.selCheckPointId) && e.result!.isNotEmpty){
            isFound = true;
            foundItem = e;
          }
        });
        if(isFound) {
          etExtraComments.text = foundItem!.observation!;
          etAreaImprovement.text = foundItem!.areaOfImprovement!;
          auditCheckpointResultList.forEach((e) {
            if (e.auditResultEnum.toLowerCase() == foundItem!.result!.toLowerCase()) {
              e.isSelected = true;
            }
          });
          setState(() {

          });
        }
      }
      await auditController.getActiveAuditList(buildingId:widget.selectedLocation1);
    });


  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: widget.selCategoryName,
        showBackButton: true,
      ),
      backgroundColor: Colors.grey.shade100,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextLabelMedium(
             labelText: widget.selCheckPointName,
            ),
            vSpacer(6),
            Card(
              elevation: 3,
              shadowColor: Colors.grey.shade200,
              color: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          "Status Assessment",
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),

                        CustomSpacers.width8,

                        isFound ? Icon(Icons.check_circle_outline, color: Colors.green, size: 20,) : SizedBox.shrink()
                      ],
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: auditCheckpointResultList.map((e) {
                        final isSelected = e.isSelected;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () {
                              for (var item in auditCheckpointResultList) {
                                item.isSelected = false;
                                print("item.isSelected>>> ${item.isSelected}");
                              }
                              e.isSelected = true;

                              print("e.isSelected>>> ${e.isSelected}");

                              if (e.auditResultEnum == "PASS") {
                                resultSelColorCode.value = 0xFFDCFCE7;
                              } else if (e.auditResultEnum == "NC") {
                                resultSelColorCode.value = 0xFFFEE2E2;
                              } else if (e.auditResultEnum == "NA") {
                                resultSelColorCode.value = 0xFFF1F5F9;
                              }

                              setState(() {});
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              margin: const EdgeInsets.symmetric(horizontal: 6),
                              padding: const EdgeInsets.symmetric(
                                  vertical: 12, horizontal: 14),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Theme.of(context).primaryColor
                                    : Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isSelected
                                      ? Colors.transparent
                                      : Colors.grey.shade400,
                                ),
                                boxShadow: isSelected
                                    ? [
                                  BoxShadow(
                                    color: Theme.of(context)
                                        .primaryColor
                                        .withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  )
                                ]
                                    : [],
                              ),
                              child: Center(
                                child: Text(
                                  e.auditResult,
                                  style:
                                  Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.black87,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 20),
                    const TextLabelMedium(labelText: "Observations"),
                    const SizedBox(height: 6),
                    TextFieldPrimaryV2(
                      controller: etExtraComments,
                      hint: "Add observations",
                      isLabelNeeded: false,
                      onChanged: (v){
                        setState(() {
                        });
                      },
                      maxLines: 3,
                    ),
                    const SizedBox(height: 20),
                    TextFieldPrimaryV2(
                      controller: etAreaImprovement,
                      hint: "Describe area of improvement",
                      label: "Area of Improvement",
                      maxLines: 2,
                    ),
                    CustomSpacers.height12,
                    FutureBuilder<List<AuditFileInfoModel>?>(
                      future: AuditFileInfoDao().getByAuditAndCheckPoint(auditController.activeAuditCycleDateModel.value!.intId!, int.parse(widget.selCheckPointId)), // only one !
                      builder: (BuildContext context, AsyncSnapshot<List<AuditFileInfoModel>?> snapshot) {
                        return snapshot.hasData ?  ListView.builder(
                          shrinkWrap: true,
                          physics: const ClampingScrollPhysics(),
                          itemCount: snapshot.data!.length,
                          itemBuilder: (context, position){
                            return Container(
                              padding: const EdgeInsets.only(left: 12, right: 12, top: 12, bottom: 4),
                              margin: EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  InkWell(
                                    onTap: (){
                                      Get.to(FullScreenImageView(
                                        cdnUrl: snapshot.data![position].cdnUrl,
                                        filePath: snapshot.data![position].filePath,
                                      ));
                                    },
                                    child: Stack(
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(6),
                                          child: Image.file(
                                            File(snapshot.data![position].filePath,),
                                            width: 80,
                                            height: 80,
                                            fit: BoxFit.cover,
                                          ),
                                        ),

                                        Positioned.fill(child: Center(child: Container(
                                            height: 25,
                                            width: 25,
                                            decoration: BoxDecoration(
                                                borderRadius: BorderRadius.circular(15),
                                                color: Colors.black.withOpacity(0.3)
                                            ),
                                            child: Icon(CupertinoIcons.eye, color: Colors.white, size: 16,))))
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text("${snapshot.data![position].fileName}", style: TextStyle(fontWeight: FontWeight.bold)),
                                        CustomSpacers.height4,
                                        Text("Size: ${snapshot.data![position].readableSize}", style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                            fontSize: 12,
                                            color: Colors.grey
                                        ),),
                                        CustomSpacers.height4,
                                        Text("Captured by: ${snapshot.data![position].capturedByName}", style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                            fontSize: 12,
                                            color: Colors.grey
                                        ),),
                                        CustomSpacers.height4,

                                        Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Container(
                                              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                                              decoration: BoxDecoration(
                                                color: Colors.green.shade50,
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                              child: Text("Image",
                                                style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                                    fontSize: 14,
                                                    color: Colors.green
                                                ),
                                              ),
                                            ),
                                            // SizedBox(width: 8),

                                          ],
                                        ),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text("ID:${snapshot.data![position].sembastId}, Date: ${DateFormat("dd MMM, yyyy").format(snapshot.data![position].createdDate)}",
                                                style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                                    fontSize: 12,
                                                    color: Colors.grey
                                                ),
                                              ),
                                            ),

                                            IconButton(onPressed: () {
                                              Get.dialog(
                                                  GestureDetector(
                                                    onTap: (){
                                                      Get.back();
                                                    },
                                                    child: Container(
                                                      color: Colors.black.withOpacity(0.4),
                                                      child: Center(
                                                        child: Container(
                                                          height: 150,
                                                          padding: EdgeInsets.all(16),
                                                          width: Get.width * 0.8,
                                                          decoration: BoxDecoration(
                                                              color: Colors.white,
                                                              borderRadius: BorderRadius.circular(12)
                                                          ),
                                                          child: Column(
                                                            children: [

                                                              Text("Delete this file?",
                                                                style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                                                  fontSize: 22,
                                                                ),
                                                              ),

                                                              CustomSpacers.height14,

                                                              Spacer(),

                                                              Row(
                                                                children: [
                                                                  Expanded(child: Container(
                                                                      height: 35,
                                                                      child: BorderButtonV2Medium(onTap: (){
                                                                        Get.back();
                                                                      }, buttonText: "Cancel"))),

                                                                  CustomSpacers.width16,

                                                                  Expanded(child: Container(
                                                                      height: 35,
                                                                      child: PrimaryButtonV2Medium(onTap: () async{
                                                                        Get.back();
                                                                        await AuditFileInfoDao().delete(snapshot.data![position]);
                                                                        setState(() {});
                                                                      }, buttonText: "Delete")))
                                                                ],
                                                              )

                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  )
                                              );
                                            }, icon: Icon(CupertinoIcons.delete, color: Colors.redAccent, size: 18,)),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),

                                ],
                              ),
                            );
                          },
                        ) : SizedBox.shrink();
                      },
                    ),
                    const SizedBox(height: 24),
                    for (final e in auditCheckpointResultList)
                      if (e.isSelected)
                        if (e.auditResultEnum == "PASS") ...[
                          _buildButtonRow(
                            context,
                            leftText: "Add Photo",
                            leftIcon: CupertinoIcons.camera,
                            rightText: "Save",
                            rightIcon: Icons.save,
                            onRightTap: () async{
                              // List<AuditFileInfoModel> fileList = await AuditFileInfoDao().getByAuditAndCheckPoint(auditController.activeAuditCycleDateModel.value!.intId!, int.parse(widget.selCheckPointId));
                              print("called");
                              // if (fileList.isNotEmpty){
                                saveCheckpointAssessment(
                                    result: e.auditResultEnum
                                );
                              // }else{
                              //   ShowMessages().showSnackBarRed('', 'Image is required');
                              // }

                            },
                          )
                        ]
                        else if (e.auditResultEnum == "NC") ...[
                          _buildButtonRow(
                            context,
                            leftText: "Add Photo",
                            leftIcon: CupertinoIcons.camera,
                            rightText: "Create NC",
                            rightIcon: Icons.error_outline,
                            onRightTap: () async{
                              if (!isFound){
                                List<AuditFileInfoModel> fileList = await AuditFileInfoDao().getByAuditAndCheckPoint(auditController.activeAuditCycleDateModel.value!.intId!, int.parse(widget.selCheckPointId));
                                if (fileList.isNotEmpty){
                                  var ncId = await ncController.addNc(Nc(
                                    projectId: Get.put(ProjectController()).selectedProject.value!.sembastId!,
                                    projectBuildingTowerId: int.parse(widget.selectedLocation1),
                                    projectFloorLevelId: int.parse(widget.selectedLocation2),
                                    projectAreaId: int.parse(widget.selectedLocation3),
                                    activityId: int.parse(widget.selActivityId),
                                    activityCategoryId: int.parse(widget.selCategoryId),
                                    activityCategoryCheckPointId: int.parse(widget.selCheckPointId),
                                    lastUpdatedByUserName:PreferenceManager().getName(),
                                    observation: etExtraComments.text.trim().toString(),
                                    assignedTo: PreferenceManager().getUserId(),
                                    checkerId: userController.currentUserRole.value == "CHECKER" ? PreferenceManager().getUserId() : null,
                                    makerId: null,
                                    nc_status: NcConstants.NC_STATUS_NEW,
                                    ncCreatedDate: DateTime.now(),
                                    location4: widget.selectedLocation4 != null ? int.parse(widget.selectedLocation4!) : 0,
                                    estimatedDate: int.parse(widget.estimatedDays!),
                                    createdBy: PreferenceManager().getUserId(),
                                    updated_by: PreferenceManager().getUserId(),
                                    tradeId: int.parse(widget.selTradeId),
                                    audit_id: auditController.activeAuditCycleDateModel.value!.intId!,
                                    audit_checkpoint_id: int.parse(widget.selCheckPointId),
                                    isSynced: false,
                                  ));
                                  print("ncId>>> $ncId");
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

                                  saveCheckpointAssessment(
                                      result: e.auditResultEnum,
                                    ncId: ncId
                                  );
                                  CustomNavigator.pushTo("${Routes.NC_REVIEW_DETAIL}?ncId=${ncId}");
                                }else{
                                  ShowMessages().showSnackBarRed('', 'Image is required');
                                }
                              }else{
                                ShowMessages().showSnackBarRed('', 'Nc already created');
                              }



                            },
                          )
                        ]
                        else ...[
                           PrimaryButtonV2Medium(
                               onTap: () {
                                 saveCheckpointAssessment(
                                     result: e.auditResultEnum
                                 );
                               },
                               prefixIcon: const Icon(Icons.save),
                               buttonText: "Save"
                           )

                            // Center(
                            //   child: ElevatedButton.icon(
                            //     onPressed: etExtraComments.text.trim().isNotEmpty?() {
                            //       saveCheckpointAssessment(
                            //           result: e.auditResultEnum
                            //       );
                            //     }:null,
                            //     icon: const Icon(Icons.save),
                            //     label: const Text("Save"),
                            //     style: ElevatedButton.styleFrom(
                            //       minimumSize: const Size(double.infinity, 48),
                            //       shape: RoundedRectangleBorder(
                            //           borderRadius: BorderRadius.circular(10)),
                            //     ),
                            //   ),
                            // )
                          ],

                    CustomSpacers.height8,




                  ],
                ),
              ),
            )

          ],
        ),
      ),
    );
  }

  Future<File> addTimestamp(File imageFile) async {
    // Read image
    final bytes = await imageFile.readAsBytes();
    img.Image original = img.decodeImage(bytes)!;

    // Create timestamp
    final String timestamp = "${DateFormat('dd-MM-yyyy HH:mm:ss').format(DateTime.now())} \nCaptured by ${PreferenceManager().getName()}";
    original = img.copyResize(original, width: 1080); // downscale
    // Draw text using built-in font
    img.drawString(
        original,
        timestamp,
        font: img.arial24,
        x: 10,
        y: 10,
        color: img.ColorFloat32.rgb(204, 204, 0)
    );

    // Save back to file
    final Uint8List newBytes = Uint8List.fromList(img.encodeJpg(original));
    final File stampedFile = File(imageFile.path)..writeAsBytesSync(newBytes);
    return stampedFile;
  }


  Future<void> _openCameraAndEdit() async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (BuildContext ctx) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text("Take a Photo"),
                onTap: () async {
                  Navigator.pop(ctx);
                  await _pickAndEditImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text("Choose from Gallery"),
                onTap: () async {
                  Navigator.pop(ctx);
                  await _pickAndEditImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickAndEditImage(ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(source: source);

    if (pickedFile != null) {
      var imageFile = File(pickedFile.path);

      setState(() {
        isLoadingWatermark = true;
      });

      // ✅ Add timestamp watermark for both camera and gallery
      imageFile = await addTimestamp(imageFile);

      setState(() {
        isLoadingWatermark = false;
      });

      // ✅ Open the image editor
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ProImageEditor.file(
            imageFile,
            callbacks: ProImageEditorCallbacks(
              onImageEditingComplete: (Uint8List editedImage) async {
                final Directory appDir = await getApplicationDocumentsDirectory();
                final String timestamp =
                DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
                final String filePath = '${appDir.path}/PRML_$timestamp.jpg';
                final String fileName = 'PRML_$timestamp.jpg';

                final File savedFile =
                await File(filePath).writeAsBytes(editedImage);

                final int fileSize = await savedFile.length();
                final String sizeOfFile = readableSize(fileSize);
                final DateTime now = DateTime.now();

                var id = await AuditFileInfoDao().insert(AuditFileInfoModel(
                  auditId: auditController.activeAuditCycleDateModel.value!.intId!,
                  checkPointId: int.parse(widget.selCheckPointId),
                  filePath: savedFile.path,
                  cdnUrl: '',
                  fileName: fileName,
                  fileSize: fileSize,
                  readableSize: sizeOfFile,
                  createdDate: now,
                  capturedByName: PreferenceManager().getName(),
                  capturedById: PreferenceManager().getUserId(),
                ));

                print("✅ Added checkpoint photo with id $id");

                if (mounted) {
                  Navigator.pop(context);
                  // ScaffoldMessenger.of(context).showSnackBar(
                  //   SnackBar(
                  //       content:
                  //       Text("Saved audit image at: ${savedFile.path}")),
                  // );
                  setState(() {});
                }
              },
            ),
          ),
        ),
      );
    }
  }


  // Future<void> _openCameraAndEdit() async {
  //   final XFile? photo = await _picker.pickImage(source: ImageSource.camera);
  //
  //   if (photo != null) {
  //     var imageFile = File(photo.path);
  //
  //     setState(() {
  //       isLoadingWatermark = true;
  //     });
  //     // 🔴 Add timestamp before opening editor
  //     imageFile = await addTimestamp(imageFile);
  //
  //     setState(() {
  //       isLoadingWatermark = false;
  //     });
  //     Navigator.push(
  //       context,
  //       MaterialPageRoute(
  //         builder: (context) => ProImageEditor.file(
  //           imageFile,
  //           callbacks: ProImageEditorCallbacks(
  //             onImageEditingComplete: (Uint8List editedImage) async {
  //               final Directory appDir = await getApplicationDocumentsDirectory();
  //               final String timestamp =
  //               DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
  //               final String filePath = '${appDir.path}/PRML_$timestamp.jpg';
  //               final String fileName = 'PRML_$timestamp.jpg';
  //
  //               final File savedFile =
  //               await File(filePath).writeAsBytes(editedImage);
  //
  //               final int fileSize = await savedFile.length();
  //               final String sizeOfFile = readableSize(fileSize);
  //               final DateTime now = DateTime.now();
  //
  //               var id = await AuditFileInfoDao().insert(AuditFileInfoModel(
  //                   auditId: int.parse(widget.auditId),
  //                   checkPointId: int.parse(widget.selCheckPointId),
  //                   filePath: savedFile.path,
  //                   cdnUrl: '',
  //                   fileName: fileName,
  //                   fileSize: fileSize,
  //                   readableSize: sizeOfFile,
  //                   createdDate: now,
  //                   capturedByName: PreferenceManager().getName(),
  //                   capturedById: PreferenceManager().getUserId()
  //               ));
  //
  //               print("added checkpoint photo with id $id");
  //
  //               // if (widget.mediaUpdated != null) {
  //               //   widget.mediaUpdated!();
  //               // }
  //
  //               if (mounted) {
  //                 Navigator.pop(context);
  //                 ScaffoldMessenger.of(context).showSnackBar(
  //                   SnackBar(content: Text("Saved audit image at: ${savedFile.path}")),
  //                 );
  //                 setState(() {});
  //               }
  //             },
  //           ),
  //         ),
  //       ),
  //     );
  //   }
  // }

  String readableSize(int? bytes) {
    if (bytes == null) return "";
    const kb = 1024;
    const mb = kb * 1024;
    if (bytes >= mb) {
      return "${(bytes / mb).toStringAsFixed(2)} MB";
    } else if (bytes >= kb) {
      return "${(bytes / kb).toStringAsFixed(2)} KB";
    } else {
      return "$bytes B";
    }
  }

  Widget _buildButtonRow(
      BuildContext context, {
        required String leftText,
        required IconData leftIcon,
        required String rightText,
        required IconData rightIcon,
        VoidCallback? onRightTap,
      }) {
    return Row(
      children: [
        Expanded(
          child:  BorderButtonV2Medium(
            onTap: (){
              _openCameraAndEdit();
            },
            prefixIcon: Icon(leftIcon, color: Theme.of(context).primaryColor),
            buttonText: leftText,
          )
        ),
        const SizedBox(width: 12),
        Expanded(
          child: PrimaryButtonV2Medium(
            onTap: rightText=="Create NC"?etExtraComments.text.trim().isNotEmpty?onRightTap!:null:onRightTap!,
            prefixIcon: Icon(rightIcon, color: Colors.white),
            buttonText: rightText,
          )

        ),
      ],
    );
  }

  void saveCheckpointAssessment({result,ncId}) async{
    try {
      AuditDetail? model = await AuditDetailDao().getByAuditAndCheckPoint(
          auditController.activeAuditCycleDateModel.value!.intId!,
          int.parse(widget.selCheckPointId));
      if (model != null) {
        model.isSynced = false;
        model.auditId = auditController.activeAuditCycleDateModel.value!.intId!;
        model.activityCategoryCheckPointId = int.parse(widget.selCheckPointId);
        model.areaOfImprovement = etAreaImprovement.text.trim();
        model.updatedDate = DateTime.now().toIso8601String();
        model.createdBy = PreferenceManager().getUserId();
        model.updatedBy = PreferenceManager().getUserId();
        model.createdDate = DateTime.now().toIso8601String();
        model.observation = etExtraComments.text.trim();
        model.activityCategoryId = int.parse(widget.selCategoryId);
        model.ncId = ncId??0;
        model.result = result;
        var id =  await AuditDetailDao().update(model);
        print("responseId>>> $id");
      } else {
        print("Audit detail item not found for id ${auditController
            .activeAuditCycleDateModel.value!.intId!}");
        AuditDetail? model = AuditDetail(
            auditId: auditController.activeAuditCycleDateModel.value!.intId!,
            isSynced: false);
        model.isSynced = false;
        model.auditId = auditController.activeAuditCycleDateModel.value!.intId!;
        model.activityCategoryCheckPointId = int.parse(widget.selCheckPointId);
        model.areaOfImprovement = etAreaImprovement.text.trim();
        model.updatedDate = DateTime.now().toIso8601String();
        model.createdBy = PreferenceManager().getUserId();
        model.updatedBy = PreferenceManager().getUserId();
        model.createdDate = DateTime.now().toIso8601String();
        model.observation = etExtraComments.text.trim();
        model.ncId = ncId??0;
        model.activityCategoryId = int.parse(widget.selCategoryId);
        model.result = result;
        var id =  await AuditDetailDao().insert(model);
      }
      if (result == "PASS" || result == "NA") {
        CustomNavigator.pop(result: result);
      }
    }catch(e){
    }
  }

}

// ---------- Model ----------
class AuditCheckpointResult {
  String auditResult;
  String auditResultEnum;
  bool isSelected;
  AuditCheckpointResult({
    required this.auditResult,
    required this.auditResultEnum,
    this.isSelected = false,
  });
}
