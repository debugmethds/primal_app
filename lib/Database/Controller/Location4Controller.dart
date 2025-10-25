import 'package:get/get.dart';
import 'package:primal_app/Database/Dao/Location4Dao.dart';
import 'package:primal_app/Database/Model/Location4.dart';

class Location4Controller extends GetxController {
  final Location4Dao _dao = Location4Dao();

  /// Reactive list of all Location4 records
  var locations = <Location4>[].obs;

  /// Currently selected location (nullable)
  var selectedLocation = Rx<Location4?>(null);

  /// Loading state
  var isLoading = false.obs;

  /// Load all records
  Future<void> loadAll() async {
    isLoading.value = true;
    final list = await _dao.getAll();
    print("location4 list length for ${list.length}");
    locations.assignAll(list);
    isLoading.value = false;
  }

  /// Load all records for a specific areaId
  Future<void> loadByAreaId(int areaId) async {
    isLoading.value = true;
    final list = await _dao.getByAreaId(areaId);
    print("location4 list length for area id $areaId ${list.length}");
    locations.assignAll(list);
    if (list.isNotEmpty){
      selectedLocation.value = list[0];
    }
    isLoading.value = false;
  }

  /// Add new record
  Future<void> addLocation(Location4 location) async {
    final id = await _dao.insert(location);
    location.sembastId = id;
    locations.add(location);
  }

  /// Update existing record
  Future<void> updateLocation(Location4 location) async {
    await _dao.update(location);

    final index = locations.indexWhere((l) => l.sembastId == location.sembastId);
    if (index != -1) {
      locations[index] = location;
      locations.refresh();
    }
  }

  /// Delete a record
  Future<void> deleteLocation(Location4 location) async {
    await _dao.delete(location);
    locations.removeWhere((l) => l.sembastId == location.sembastId);
  }

  /// Delete all records
  Future<void> deleteAllLocations() async {
    await _dao.deleteAll();
    locations.clear();
  }

  /// Select by server intId
  Future<void> selectByServerId(int intId) async {
    final location = await _dao.getByServerId(intId);
    selectedLocation.value = location;
  }

  /// Get by sembastId
  Future<Location4?> getBySembastId(int sembastId) async {
    return await _dao.getBySembastId(sembastId);
  }
}
