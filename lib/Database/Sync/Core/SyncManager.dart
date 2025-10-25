

import 'package:primal_app/Database/Sync/Service/ActivitySyncService.dart';

class SyncManager {
  final ActivitySyncService activitySync;


  SyncManager({
    required this.activitySync,
  });

  Future<void> syncAll() async {
    await activitySync.sync();
  }
}
