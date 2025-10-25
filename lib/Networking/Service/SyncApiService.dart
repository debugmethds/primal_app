import 'dart:convert';
import 'dart:developer' as developer;
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:primal_app/Database/Dao/AuditCycleDao.dart';
import 'package:primal_app/Database/Dao/AuditDetailDao.dart';
import 'package:primal_app/Database/Dao/FileInfoDao.dart';
import 'package:primal_app/Database/Dao/NcChainDao.dart';
import 'package:primal_app/Database/Dao/NcNoteDao.dart';
import 'package:primal_app/Database/Model/AuditCycleModel.dart';
import 'package:primal_app/Database/Model/AuditDetail.dart';
import 'package:primal_app/Database/Model/FileInfoModel.dart';
import 'package:primal_app/Database/Model/Nc.dart';
import 'package:primal_app/Database/Model/NcChain.dart';
import 'package:primal_app/Database/Model/NcNote.dart';
import 'package:primal_app/Networking/Core/ApiService.dart';
import 'package:primal_app/Networking/Core/GetDio.dart';
import 'package:primal_app/Networking/Exception/ApiExceptionHandler.dart';
import 'package:primal_app/Networking/Exception/ExceptionHandler.dart';
import 'package:primal_app/Utils/ApiEndPoints.dart';
import 'package:primal_app/Utils/CustomResponseModel.dart';
import 'package:primal_app/Utils/PreferenceManager.dart';

// Import all your DAOs
import 'package:primal_app/Database/Dao/UserDao.dart';
import 'package:primal_app/Database/Dao/UserRoleDao.dart';
import 'package:primal_app/Database/Dao/UserRoleMasterDao.dart';
import 'package:primal_app/Database/Dao/ProjectDao.dart';
import 'package:primal_app/Database/Dao/ProjectBuildingTowerDao.dart';
import 'package:primal_app/Database/Dao/ProjectFloorLevelDao.dart';
import 'package:primal_app/Database/Dao/ProjectAreaDao.dart';
import 'package:primal_app/Database/Dao/ActivityDao.dart';
import 'package:primal_app/Database/Dao/ActivityCategoryDao.dart';
import 'package:primal_app/Database/Dao/ActivityCategoryCheckPointDao.dart';
import 'package:primal_app/Database/Dao/CategoryMasterDao.dart';
import 'package:primal_app/Database/Dao/NcDao.dart';

class SyncApiService {

  var dio = GetDio().getDio();

  final ApiService _api = ApiService();
  final prefServices = PreferenceManager();

  Future<dynamic> syncAllData({String? lastSync}) async {
    try {
      String lastSyncDate = await prefServices.getLastSync();
      print("Sending lastSync $lastSyncDate");
      dio.options.headers["userId"] = PreferenceManager().getUserId();
      dio.options.headers["token"] = PreferenceManager().getToken();
      print("dio params ${dio.options.headers}");
      var postParams = {
        "lastSync": lastSync ?? "",
      };

      Response response = await dio.post(
        ApiEndPoints.syncAllEndPoint,
        data: postParams,
        options: Options(
          contentType: Headers.formUrlEncodedContentType, // <-- important
          headers: {
            "userId": PreferenceManager().getUserId(),
            "token": PreferenceManager().getToken(),
          },
        ),
      );

      // print("pull data from server response .... ${response.data}");
      developer.log(jsonEncode(response.data), name: 'pull data response');
      return CustomResponseModel(
        message: response.data["message"],
        data: response.data["data"],
        status: response.data["status"],
        error: response.data["error"],
      );
    } catch (e) {
      return ExceptionHandler.handleException(e);
    }
  }



  Future<CustomResponseModel> pushPendingFiles() async {
    try {
      final fileDao = FileInfoDao();
      final pendingFiles = await fileDao.getPendingUploads();

      print("⬆️ Found ${pendingFiles.length} pending files to upload...");

      for (final file in pendingFiles) {
        try {
          final formData = FormData.fromMap({
            "ncId": file.ncId.toString(),
            "filePath": file.filePath, // optional, for server reference
            "fileName": file.fileName,
            "fileSize": file.fileSize.toString(),
            "readableSize": file.readableSize,
            "createdDate": file.createdDate.toIso8601String(),
            // actual file binary
            "ncList": await MultipartFile.fromFile(
              file.filePath,
              filename: file.fileName,
            ),
          });

          final Response response = await dio.post(
            ApiEndPoints.pushImagesEndPoint,
            data: formData,
            options: Options(
                contentType: "multipart/form-data",
              headers: {
                "userId": PreferenceManager().getUserId(),
                "token": PreferenceManager().getToken(),
              },
            ),
          );

          if (response.data["status"] == true &&
              response.data["data"]["cdnUrl"] != null) {
            final updatedFile = FileInfoModel(
              sembastId: file.sembastId,
              ncId: file.ncId,
              filePath: file.filePath,
              cdnUrl: response.data["data"]["cdnUrl"], // 🔹 new CDN URL
              fileName: file.fileName,
              fileSize: file.fileSize,
              readableSize: file.readableSize,
              createdDate: file.createdDate,
              capturedById: file.capturedById,
              capturedByName: file.capturedByName
            );

            // update local DB
            await fileDao.update(updatedFile);

            print("✅ Uploaded ${file.fileName}, cdnUrl=${updatedFile.cdnUrl}");
          } else {
            print("⚠️ Upload response did not contain cdnUrl for ${file.fileName}");
          }
        } catch (e) {
          print("❌ Failed to upload ${file.fileName}: $e");
        }
      }

      return CustomResponseModel(
        message: "File sync completed",
        data: null,
        status: 200,
        error: false,
      );
    } on DioError catch (e) {
      return ApiExceptionHandler.handle(e);
    }
  }


  /// 🔹 Push all local data from DAOs to server
  Future<CustomResponseModel> pushAllData() async {
    try {
      // Collect data from DAOs
      final users = await UserDao().getAll();
      final roles = await UserRoleDao().getAll();
      final roleMasters = await UserRoleMasterDao().getAll();
      final projects = await ProjectDao().getAll();
      final towers = await ProjectBuildingTowerDao().getAll();
      final floors = await ProjectFloorLevelDao().getAll();
      final areas = await ProjectAreaDao().getAll();
      final activities = await ActivityDao().getAll();
      final categories = await ActivityCategoryDao().getAll();
      final checkpoints = await ActivityCategoryCheckPointDao().getAll();
      final catMasters = await CategoryMasterDao().getAll();
      var ncs = await NcDao().getAllExcludingNew();
      var ncChains = await NcChainDao().getAll();
      var ncNotes = await NcNoteDao().getAll();
      var auditDetails = await AuditDetailDao().getAll();
      var auditCycle = await AuditCycleDao().getAll();
      print("ncs for payload ${ncs.length}");


      // refactoring non synced data
      List<Nc> ncsTemp = [];
      ncs.forEach((e){
        if (e.isSynced == false){
          ncsTemp.add(e);
        }
      });

      List<NcChain> ncChainTempList = [];
      ncChains.forEach((e){
        if (e.isSynced == false){
          ncChainTempList.add(e);
        }
      });

      List<AuditDetail> auditDetailTempList = [];
      auditDetails.forEach((e){
        if (e.isSynced == false){
          auditDetailTempList.add(e);
        }
      });

      List<NcNote> noteTempList = [];
      ncNotes.forEach((e){
        if (e.isSynced == false){
          noteTempList.add(e);
        }
      });

      List<AuditCycle> auditCycleTempList = [];
      auditCycle.forEach((e){
        if (e.isSynced == false){
          auditCycleTempList.add(e);
        }
      });

       ncs = ncsTemp;
       ncChains = ncChainTempList;
       auditDetails = auditDetailTempList;
       ncNotes = noteTempList;
       auditCycle = auditCycleTempList;

      // Build payload
      final payload = {
        // "tbl_users": users.map((e) => e.toMap()).toList(),
        // "tbl_user_roles": roles.map((e) => e.toMap()).toList(),
        // "tbl_user_role_master": roleMasters.map((e) => e.toMap()).toList(),
        // "tbl_projects": projects.map((e) => e.toMap()).toList(),
        // "tbl_project_building_tower": towers.map((e) => e.toMap()).toList(),
        // "tbl_project_floor_level": floors.map((e) => e.toMap()).toList(),
        // "tbl_project_area": areas.map((e) => e.toMap()).toList(),
        // "tbl_activity": activities.map((e) => e.toMap()).toList(),
        // "tbl_activity_category": categories.map((e) => e.toMap()).toList(),
        // "tbl_activity_category_check_point":
        // checkpoints.map((e) => e.toMap()).toList(),
        // "tbl_category_master": catMasters.map((e) => e.toMap()).toList(),
        "tbl_nc": ncs.map((e) => e.toMap()).toList(),
        "tbl_nc_chain": ncChains.map((e) => e.toMap()).toList(),
        "tbl_nc_note": ncNotes.map((e) => e.toMap()).toList(),
        "tbl_audit_details": auditDetails.map((e) => e.toMap()).toList(),
        "tbl_audit_cycle": auditCycle.map((e) => e.toMap()).toList(),
      };

      print("⬆️ Sending ${payload.length} tables to server...");
      debugPrint("payload is ${jsonEncode(payload)}");
      developer.log(jsonEncode(payload), name: 'payload logger');

      // Send to server
      final Response response = await _api.post(
        ApiEndPoints.pushAllEndPoint, // define in ApiEndPoints
        jsonEncode(payload),
        options: Options(
          headers: {
            "userId": PreferenceManager().getUserId(),
            "token": PreferenceManager().getToken(),
          },
        ),
      );

      if (response.data is Map) {
        CustomResponseModel responseModel = CustomResponseModel.fromMap(response.data as Map);
        if (responseModel.status == 200 && responseModel.error == false){
          // marking ncs as synced
          ncs.forEach((e) async{
            Nc nc = e;
            nc.isSynced = true;
            await NcDao().update(nc);
          });

          // marking nc chain items as synced
          ncChains.forEach((e) async{
            NcChain ncChain = e;
            ncChain.isSynced = true;
            await NcChainDao().update(ncChain);
          });

          ncNotes.forEach((e) async{
            NcNote ncNote = e;
            ncNote.isSynced = true;
            await NcNoteDao().update(ncNote);
          });

          auditDetails.forEach((e) async{
            AuditDetail auditDetail = e;
            auditDetail.isSynced = true;
            await AuditDetailDao().update(auditDetail);
          });

          auditCycle.forEach((e) async{
            AuditCycle auditCycle = e;
            auditCycle.isSynced = true;
            await AuditCycleDao().update(auditCycle);
          });
        }
        return responseModel;
      }

      return CustomResponseModel(
        message: 'Invalid push response',
        data: null,
        status: response.statusCode,
        error: true,
      );
    } on DioError catch (e) {
      return ApiExceptionHandler.handle(e);
    }
  }
}
