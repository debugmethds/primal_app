import 'package:get/get.dart';
import 'package:primal_app/Database/Dao/ActivityCategoryDao.dart';
import 'package:primal_app/Database/Model/ActivityCategory.dart';

class ActivityCategoryController extends GetxController {
  final ActivityCategoryDao _dao = ActivityCategoryDao();

  /// Reactive variables
  var categories = <ActivityCategory>[].obs;
  var selectedCategory = Rx<ActivityCategory?>(null);
  var isLoading = false.obs;
  RxString selectedCategoryValue = "".obs;
  var categoryNameList = <String>[].obs;

  Future<void> loadAllByActivity(activityId) async {
    isLoading.value = true;
    final list = await _dao.getAll();
    categories.assignAll(list);
    categories.forEach((e){
      categoryNameList.add(e.activityCategoryName);
    });
    if(categories.isNotEmpty){
      selectedCategoryValue.value = categories[0].activityCategoryName;
    }
    isLoading.value = false;
  }

  /// Load all categories
  Future<void> loadAll() async {
    isLoading.value = true;
    final list = await _dao.getAll();
    categories.assignAll(list);
    categories.forEach((e){
      categoryNameList.add(e.activityCategoryName);
    });
    if(categories.isNotEmpty){
      selectedCategoryValue.value = categories[0].activityCategoryName;
    }
    isLoading.value = false;
  }

  /// Insert
  Future<void> addCategory(ActivityCategory category) async {
    final id = await _dao.insert(category);
    category.sembastId = id;
    categories.add(category);
  }

  /// Update
  Future<void> updateCategory(ActivityCategory category) async {
    await _dao.update(category);

    final index =
    categories.indexWhere((c) => c.sembastId == category.sembastId);
    if (index != -1) {
      categories[index] = category;
      categories.refresh();
    }
  }

  /// Delete
  Future<void> deleteCategory(ActivityCategory category) async {
    await _dao.delete(category);
    categories.removeWhere((c) => c.sembastId == category.sembastId);
  }

  /// Get by serverId
  Future<void> selectByServerId(int intId) async {
    final cat = await _dao.getByServerId(intId);
    selectedCategory.value = cat;
  }

  Future<ActivityCategory?> getBySembastId(int sembastId) async {
    final cat = await _dao.getBySembastId(sembastId);
    return cat;
  }

  /// Get all by activityId
  Future<void> loadByActivityId(int activityId) async {
    isLoading.value = true;
    final list = await _dao.getByActivityId(activityId);
    categories.assignAll(list);
    isLoading.value = false;
  }
}
