// File: lib/Database/Sync/Service/CategoryMasterSyncService.dart
import 'package:primal_app/Database/Dao/CategoryMasterDao.dart';
import 'package:primal_app/Database/Model/CategoryMaster.dart';
import 'package:primal_app/Database/Sync/Core/BaseSyncService.dart';

class CategoryMasterSyncService extends BaseSyncService<CategoryMaster> {
  final CategoryMasterDao categoryDao;

  CategoryMasterSyncService(this.categoryDao)
      : super(
    dao: categoryDao,
    endpoint: '/category-master',
    getServerId: (CategoryMaster c) => c.intId,
    setServerId: (CategoryMaster c, int id) => c.intId = id,
  );

  @override
  CategoryMaster fromMap(Map<String, dynamic> map) =>
      CategoryMaster.fromMap(map);

  @override
  Map<String, dynamic> toMap(CategoryMaster model) => model.toMap();

  @override
  Future<int> pushToServer(CategoryMaster category) async {
    // TODO: replace with real API call, e.g.:
    // final resp = await ApiService.post(endpoint, toMap(category));
    // return resp['id'] as int;
    //
    // For now return mock id so you can test sync flow:
    return 9001;
  }

  @override
  Future<List<CategoryMaster>> fetchFromServer() async {
    // TODO: replace with real API call, e.g.:
    // final resp = await ApiService.get(endpoint);
    // return (resp as List).map((e) => fromMap(e)).toList();
    //
    // For now return empty list:
    return [];
  }
}
