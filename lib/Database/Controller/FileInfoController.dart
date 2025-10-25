import 'package:get/get.dart';
import 'package:primal_app/Database/Dao/FileInfoDao.dart';
import 'package:primal_app/Database/Model/FileInfoModel.dart';

class FileInfoController extends GetxController {
  final FileInfoDao _dao = FileInfoDao();

  /// Reactive list of files
  var files = <FileInfoModel>[].obs;

  /// Reactive loading flag
  var isLoading = false.obs;

  /// Load all files
  Future<void> loadAllFiles() async {
    isLoading.value = true;
    final list = await _dao.getAll();
    files.assignAll(list);
    isLoading.value = false;
  }

  /// Load files for a specific NC
  Future<List<FileInfoModel>> loadFilesByNcId(int ncId) async {
    isLoading.value = true;
    final list = await _dao.getByNcId(ncId);
    isLoading.value = false;
    return list;
  }

  /// Add a file
  Future<void> addFile(FileInfoModel file) async {
    final id = await _dao.insert(file);
    file.sembastId = id;
    files.add(file);
  }

  /// Update a file
  Future<void> updateFile(FileInfoModel file) async {
    await _dao.update(file);

    final index = files.indexWhere((f) => f.sembastId == file.sembastId);
    if (index != -1) {
      files[index] = file;
      files.refresh();
    }
  }

  /// Delete a file
  Future<void> deleteFile(FileInfoModel file) async {
    await _dao.delete(file);
    files.removeWhere((f) => f.sembastId == file.sembastId);
  }

  /// Delete all files
  Future<void> deleteAllFiles() async {
    await _dao.deleteAll();
    files.clear();
  }
}
