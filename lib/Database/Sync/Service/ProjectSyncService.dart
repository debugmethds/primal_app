// File: lib/Database/Sync/ProjectSyncService.dart
import 'package:primal_app/Database/Dao/ProjectDao.dart';
import 'package:primal_app/Database/Model/Project.dart';
import 'package:primal_app/Database/Sync/Core/BaseSyncService.dart';

class ProjectSyncService extends BaseSyncService<Project> {
  final ProjectDao projectDao;

  ProjectSyncService(this.projectDao)
      : super(
    dao: projectDao,
    endpoint: '/projects',
    // read server id from model
    getServerId: (Project p) => p.intId,
    // write server id into model
    setServerId: (Project p, int id) => p.intId = id,
  );

  @override
  Project fromMap(Map<String, dynamic> map) => Project.fromMap(map);

  @override
  Map<String, dynamic> toMap(Project model) => model.toMap();

  @override
  Future<int> pushToServer(Project project) async {
    // TODO: replace with real API call, e.g.:
    // final response = await ApiService.post(endpoint, toMap(project));
    // return response['id'] as int;
    //
    // For now returning a mock id:
    return 201;
  }

  @override
  Future<List<Project>> fetchFromServer() async {
    // TODO: replace with real API call, e.g.:
    // final response = await ApiService.get(endpoint);
    // return (response as List).map((e) => fromMap(e)).toList();
    //
    // For now return empty list:
    return [];
  }
}
