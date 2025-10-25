class AuditCycle {
  int? sembastId; // Local Sembast key
  int? intId; // Server ID
  int? projectId;
  int? user_id;
  int? projectBuildingTowerId;
  int? projectFloorLevelId;
  int? projectAreaId;
  int? location4;
  int? cycleId;
  String? description;
  String? status;
  String? finalObservation;
  String? area_of_improvement;
  int? createdBy;
  String? createdDate;
  int? updatedBy;
  String? updatedDate;
  bool? isSynced;

  AuditCycle({
    this.sembastId,
    this.intId,
    this.user_id,
    this.isSynced,
    this.projectId,
    this.projectBuildingTowerId,
    this.projectFloorLevelId,
    this.projectAreaId,
    this.location4,
    this.cycleId,
    this.description,
    this.status,
    this.finalObservation,
    this.area_of_improvement,
    this.createdBy,
    this.createdDate,
    this.updatedBy,
    this.updatedDate,
  });

  factory AuditCycle.fromMap(Map<String, dynamic> map) {
    return AuditCycle(
      intId: map['intId'],
      user_id: map['user_id'],
      projectId: map['project_id'],
      isSynced: map['isSynced'] == "" ? false : map['isSynced'] ?? false,
      projectBuildingTowerId: map['project_building_tower_id'],
      projectFloorLevelId: map['project_floor_level_id'],
      projectAreaId: map['project_area_id'],
      location4: map['location4'],
      cycleId: map['cycle_id'],
      description: map['description'],
      status: map['status'],
      finalObservation: map['final_observation'],
      area_of_improvement: map['area_of_improvement'],
      createdBy: map['created_by'],
      createdDate: map['created_date'],
      updatedBy: map['updated_by'],
      updatedDate: map['updated_date'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'intId': intId,
      'user_id': user_id,
      'project_id': projectId,
      'project_building_tower_id': projectBuildingTowerId,
      'project_floor_level_id': projectFloorLevelId,
      'project_area_id': projectAreaId,
      'location4': location4,
      'isSynced': isSynced,
      'cycle_id': cycleId,
      'description': description,
      'status': status,
      'final_observation': finalObservation,
      'area_of_improvement': area_of_improvement,
      'created_by': createdBy,
      'created_date': createdDate,
      'updated_by': updatedBy,
      'updated_date': updatedDate,
    };
  }
}
