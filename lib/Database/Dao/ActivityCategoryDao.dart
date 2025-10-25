import 'package:primal_app/Database/Model/ActivityCategory.dart';
import 'package:primal_app/Database/Service/AppDatabase.dart';
import 'package:sembast/sembast.dart';


class ActivityCategoryDao {
  static const String STORE_NAME = 'activity_categories';
  final _store = intMapStoreFactory.store(STORE_NAME);

  Future<Database> get _db async => await AppDatabase.instance.database;

  // Insert
  Future<int> insert(ActivityCategory category) async {
    return await _store.add(await _db, category.toMap());
  }

  // Update
  Future<int> update(ActivityCategory category) async {
    final finder = Finder(filter: Filter.byKey(category.sembastId));
    return await _store.update(await _db, category.toMap(), finder: finder);
  }

  // Delete
  Future<int> delete(ActivityCategory category) async {
    final finder = Finder(filter: Filter.byKey(category.sembastId));
    return await _store.delete(await _db, finder: finder);
  }

  // Get all
  Future<List<ActivityCategory>> getAll() async {
    final recordSnapshots = await _store.find(await _db);

    return recordSnapshots.map((snapshot) {
      final category = ActivityCategory.fromMap(snapshot.value);
      category.sembastId = snapshot.key;
      return category;
    }).toList();
  }

  // Get by server intId
  Future<ActivityCategory?> getByServerId(int intId) async {
    final finder = Finder(filter: Filter.equals('intId', intId));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    if (recordSnapshots.isNotEmpty) {
      final category = ActivityCategory.fromMap(recordSnapshots.first.value);
      category.sembastId = recordSnapshots.first.key;
      return category;
    }
    return null;
  }

  // Get by sembastId (record key)
  Future<ActivityCategory?> getBySembastId(int sembastId) async {
    final recordSnapshot = await _store.record(sembastId).getSnapshot(await _db);

    if (recordSnapshot != null) {
      final category = ActivityCategory.fromMap(recordSnapshot.value);
      category.sembastId = recordSnapshot.key; // ✅ assign the key as sembastId
      return category;
    }
    return null;
  }


  // Get all by activityId
  Future<List<ActivityCategory>> getByActivityId(int activityId) async {
    final finder = Finder(filter: Filter.equals('activity_id', activityId));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final category = ActivityCategory.fromMap(snapshot.value);
      category.sembastId = snapshot.key;
      return category;
    }).toList();
  }
}
