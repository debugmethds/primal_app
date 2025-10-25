import 'package:primal_app/Database/Model/Activity.dart';
import 'package:primal_app/Database/Service/AppDatabase.dart';
import 'package:sembast/sembast.dart';


class ActivityDao {
  static const String STORE_NAME = 'activities';
  final _store = intMapStoreFactory.store(STORE_NAME);

  Future<Database> get _db async => await AppDatabase.instance.database;

  // Insert
  Future<int> insert(Activity activity) async {
    return await _store.add(await _db, activity.toMap());
  }

  // Update
  Future<int> update(Activity activity) async {
    final finder = Finder(filter: Filter.byKey(activity.sembastId));
    return await _store.update(await _db, activity.toMap(), finder: finder);
  }

  // Delete
  Future<int> delete(Activity activity) async {
    final finder = Finder(filter: Filter.byKey(activity.sembastId));
    return await _store.delete(await _db, finder: finder);
  }

  // Get all
  Future<List<Activity>> getAll() async {
    final recordSnapshots = await _store.find(await _db);

    return recordSnapshots.map((snapshot) {
      final activity = Activity.fromMap(snapshot.value);
      activity.sembastId = snapshot.key;
      return activity;
    }).toList();
  }

  // Get by ID (server intId)
  Future<Activity?> getByServerId(int intId) async {
    final finder = Finder(filter: Filter.equals('intId', intId));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    if (recordSnapshots.isNotEmpty) {
      final activity = Activity.fromMap(recordSnapshots.first.value);
      activity.sembastId = recordSnapshots.first.key;
      print("activity ${activity.intId}");
      return activity;
    }
    return null;
  }

  // Get by sembastId (record key)
  Future<Activity?> getBySembastId(int sembastId) async {
    final recordSnapshot = await _store.record(sembastId).getSnapshot(await _db);

    if (recordSnapshot != null) {
      final activity = Activity.fromMap(recordSnapshot.value);
      activity.sembastId = recordSnapshot.key;
      return activity;
    }
    return null;
  }

  // ✅ Get activities by category_id
  Future<List<Activity>> getByCategoryId(int categoryId) async {
    final finder = Finder(filter: Filter.equals('category_id', categoryId));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final activity = Activity.fromMap(snapshot.value);
      activity.sembastId = snapshot.key;
      return activity;
    }).toList();
  }
}

