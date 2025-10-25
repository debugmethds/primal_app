import 'package:primal_app/Database/Dao/ActivityCategoryCheckPointDao.dart';
import 'package:primal_app/Database/Model/ActivityCategoryCheckPoint.dart';
import 'package:primal_app/Database/Sync/Core/BaseSyncService.dart';

class ActivityCategoryCheckPointSyncService
    extends BaseSyncService<ActivityCategoryCheckPoint> {
  final ActivityCategoryCheckPointDao checkPointDao;

  ActivityCategoryCheckPointSyncService(this.checkPointDao)
      : super(
    dao: checkPointDao,
    endpoint: '/activity-category-checkpoints',
    getServerId: (ActivityCategoryCheckPoint a) => a.intId,
    setServerId: (ActivityCategoryCheckPoint a, int id) =>
    a.intId = id,
  );

  @override
  ActivityCategoryCheckPoint fromMap(Map<String, dynamic> map) =>
      ActivityCategoryCheckPoint.fromMap(map);

  @override
  Map<String, dynamic> toMap(ActivityCategoryCheckPoint model) =>
      model.toMap();

  @override
  Future<int> pushToServer(ActivityCategoryCheckPoint checkPoint) async {
    // TODO: replace with real API call, e.g.:
    // final resp = await ApiService.post(endpoint, toMap(checkPoint));
    // return resp['id'] as int;
    //
    // For now, return a mock id so sync logic can be tested:
    return 1001;
  }

  @override
  Future<List<ActivityCategoryCheckPoint>> fetchFromServer() async {
    // TODO: replace with real API call, e.g.:
    // final resp = await ApiService.get(endpoint);
    // return (resp as List).map((e) => fromMap(e)).toList();
    //
    // For now, return empty list:
    return [];
  }
}
