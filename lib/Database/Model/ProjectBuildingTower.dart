class ProjectBuildingTower {
  int? sembastId; // local sembast id
  int? intId;     // server id

  int projectId;
  String buildingTowerName;

  ProjectBuildingTower({
    this.sembastId,
    this.intId,
    required this.projectId,
    required this.buildingTowerName,
  });

  Map<String, dynamic> toMap() {
    return {
      'intId': intId,
      'project_id': projectId,
      'building_tower_name': buildingTowerName,
    };
  }

  factory ProjectBuildingTower.fromMap(Map<String, dynamic> map) {
    return ProjectBuildingTower(
      intId: map['intId'],
      projectId: map['project_id'],
      buildingTowerName: map['building_tower_name'],
    );
  }
}
