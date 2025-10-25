class ProjectFloorLevel {
  int? sembastId; // local sembast id
  int? intId;     // server id
  int projectBuildingTowerId;
  String buildingFloorLevelName;

  ProjectFloorLevel({
    this.sembastId,
    this.intId,
    required this.projectBuildingTowerId,
    required this.buildingFloorLevelName,
  });

  Map<String, dynamic> toMap() {
    return {
      'intId': intId,
      'project_building_tower_id': projectBuildingTowerId,
      'building_floor_level_name': buildingFloorLevelName,
    };
  }

  factory ProjectFloorLevel.fromMap(Map<String, dynamic> map) {
    return ProjectFloorLevel(
      intId: map['intId'],
      projectBuildingTowerId: map['project_building_tower_id'],
      buildingFloorLevelName: map['building_floor_level_name'],
    );
  }

}
