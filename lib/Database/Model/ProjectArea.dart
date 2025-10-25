class ProjectArea {
  int? sembastId; // local sembast id
  int? intId;     // server id

  int projectFloorLevelId;
  String projectAreaName;

  ProjectArea({
    this.sembastId,
    this.intId,
    required this.projectFloorLevelId,
    required this.projectAreaName,
  });

  Map<String, dynamic> toMap() {
    return {
      'intId': intId,
      'project_floor_level_id': projectFloorLevelId,
      'project_area_name': projectAreaName,
    };
  }

  factory ProjectArea.fromMap(Map<String, dynamic> map) {
    return ProjectArea(
      intId: map['intId'],
      projectFloorLevelId: map['project_floor_level_id'],
      projectAreaName: map['project_area_name'],
    );
  }
}
