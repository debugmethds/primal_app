class Project {
  int? sembastId; // local sembast id
  int? intId;     // server id

  String projectName;
  String projectLocation;
  int? projectBuildingTowerId;
  int? projectFloorLevelId;
  int? projectAreaId;
  DateTime? projectStartDate;
  DateTime? projectEndDate;
  String projectCode;
  String projectCustomer;
  String? projectContractor;
  String projectAutoEmail; // 'Y' or 'N'
  String projectDescription;
  DateTime projectCreatedDate;
  DateTime? projectUpdatedDate;
  bool? isSelected;

  Project({
    this.sembastId,
    this.intId,
    required this.projectName,
    required this.projectLocation,
    this.projectBuildingTowerId,
    this.projectFloorLevelId,
    this.projectAreaId,
    this.projectStartDate,
    this.projectEndDate,
    required this.projectCode,
    required this.projectCustomer,
    this.projectContractor,
    this.projectAutoEmail = "N",
    required this.projectDescription,
    required this.projectCreatedDate,
    this.projectUpdatedDate,
    this.isSelected = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'intId': intId,
      'project_name': projectName,
      'project_location': projectLocation,
      'project_building_tower_id': projectBuildingTowerId,
      'project_floor_level_id': projectFloorLevelId,
      'project_area_id': projectAreaId,
      'project_start_date': projectStartDate?.toIso8601String(),
      'project_end_date': projectEndDate?.toIso8601String(),
      'project_code': projectCode,
      'project_customer': projectCustomer,
      'project_contractor': projectContractor,
      'project_auto_email': projectAutoEmail,
      'project_description': projectDescription,
      'isSelected': isSelected ?? false,
      'project_created_date': projectCreatedDate.toIso8601String(),
      'project_updated_date': projectUpdatedDate?.toIso8601String(),
    };
  }

  factory Project.fromMap(Map<String, dynamic> map) {
    return Project(
      intId: map['intId'],
      projectName: map['project_name'] ?? '',
      projectLocation: map['project_location'] ?? '',
      projectBuildingTowerId: map['project_building_tower_id'],
      projectFloorLevelId: map['project_floor_level_id'],
      projectAreaId: map['project_area_id'],
      isSelected: map['isSelected'] ?? false,
      projectStartDate: (map['project_start_date'] != null && map['project_start_date'].toString().isNotEmpty)
          ? DateTime.parse(map['project_start_date'])
          : null,
      projectEndDate: (map['project_end_date'] != null && map['project_end_date'].toString().isNotEmpty)
          ? DateTime.parse(map['project_end_date'])
          : null,
      projectCode: map['project_code'] ?? '',
      projectCustomer: map['project_customer'] ?? '',
      projectContractor: map['project_contractor'],
      projectAutoEmail: map['project_auto_email'] ?? "N",
      projectDescription: map['project_description'] ?? '',
      projectCreatedDate: DateTime.parse(map['project_created_date']),
      projectUpdatedDate: (map['project_updated_date'] != null && map['project_updated_date'].toString().isNotEmpty)
          ? DateTime.parse(map['project_updated_date'])
          : null,
    );
  }
}
