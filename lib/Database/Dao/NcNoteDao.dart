import 'package:sembast/sembast.dart';
import '../Model/NcNote.dart';
import '../Service/AppDatabase.dart';

class NcNoteDao {
  static const String folderName = "NcNotes";
  final _noteStore = intMapStoreFactory.store(folderName);

  Future<Database> get _db async => await AppDatabase.instance.database;

  /// Insert new NcNote
  Future<int> insert(NcNote note) async {
    return await _noteStore.add(await _db, note.toMap());
  }

  /// Update NcNote
  Future<int> update(NcNote note) async {
    final finder = Finder(filter: Filter.byKey(note.sembastId));
    return await _noteStore.update(await _db, note.toMap(), finder: finder);
  }

  /// Delete NcNote
  Future<int> delete(int sembastId) async {
    final finder = Finder(filter: Filter.byKey(sembastId));
    return await _noteStore.delete(await _db, finder: finder);
  }

  /// Get all notes
  Future<List<NcNote>> getAll() async {
    final recordSnapshots = await _noteStore.find(await _db);
    return recordSnapshots.map((snapshot) {
      final note = NcNote.fromMap(snapshot.value);
      note.sembastId = snapshot.key;
      return note;
    }).toList();
  }

  /// Get by serverId
  Future<NcNote?> getByServerId(int intId) async {
    final finder = Finder(filter: Filter.equals('intId', intId));
    final recordSnapshots = await _noteStore.find(await _db, finder: finder);

    if (recordSnapshots.isNotEmpty) {
      final note = NcNote.fromMap(recordSnapshots.first.value);
      note.sembastId = recordSnapshots.first.key;
      return note;
    }
    return null;
  }

  /// Get by sembastId
  Future<NcNote?> getBySembastId(int sembastId) async {
    final record = await _noteStore.record(sembastId).get(await _db);
    if (record != null) {
      final note = NcNote.fromMap(record);
      note.sembastId = sembastId;
      return note;
    }
    return null;
  }

  /// Get notes linked to a specific NC
  // Future<List<NcNote>> getNotesByNcId(int ncId) async {
  //   final finder = Finder(filter: Filter.equals('ncId', ncId));
  //   final recordSnapshots = await _noteStore.find(await _db, finder: finder);
  //
  //   return recordSnapshots.map((snapshot) {
  //     final note = NcNote.fromMap(snapshot.value);
  //     note.sembastId = snapshot.key;
  //     return note;
  //   }).toList();
  // }

  Future<List<NcNote>> getNotesByNcId(int ncId) async {
    // Create finder with both filter and sort order
    final finder = Finder(
      filter: Filter.equals('ncId', ncId),
      sortOrders: [SortOrder('createdAt', false)], // false => descending order (latest first)
    );

    final recordSnapshots = await _noteStore.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final note = NcNote.fromMap(snapshot.value);
      note.sembastId = snapshot.key;
      return note;
    }).toList();
  }


  /// Get notes created by a specific user
  Future<List<NcNote>> getNotesByUserId(int userId) async {
    final finder = Finder(filter: Filter.equals('createdBy', userId));
    final recordSnapshots = await _noteStore.find(await _db, finder: finder);

    return recordSnapshots.map((snapshot) {
      final note = NcNote.fromMap(snapshot.value);
      note.sembastId = snapshot.key;
      return note;
    }).toList();
  }
}
