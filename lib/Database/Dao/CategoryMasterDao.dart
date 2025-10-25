import 'package:primal_app/Database/Model/CategoryMaster.dart';
import 'package:primal_app/Database/Service/AppDatabase.dart';
import 'package:sembast/sembast.dart';

class CategoryMasterDao {
  static const String STORE_NAME = 'category_master';
  final _store = intMapStoreFactory.store(STORE_NAME);

  Future<Database> get _db async => await AppDatabase.instance.database;

  // Insert
  Future<int> insert(CategoryMaster category) async {
    return await _store.add(await _db, category.toMap());
  }

  // Update
  Future<int> update(CategoryMaster category) async {
    final finder = Finder(filter: Filter.byKey(category.sembastId));
    return await _store.update(await _db, category.toMap(), finder: finder);
  }

  // Delete
  Future<int> delete(CategoryMaster category) async {
    final finder = Finder(filter: Filter.byKey(category.sembastId));
    return await _store.delete(await _db, finder: finder);
  }

  // Get all
  Future<List<CategoryMaster>> getAll() async {
    final recordSnapshots = await _store.find(await _db);

    return recordSnapshots.map((snapshot) {
      final category = CategoryMaster.fromMap(snapshot.value);
      category.sembastId = snapshot.key;
      return category;
    }).toList();
  }

  // Get by server intId
  Future<CategoryMaster?> getByServerId(int intId) async {
    final finder = Finder(filter: Filter.equals('intId', intId));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    if (recordSnapshots.isNotEmpty) {
      final category = CategoryMaster.fromMap(recordSnapshots.first.value);
      category.sembastId = recordSnapshots.first.key;
      print("category ${category.intId}");
      return category;
    }

    return null;
  }

  // Get by name
  Future<CategoryMaster?> getByName(String name) async {
    final finder = Finder(filter: Filter.equals('category_name', name));
    final recordSnapshots = await _store.find(await _db, finder: finder);

    if (recordSnapshots.isNotEmpty) {
      final category = CategoryMaster.fromMap(recordSnapshots.first.value);
      category.sembastId = recordSnapshots.first.key;
      return category;
    }
    return null;
  }

  // ✅ Get by sembastId (record key)
  Future<CategoryMaster?> getBySembastId(int sembastId) async {
    final recordSnapshot = await _store.record(sembastId).getSnapshot(await _db);

    if (recordSnapshot != null) {
      final category = CategoryMaster.fromMap(recordSnapshot.value);
      category.sembastId = recordSnapshot.key;
      return category;
    }
    return null;
  }
}
