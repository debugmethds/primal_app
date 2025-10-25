import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:primal_app/Database/Controller/FileInfoController.dart';
import 'package:primal_app/Database/Controller/NcController.dart';
import 'package:primal_app/Database/Dao/AuditFileInfoDao.dart';
import 'package:primal_app/Database/Dao/NcDao.dart';
import 'package:primal_app/Database/Model/AuditFileInfoModel.dart';
import 'package:primal_app/Database/Model/FileInfoModel.dart';
import 'package:primal_app/Database/Model/Nc.dart';
import 'package:primal_app/NC/Pages/FullScreenImageView.dart';
import 'package:primal_app/ProjectStructure/AppTheme.dart';
import 'package:primal_app/ProjectStructure/BorderButtonV2Medium.dart';
import 'package:primal_app/ProjectStructure/Loader.dart';
import 'package:primal_app/ProjectStructure/PrimaryButtonV2Medium.dart';
import 'package:primal_app/ProjectStructure/ShowMessages.dart';
import 'package:primal_app/Utils/NcContants.dart';
import 'package:primal_app/Utils/PreferenceManager.dart';
import 'package:primal_app/Utils/ThemeConstant.dart';
import 'package:image/image.dart' as img;
import '../../ProjectStructure/BorderButtonV2.dart';
import '../../ProjectStructure/PrimaryButtonV2.dart';
import '../../ProjectStructure/Spacers.dart';
import 'package:get/get.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pro_image_editor/pro_image_editor.dart';
import 'package:path_provider/path_provider.dart'; // ✅ for app directory
import 'package:intl/intl.dart'; // optional, for unique timestamp names

class MediaPage extends StatefulWidget {
  final int ncId;
  final Function? mediaUpdated;
  const MediaPage({required this.ncId, this.mediaUpdated, super.key});

  @override
  State<MediaPage> createState() => _MediaPageState();
}

class _MediaPageState extends State<MediaPage> {

  NcController ncController = Get.put(NcController());
  FileInfoController fileInfoController = Get.put(FileInfoController());
  bool isLoadingWatermark = false;

  // Future<File> addWatermark(File imageFile, String userId) async {
  //   // Read file into image package
  //   final bytes = await imageFile.readAsBytes();
  //   img.Image original = img.decodeImage(bytes)!;
  //
  //   final String timestamp = DateFormat('dd-MM-yyyy HH:mm:ss').format(DateTime.now());
  //   final String watermarkText = "User: $userId | $timestamp";
  //
  //   // Draw text (bottom-left corner for example)
  //   img.drawString(
  //     original,
  //     "User: $userId | $timestamp",
  //     font: img.arial_24, // Only works if you downgrade to image: ^3.0.2
  //   );
  //
  //   // Encode back to file
  //   final Uint8List newBytes = Uint8List.fromList(img.encodeJpg(original));
  //   final File newFile = File(imageFile.path)..writeAsBytesSync(newBytes);
  //   return newFile;
  // }
  
  final ImagePicker _picker = ImagePicker();

  Future<void> _openCameraAndEdit() async {
    final XFile? photo = await _picker.pickImage(source: ImageSource.camera);

    if (photo != null) {
      var imageFile = File(photo.path);

      setState(() {
        isLoadingWatermark = true;
      });
      // 🔴 Add timestamp before opening editor
      imageFile = await addTimestamp(imageFile);

      setState(() {
        isLoadingWatermark = false;
      });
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

                fileInfoController.addFile(FileInfoModel(
                  ncId: widget.ncId,
                  filePath: savedFile.path,
                  cdnUrl: '',
                  fileName: fileName,
                  fileSize: fileSize,
                  readableSize: sizeOfFile,
                  createdDate: now,
                  capturedByName: PreferenceManager().getName(),
                  capturedById: PreferenceManager().getUserId()
                ));

                if (widget.mediaUpdated != null) {
                  widget.mediaUpdated!();
                }

                if (mounted) {
                  Navigator.pop(context);
                  // ScaffoldMessenger.of(context).showSnackBar(
                  //   SnackBar(content: Text("Saved at: ${savedFile.path}")),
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
  List<FileInfoModel> filesList = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async{
      print("NC ID for media page ${widget.ncId}");
      filesList = await fileInfoController.loadFilesByNcId(widget.ncId);
      setState(() {});
    });
  }


  @override
  Widget build(BuildContext context) {
    return isLoadingWatermark ? Loader() :Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Title
         Row(
          children: [
            const Icon(
              Icons.photo_library_outlined
            ),
            hSpacer(4),
            Text("Inspection Media",
              style: AppTheme.textThemeV2.titleMedium!.copyWith(
                  fontSize: 16,
              ),
            ),
          ],
        ),
        SizedBox(height: 12),

        InkWell(
          onTap: () async{

            Nc? nc = await NcDao().getBySembastId(widget.ncId);

            if (nc!.nc_status == NcConstants.NC_STATUS_CLOSED || nc!.nc_status == NcConstants.NC_STATUS_CONFIIRM_CLOSED || nc!.nc_status == NcConstants.NC_STATUS_IMCOMPLETE_CLOSED || nc!.nc_status == NcConstants.NC_STATUS_CONFIIRM_CLOSED){
              ShowMessages().showSnackBarRed('', 'Cannot capture image');
            }else{
              // ShowMessages().showSnackBarRed('', 'Nc status ${nc!.nc_status}');
              _openCameraAndEdit();

            }

          },
          child: Container(
            height: 45,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: ThemeConstant.COLOR_ENABLED.withOpacity(0.5))
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

                Icon(CupertinoIcons.camera, color: ThemeConstant.COLOR_ENABLED,),

                CustomSpacers.width12,

                Padding(
                  padding: const EdgeInsets.only(top: 2.0),
                  child: Text("Capture Image",
                    style: AppTheme.textThemeV2.titleMedium!.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: ThemeConstant.COLOR_ENABLED
                    ),
                  ),
                )
              ],
            ),
          ),
        ),

        SizedBox(height: 20),

        FutureBuilder<Nc?>(
          future: NcDao().getBySembastId(widget.ncId), // only one !
          builder: (BuildContext context, AsyncSnapshot<Nc?> snapshot) {
            return (snapshot.hasData && snapshot.data!.audit_id != null && snapshot.data!.audit_id! != 0 )
                ? getAuditFileListLayout(snapshot.data!.audit_id, snapshot.data!.audit_checkpoint_id) : ListView.builder(
              shrinkWrap: true,
              physics: const ClampingScrollPhysics(),
              itemCount: filesList.length,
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
                            cdnUrl: filesList[position].cdnUrl,
                            filePath: filesList[position].filePath,
                          ));
                        },
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Image.file(
                                File(filesList[position].filePath,),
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
                            Text("${filesList[position].fileName}", style: TextStyle(fontWeight: FontWeight.bold)),
                            CustomSpacers.height4,
                            Text("Size: ${filesList[position].readableSize}", style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                fontSize: 12,
                                color: Colors.grey
                            ),),
                            CustomSpacers.height4,
                            Text("Captured by: ${filesList[position].capturedByName}", style: AppTheme.textThemeV2.titleMedium!.copyWith(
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
                                  child: Text("ID:${filesList[position].sembastId}, Date: ${DateFormat("dd MMM, yyyy").format(filesList[position].createdDate)}",
                                    style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                        fontSize: 12,
                                        color: Colors.grey
                                    ),
                                  ),
                                ),

                                ncController.ncList.firstWhereOrNull((nc) => nc.sembastId == widget.ncId)?.nc_status! == NcConstants.NC_STATUS_NEW ? IconButton(onPressed: () {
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
                                                            // await fileInfoController.deleteFile(filesList[position]);
                                                            setState(() {});
                                                            await fileInfoController.deleteFile(filesList[position]);
                                                            filesList = await fileInfoController.loadFilesByNcId(widget.ncId);
                                                            setState(() {});
                                                            if (widget.mediaUpdated != null) widget.mediaUpdated!(); // optional: notify parent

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
                                }, icon: Icon(CupertinoIcons.delete, color: Colors.redAccent, size: 18,)) :  SizedBox.shrink(),
                              ],
                            ),
                          ],
                        ),
                      ),

                    ],
                  ),
                );
              },
            );
          },
        ),


        // Obx(()=>
        //
        // ),


      ],
    );
  }

  getAuditFileListLayout(auditId, checkpointId){
    return
    FutureBuilder<List<AuditFileInfoModel>?>(
      future: AuditFileInfoDao().getByAuditAndCheckPoint(auditId, checkpointId), // only one !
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
    );
  }

  Widget _mediaAction(IconData icon, String label, {bool border = false}) {
    return InkWell(
      onTap: (){
        _openCameraAndEdit();
      },
      child: Container(
        padding: EdgeInsets.all(12),
        width: 100,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: border ? Colors.deepOrange : Colors.grey.shade300, style: border ? BorderStyle.solid : BorderStyle.solid),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.black54),
            SizedBox(height: 6),
            Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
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
}
