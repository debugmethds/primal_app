// File: lib/Database/Sync/Core/BaseSyncService.dart
import 'package:sembast/sembast.dart';

/// Generic base sync service.
/// Provide two callbacks so the base can read/write the object's server id
/// without knowing T's internal fields.
abstract class BaseSyncService<T> {
  final dynamic dao; // your DAO instance (should implement getAll, getByServerId, insert, update)
  final String endpoint;

  /// Provide a function that returns the server id (intId) from T.
  final int? Function(T) getServerId;

  /// Provide a function that sets the server id on T after push.
  final void Function(T, int) setServerId;

  BaseSyncService({
    required this.dao,
    required this.endpoint,
    required this.getServerId,
    required this.setServerId,
  });

  /// Convert API response -> Model
  T fromMap(Map<String, dynamic> map);

  /// Convert Model -> API request
  Map<String, dynamic> toMap(T model);

  /// Push one item to server (implement in child)
  Future<int> pushToServer(T model);

  /// Fetch all items from server (implement in child)
  Future<List<T>> fetchFromServer();

  /// The main sync routine (push local -> server, then pull server -> local)
  Future<void> sync() async {
    // 1) Push local unsynced items
    final List<T> localData = await dao.getAll();
    for (final item in localData) {
      final int? sid = getServerId(item);
      if (sid == null) {
        final newId = await pushToServer(item);
        setServerId(item, newId);
        await dao.update(item);
      }
    }

    // 2) Pull from server
    final List<T> serverData = await fetchFromServer();
    for (final item in serverData) {
      // item should be non-null (ensure fetchFromServer returns List<T>, not List<T?>)
      final int? sid = getServerId(item);
      // DAO should accept `int?` and return null if id is null
      final existing = await dao.getByServerId(sid);
      if (existing == null) {
        await dao.insert(item);
      } else {
        await dao.update(item);
      }
    }
  }
}
