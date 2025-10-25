// File: lib/Database/Sync/Service/ActivityCategorySyncService.dart
import 'package:primal_app/Database/Dao/ActivityCategoryDao.dart';
import 'package:primal_app/Database/Model/ActivityCategory.dart';
import 'package:primal_app/Database/Sync/Core/BaseSyncService.dart';

class ActivityCategorySyncService extends BaseSyncService<ActivityCategory> {
  final ActivityCategoryDao categoryDao;

  ActivityCategorySyncService(this.categoryDao)
      : super(
    dao: categoryDao,
    endpoint: '/activity-categories',
    getServerId: (ActivityCategory c) => c.intId,
    setServerId: (ActivityCategory c, int id) => c.intId = id,
  );

  @override
  ActivityCategory fromMap(Map<String, dynamic> map) =>
      ActivityCategory.fromMap(map);

  @override
  Map<String, dynamic> toMap(ActivityCategory model) => model.toMap();

  @override
  Future<int> pushToServer(ActivityCategory category) async {
    // TODO: Replace with real API call, e.g.:
    // final resp = await ApiService.post(endpoint, toMap(category));
    // return resp['id'] as int;
    //
    // For now we return a mock id so you can test sync flow:
    return 5001;
  }

  @override
  Future<List<ActivityCategory>> fetchFromServer() async {
    // TODO: Replace with real API call, e.g.:
    // final resp = await ApiService.get(endpoint);
    // return (resp as List).map((e) => fromMap(e)).toList();
    //
    // For now return empty list:
    return [];
  }
}
