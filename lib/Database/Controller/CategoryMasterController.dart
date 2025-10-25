import 'package:get/get.dart';
import 'package:primal_app/Database/Dao/CategoryMasterDao.dart';
import 'package:primal_app/Database/Model/CategoryMaster.dart';

class CategoryMasterController extends GetxController {
  final CategoryMasterDao _dao = CategoryMasterDao();

  /// Reactive variables
  var categories = <CategoryMaster>[].obs;
  var selectedCategory = Rx<CategoryMaster?>(null);
  var isLoading = false.obs;

  /// Load all categories
  Future<void> loadAll() async {
    isLoading.value = true;
    final list = await _dao.getAll();
    categories.assignAll(list);
    isLoading.value = false;
  }

  /// Insert
  Future<void> addCategory(CategoryMaster category) async {
    final id = await _dao.insert(category);
    category.sembastId = id;
    categories.add(category);
  }

  /// Update
  Future<void> updateCategory(CategoryMaster category) async {
    await _dao.update(category);

    final index =
    categories.indexWhere((c) => c.sembastId == category.sembastId);
    if (index != -1) {
      categories[index] = category;
      categories.refresh();
    }
  }

  /// Delete
  Future<void> deleteCategory(CategoryMaster category) async {
    await _dao.delete(category);
    categories.removeWhere((c) => c.sembastId == category.sembastId);
  }

  /// Get by serverId
  Future<void> selectByServerId(int intId) async {
    final cat = await _dao.getByServerId(intId);
    selectedCategory.value = cat;
  }

  /// Get by category name
  Future<void> selectByName(String name) async {
    final cat = await _dao.getByName(name);
    selectedCategory.value = cat;
  }
}
