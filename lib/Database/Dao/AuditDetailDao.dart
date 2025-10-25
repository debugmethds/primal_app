import 'package:primal_app/Database/Model/AuditDetail.dart';
import 'package:primal_app/Database/Service/AppDatabase.dart';
import 'package:sembast/sembast.dart';

class AuditDetailDao {
  static const String STORE_NAME = 'audit_details';
  final _store = intMapStoreFactory.store(STORE_NAME);

  Future<Database> get _db async => await AppDatabase.instance.database;

  // ✅ Insert
  Future<int> insert(AuditDetail model) async {
    return await _store.add(await _db, model.toMap());
  }

  // ✅ Update
  Future<int> update(AuditDetail model) async {
    final finder = Finder(filter: Filter.byKey(model.sembastId));
    return await _store.update(await _db, model.toMap(), finder: finder);
  }

  // ✅ Delete
  Future<int> delete(AuditDetail model) async {
    final finder = Finder(filter: Filter.byKey(model.sembastId));
    return await _store.delete(await _db, finder: finder);
  }

  // ✅ Get all
  Future<List<AuditDetail>> getAll() async {
    final recordSnapshots = await _store.find(await _db);

    return recordSnapshots.map((snapshot) {
      final model = AuditDetail.fromMap(snapshot.value);
      model.sembastId = snapshot.key;
      return model;
    }).toList();
  }

  // ✅ Get by server intId
  Future<AuditDetail?> getByServerId(int intId) async {
    final finder = Finder(filter: Filter.equals('intId', intId));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    if (recordSnapshots.isNotEmpty) {
      final model = AuditDetail.fromMap(recordSnapshots.first.value);
      model.sembastId = recordSnapshots.first.key;
      return model;
    }
    return null;
  }

  // ✅ Get by sembastId (local key)
  Future<AuditDetail?> getBySembastId(int sembastId) async {
    final recordSnapshot = await _store.record(sembastId).getSnapshot(await _db);

    if (recordSnapshot != null) {
      final model = AuditDetail.fromMap(recordSnapshot.value);
      model.sembastId = recordSnapshot.key;
      return model;
    }
    return null;
  }

  // ✅ Get the latest AuditDetail item by updated_date
  Future<AuditDetail?> getLatestByUpdatedDate() async {
    print("Fetching latest AuditDetail based on updated_date...");

    // Finder with sorting on 'updated_date' in descending order
    final finder = Finder(
      sortOrders: [SortOrder('updated_date', false)], // false = descending
      limit: 1, // We only need the latest one
    );

    final recordSnapshots = await _store.find(await _db, finder: finder);

    if (recordSnapshots.isNotEmpty) {
      final snapshot = recordSnapshots.first;
      final model = AuditDetail.fromMap(snapshot.value);
      model.sembastId = snapshot.key;
      print("Latest AuditDetail fetched with updated_date: ${snapshot.value['updated_date']}");
      return model;
    }

    print("No AuditDetail records found.");
    return null;
  }


  // ✅ Get by audit_id
  Future<List<AuditDetail>> getByAuditId(int auditId) async {
    final finder = Finder(filter: Filter.equals('audit_id', auditId));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final model = AuditDetail.fromMap(snapshot.value);
      model.sembastId = snapshot.key;
      return model;
    }).toList();
  }

  // ✅ Get all AuditDetails by audit_id and a list of results
  Future<List<AuditDetail>> getByAuditIdAndResults(int auditId, List<String> resultList) async {
    print("Fetching AuditDetails for auditId: $auditId with results: $resultList");

    // Base filter by audit_id
    final baseFilters = [Filter.equals('audit_id', auditId)];

    Filter finalFilter;

    if (resultList.isEmpty || resultList.contains('All')) {
      // Get all results for this audit (no filter on result)
      finalFilter = Filter.and(baseFilters);
    } else {
      // Add OR condition for multiple result values
      finalFilter = Filter.and([
        ...baseFilters,
        Filter.or(
          resultList.map((r) => Filter.equals('result', r)).toList(),
        ),
      ]);
    }

    final finder = Finder(filter: finalFilter);
    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final model = AuditDetail.fromMap(snapshot.value);
      model.sembastId = snapshot.key;
      return model;
    }).toList();
  }


  // ✅ Get by category_id
  Future<List<AuditDetail>> getByCategoryId(int categoryId) async {
    final finder = Finder(filter: Filter.equals('category_id', categoryId));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final model = AuditDetail.fromMap(snapshot.value);
      model.sembastId = snapshot.key;
      return model;
    }).toList();
  }

  // ✅ Get by activity_id
  Future<List<AuditDetail>> getByActivityId(int activityId) async {
    final finder = Finder(filter: Filter.equals('activity_id', activityId));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final model = AuditDetail.fromMap(snapshot.value);
      model.sembastId = snapshot.key;
      return model;
    }).toList();
  }

  // ✅ Get by audit_id and activity_id
  Future<List<AuditDetail>> getByAuditAndActivity(int auditId, int activityId) async {
    final finder = Finder(
      filter: Filter.and([
        Filter.equals('audit_id', auditId),
        Filter.equals('activity_id', activityId),
      ]),
    );
    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final model = AuditDetail.fromMap(snapshot.value);
      model.sembastId = snapshot.key;
      return model;
    }).toList();
  }

  // ✅ Get unsynced records
  Future<List<AuditDetail>> getUnsyncedRecords() async {
    final finder = Finder(filter: Filter.equals('intId', null));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final model = AuditDetail.fromMap(snapshot.value);
      model.sembastId = snapshot.key;
      return model;
    }).toList();
  }

  // ✅ Get single AuditDetail by audit_id and activity_category_check_point_id
  Future<AuditDetail?> getByAuditAndCheckPoint(int auditId, int checkPointId) async {
    print("Fetching single AuditDetail for auditId: $auditId, checkPointId: $checkPointId");

    final finder = Finder(
      filter: Filter.and([
        Filter.equals('audit_id', auditId),
        Filter.equals('activity_category_check_point_id', checkPointId),
      ]),
    );

    final recordSnapshots = await _store.find(await _db, finder: finder);

    if (recordSnapshots.isNotEmpty) {
      final model = AuditDetail.fromMap(recordSnapshots.first.value);
      model.sembastId = recordSnapshots.first.key;
      return model;
    }

    return null;
  }


  // ✅ Get by audit_id, activity_category_id, and activity_category_check_point_id
  Future<List<AuditDetail>> getByAuditCategoryAndCheckPoint(
      int auditId, int activityCategoryId, int checkPointId) async {
    print(
        "Fetching AuditDetails for auditId: $auditId, activityCategoryId: $activityCategoryId, checkPointId: $checkPointId");

    final finder = Finder(
      filter: Filter.and([
        Filter.equals('audit_id', auditId),
        Filter.equals('activity_category_id', activityCategoryId),
        Filter.equals('activity_category_check_point_id', checkPointId),
      ]),
    );

    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final model = AuditDetail.fromMap(snapshot.value);
      model.sembastId = snapshot.key;
      return model;
    }).toList();
  }


  Future<List<AuditDetail>> getByActivityCategoryIdAndResults(
      int auditId, int activityCategoryId, List<String> resultList) async {
    print("Fetching AuditDetails for auditId: $auditId, activityCategoryId: $activityCategoryId, results: $resultList");

    // Always filter by audit_id and activity_category_id
    final baseFilters = [
      Filter.equals('audit_id', auditId),
      Filter.equals('activity_category_id', activityCategoryId),
    ];

    Filter finalFilter;

    if (resultList.isEmpty || resultList.contains('All')) {
      // No result filter (get all results for this audit & category)
      finalFilter = Filter.and(baseFilters);
    } else {
      // Add multiple result filters (Pass, NC, NA, etc.)
      finalFilter = Filter.and([
        ...baseFilters,
        Filter.or(
          resultList.map((r) => Filter.equals('result', r)).toList(),
        ),
      ]);
    }

    final finder = Finder(filter: finalFilter);
    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final model = AuditDetail.fromMap(snapshot.value);
      model.sembastId = snapshot.key;
      return model;
    }).toList();
  }





  // ✅ Count all records
  Future<int> getCount() async {
    final recordSnapshots = await _store.find(await _db);
    return recordSnapshots.length;
  }

  // ✅ Delete all
  Future<int> deleteAll() async {
    return await _store.delete(await _db);
  }
}
