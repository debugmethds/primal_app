import 'package:get/get.dart';
import 'package:primal_app/Database/Dao/ActivityDao.dart';
import 'package:primal_app/Database/Model/Activity.dart';

class ActivityController extends GetxController {
  final ActivityDao _activityDao = ActivityDao();

  /// Reactive variables
  var activities = <Activity>[].obs;
  var selectedActivity = Rx<Activity?>(null);
  var isLoading = false.obs;
  RxString selectedActivityValue = "".obs;
  var activityNameList = <String>[].obs;

  /// Load all activities
  Future<void> loadActivities({required categoryId}) async {
    isLoading.value = true;
    // final list = await _activityDao.getAll();
    final list = await _activityDao.getByCategoryId(categoryId);
    activities.assignAll(list);
    activities.forEach((e){
      activityNameList.add(e.activityName);
    });
    if(activities.isNotEmpty){
      selectedActivityValue.value = activities[0].activityName;
    }
    isLoading.value = false;
  }

  /// Insert
  Future<void> addActivity(Activity activity) async {
    final id = await _activityDao.insert(activity);
    activity.sembastId = id;
    activities.add(activity);
  }

  /// Update
  Future<void> updateActivity(Activity activity) async {
    await _activityDao.update(activity);

    // refresh list
    final index = activities.indexWhere((a) => a.sembastId == activity.sembastId);
    if (index != -1) {
      activities[index] = activity;
      activities.refresh();
    }
  }

  /// Delete
  Future<void> deleteActivity(Activity activity) async {
    await _activityDao.delete(activity);
    activities.removeWhere((a) => a.sembastId == activity.sembastId);
  }

  /// Get by serverId
  Future<void> selectActivityByServerId(int intId) async {
    final act = await _activityDao.getByServerId(intId);
    selectedActivity.value = act;
  }

  Future<Activity?> getActivityBySembastId(int sembastId) async {
    final act = await _activityDao.getBySembastId(sembastId);
    // selectedActivity.value = act;
    return act;
  }
}
