import 'package:primal_app/Database/Model/FileInfoModel.dart';
import 'package:primal_app/Database/Service/AppDatabase.dart';
import 'package:sembast/sembast.dart';

class FileInfoDao {
  static const String STORE_NAME = 'tbl_file_info';
  final _store = intMapStoreFactory.store(STORE_NAME);

  Future<Database> get _db async => await AppDatabase.instance.database;

  // Insert
  Future<int> insert(FileInfoModel file) async {
    return await _store.add(await _db, file.toMap());
  }

  // Update (by sembastId)
  Future<int> update(FileInfoModel file) async {
    final finder = Finder(filter: Filter.byKey(file.sembastId));
    return await _store.update(await _db, file.toMap(), finder: finder);
  }

  // Delete (by sembastId)
  Future<int> delete(FileInfoModel file) async {
    final finder = Finder(filter: Filter.byKey(file.sembastId));
    return await _store.delete(await _db, finder: finder);
  }

  // Get all
  Future<List<FileInfoModel>> getAll() async {
    final recordSnapshots = await _store.find(await _db);
    return recordSnapshots.map((snapshot) {
      final file = FileInfoModel.fromMap(snapshot.value);
      file.sembastId = snapshot.key;
      return file;
    }).toList();
  }

  // ✅ Get all files for a given ncId
  Future<List<FileInfoModel>> getByNcId(int ncId) async {
    final finder = Finder(filter: Filter.equals('nc_id', ncId));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final file = FileInfoModel.fromMap(snapshot.value);
      file.sembastId = snapshot.key;
      return file;
    }).toList();
  }

  // Get by sembastId
  Future<FileInfoModel?> getBySembastId(int sembastId) async {
    final recordSnapshot = await _store.record(sembastId).getSnapshot(await _db);

    if (recordSnapshot != null) {
      final file = FileInfoModel.fromMap(recordSnapshot.value);
      file.sembastId = recordSnapshot.key;
      return file;
    }
    return null;
  }

  // Get by file name
  Future<FileInfoModel?> getByFileName(String fileName) async {
    final finder = Finder(filter: Filter.equals('file_name', fileName));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    if (recordSnapshots.isNotEmpty) {
      final file = FileInfoModel.fromMap(recordSnapshots.first.value);
      file.sembastId = recordSnapshots.first.key;
      return file;
    }
    return null;
  }

  // ✅ Get files pending upload (cdnUrl empty or null)
  Future<List<FileInfoModel>> getPendingUploads() async {
    final finder = Finder(
      filter: Filter.or([
        Filter.equals('cdnUrl', ""),
        Filter.equals('cdnUrl', null),
      ]),
    );
    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final file = FileInfoModel.fromMap(snapshot.value);
      file.sembastId = snapshot.key;
      return file;
    }).toList();
  }

  // Delete all records
  Future<int> deleteAll() async {
    return await _store.delete(await _db);
  }
}
