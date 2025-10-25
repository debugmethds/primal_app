import 'package:primal_app/Database/Model/ActivityCategoryCheckPoint.dart';
import 'package:primal_app/Database/Service/AppDatabase.dart';
import 'package:sembast/sembast.dart';


class ActivityCategoryCheckPointDao {
  static const String STORE_NAME = 'activity_category_check_points';
  final _store = intMapStoreFactory.store(STORE_NAME);

  Future<Database> get _db async => await AppDatabase.instance.database;

  // Insert
  Future<int> insert(ActivityCategoryCheckPoint checkPoint) async {
    return await _store.add(await _db, checkPoint.toMap());
  }

  // Update
  Future<int> update(ActivityCategoryCheckPoint checkPoint) async {
    final finder = Finder(filter: Filter.byKey(checkPoint.sembastId));
    return await _store.update(await _db, checkPoint.toMap(), finder: finder);
  }

  // Delete
  Future<int> delete(ActivityCategoryCheckPoint checkPoint) async {
    final finder = Finder(filter: Filter.byKey(checkPoint.sembastId));
    return await _store.delete(await _db, finder: finder);
  }

  // Get all
  Future<List<ActivityCategoryCheckPoint>> getAll() async {
    final recordSnapshots = await _store.find(await _db);

    return recordSnapshots.map((snapshot) {
      final checkPoint = ActivityCategoryCheckPoint.fromMap(snapshot.value);
      checkPoint.sembastId = snapshot.key;
      return checkPoint;
    }).toList();
  }

  // Get by server intId
  Future<ActivityCategoryCheckPoint?> getByServerId(int intId) async {
    final finder = Finder(filter: Filter.equals('intId', intId));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    if (recordSnapshots.isNotEmpty) {
      final checkPoint = ActivityCategoryCheckPoint.fromMap(recordSnapshots.first.value);
      checkPoint.sembastId = recordSnapshots.first.key;
      return checkPoint;
    }
    return null;
  }

  // Get by sembastId (record key)
  Future<ActivityCategoryCheckPoint?> getBySembastId(int sembastId) async {
    final recordSnapshot = await _store.record(sembastId).getSnapshot(await _db);

    if (recordSnapshot != null) {
      final checkPoint = ActivityCategoryCheckPoint.fromMap(recordSnapshot.value);
      checkPoint.sembastId = recordSnapshot.key; // ✅ assign the key as sembastId
      return checkPoint;
    }
    return null;
  }


  // Get all by activity_category_id
  Future<List<ActivityCategoryCheckPoint>> getByCategoryId(int categoryId) async {
    final finder = Finder(filter: Filter.equals('activity_category_id', categoryId));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final checkPoint = ActivityCategoryCheckPoint.fromMap(snapshot.value);
      checkPoint.sembastId = snapshot.key;
      return checkPoint;
    }).toList();
  }
}
