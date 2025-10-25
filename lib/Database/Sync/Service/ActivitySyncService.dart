import 'package:primal_app/Database/Dao/ActivityDao.dart';
import 'package:primal_app/Database/Model/Activity.dart';
import 'package:primal_app/Database/Sync/Core/BaseSyncService.dart';

class ActivitySyncService extends BaseSyncService<Activity> {
  final ActivityDao activityDao;

  ActivitySyncService(this.activityDao)
      : super(
    dao: activityDao,
    endpoint: '/apna route',
    getServerId: (a) => a.intId,
    setServerId: (a, id) => a.intId = id,
  );

  @override
  Activity fromMap(Map<String, dynamic> map) => Activity.fromMap(map);

  @override
  Map<String, dynamic> toMap(Activity model) => model.toMap();

  @override
  Future<int> pushToServer(Activity activity) async {
    // call your API, parse response id
    return 101; // mock
  }

  @override
  Future<List<Activity>> fetchFromServer() async {
    // call your API and return List<Activity>
    return [];
  }
}
