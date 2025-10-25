import 'package:primal_app/Database/Model/AuditFileInfoModel.dart';
import 'package:primal_app/Database/Service/AppDatabase.dart';
import 'package:sembast/sembast.dart';

class AuditFileInfoDao {
  static const String STORE_NAME = 'tbl_audit_file_info';
  final _store = intMapStoreFactory.store(STORE_NAME);

  Future<Database> get _db async => await AppDatabase.instance.database;

  // ✅ Insert
  Future<int> insert(AuditFileInfoModel file) async {
    return await _store.add(await _db, file.toMap());
  }

  // ✅ Update (by sembastId)
  Future<int> update(AuditFileInfoModel file) async {
    final finder = Finder(filter: Filter.byKey(file.sembastId));
    return await _store.update(await _db, file.toMap(), finder: finder);
  }

  // ✅ Delete (by sembastId)
  Future<int> delete(AuditFileInfoModel file) async {
    final finder = Finder(filter: Filter.byKey(file.sembastId));
    return await _store.delete(await _db, finder: finder);
  }

  // ✅ Get all records
  Future<List<AuditFileInfoModel>> getAll() async {
    final recordSnapshots = await _store.find(await _db);
    return recordSnapshots.map((snapshot) {
      final file = AuditFileInfoModel.fromMap(snapshot.value);
      file.sembastId = snapshot.key;
      return file;
    }).toList();
  }

  // ✅ Get files by audit_id
  Future<List<AuditFileInfoModel>> getByAuditId(int auditId) async {
    final finder = Finder(filter: Filter.equals('auditId', auditId));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final file = AuditFileInfoModel.fromMap(snapshot.value);
      file.sembastId = snapshot.key;
      return file;
    }).toList();
  }

  // ✅ Get files by check_point_id
  Future<List<AuditFileInfoModel>> getByCheckPointId(int checkPointId) async {
    final finder = Finder(filter: Filter.equals('checkPointId', checkPointId));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final file = AuditFileInfoModel.fromMap(snapshot.value);
      file.sembastId = snapshot.key;
      return file;
    }).toList();
  }

  // ✅ Get files by audit_id and check_point_id
  Future<List<AuditFileInfoModel>> getByAuditAndCheckPoint(
      int auditId, int checkPointId) async {
    final finder = Finder(
      filter: Filter.and([
        Filter.equals('auditId', auditId),
        Filter.equals('checkPointId', checkPointId),
      ]),
    );

    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final file = AuditFileInfoModel.fromMap(snapshot.value);
      file.sembastId = snapshot.key;
      return file;
    }).toList();
  }

  // ✅ Get by sembastId
  Future<AuditFileInfoModel?> getBySembastId(int sembastId) async {
    final recordSnapshot = await _store.record(sembastId).getSnapshot(await _db);
    if (recordSnapshot != null) {
      final file = AuditFileInfoModel.fromMap(recordSnapshot.value);
      file.sembastId = recordSnapshot.key;
      return file;
    }
    return null;
  }

  // ✅ Get by file name
  Future<AuditFileInfoModel?> getByFileName(String fileName) async {
    final finder = Finder(filter: Filter.equals('file_name', fileName));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    if (recordSnapshots.isNotEmpty) {
      final file = AuditFileInfoModel.fromMap(recordSnapshots.first.value);
      file.sembastId = recordSnapshots.first.key;
      return file;
    }
    return null;
  }

  // ✅ Get pending uploads (cdnUrl is null or empty)
  Future<List<AuditFileInfoModel>> getPendingUploads() async {
    final finder = Finder(
      filter: Filter.or([
        Filter.equals('cdnUrl', ""),
        Filter.equals('cdnUrl', null),
      ]),
    );
    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final file = AuditFileInfoModel.fromMap(snapshot.value);
      file.sembastId = snapshot.key;
      return file;
    }).toList();
  }

  // ✅ Delete all records
  Future<int> deleteAll() async {
    return await _store.delete(await _db);
  }
}
