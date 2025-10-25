class Nc {
  int? sembastId; // local sembast id
  int? intId;     // server id
  int? projectId; // NEW: project_id
  int projectBuildingTowerId;
  int projectFloorLevelId;
  int projectAreaId;
  int categoryId;
  int tradeId;
  int activityId;
  int? updated_by;
  int activityCategoryId;
  int activityCategoryCheckPointId;
  String observation;
  String? severity;
  DateTime ncCreatedDate;
  String? ncAreaOfImprovements;
  String? ncImages;
  String? nc_confirm;
  String? rootCause;
  String? correctionDetail;
  String? actionPlan;
  String? nc_status;
  String? nc_flag;

  int? estimatedDate;
  int? intimatedTo;
  int? checkerId;
  int? makerId;
  int? assignedTo;
  int? createdBy;
  int? approverId;
  int? audit_id;
  int? audit_checkpoint_id;
  int? location4;
  int? lastUpdatedByUserId;
  String? lastUpdatedByUserName;
  String? checkerName;
  String? intimateToName;
  bool? isSelectedNc;
  bool? isSynced;

  Nc({
    this.sembastId,
    this.intId,
    this.approverId,
    required this.tradeId,
    this.updated_by,
    this.nc_status,
    this.nc_flag,
    this.audit_id,
    this.audit_checkpoint_id,
    this.location4,
    this.lastUpdatedByUserId,
    this.lastUpdatedByUserName,
    this.severity,
    this.checkerName,
    this.intimateToName,
    this.assignedTo,
    this.createdBy,
    required this.projectId,
    this.rootCause,
    this.correctionDetail,
    this.actionPlan,
    required this.projectBuildingTowerId,
    required this.projectFloorLevelId,
    required this.projectAreaId,
    this.categoryId=1,
    required this.activityId,
    required this.activityCategoryId,
    required this.activityCategoryCheckPointId,
    required this.observation,
    required this.ncCreatedDate,
    this.ncAreaOfImprovements,
    this.ncImages,
    this.nc_confirm,
    this.isSelectedNc,
    this.estimatedDate, // added
    this.intimatedTo,   // added
    this.checkerId,     // added
    this.makerId,     // added
    required this.isSynced,
  });

  Map<String, dynamic> toMap() {
    return {
      'intId': intId,
      'approverId': approverId,
      'sembastId': sembastId,
      'tradeId': tradeId,
      'audit_id': audit_id,
      'audit_checkpoint_id': audit_checkpoint_id,
      'updated_by': updated_by,
      'nc_status': nc_status,
      'nc_flag': nc_flag,
      'location4': location4,
      'lastUpdatedByUserName': lastUpdatedByUserName,
      'lastUpdatedByUserId': lastUpdatedByUserId,
      'project_id': projectId, // added
      'project_building_tower_id': projectBuildingTowerId,
      'intimateToName': intimateToName,
      'checkerName': checkerName,
      'assignedTo': assignedTo,
      'createdBy': createdBy,
      'rootCause': rootCause,
      'correctionDetail': correctionDetail,
      'actionPlan': actionPlan,
      'project_floor_level_id': projectFloorLevelId,
      'project_area_id': projectAreaId,
      'category_id': categoryId,
      'severity':severity,
      'activity_id': activityId,
      'activity_category_id': activityCategoryId,
      'activity_category_check_point_id': activityCategoryCheckPointId,
      'observation': observation,
      'nc_created_date': ncCreatedDate.toIso8601String(),
      'nc_are_of_improvements': ncAreaOfImprovements,
      'nc_images': ncImages,
      'nc_confirm': nc_confirm ?? "N",
      'isSelectedNc':isSelectedNc,
      'estimated_date': estimatedDate ?? 0, // added
      'intimated_to': intimatedTo,                       // added
      'checker_id': checkerId,                           // added
      'makerId': makerId,                           // added
      'isSynced': isSynced,
    };
  }

  factory Nc.fromMap(Map<String, dynamic> map) {
    return Nc(
      intId: map['intId'],
      approverId: map['approverId'] == "" ? null : map['approverId'],
      updated_by: map['updated_by'],
      sembastId: map['sembastId'],
      tradeId: map['tradeId'] ?? 0,
      nc_status: map['nc_status'],
      nc_flag: map['nc_flag'],
      assignedTo: map['assignedTo'],
      createdBy: map['createdBy'],
      location4: map['location4'] ?? 0,
      audit_id: map['audit_id'] ?? 0,
      audit_checkpoint_id: map['audit_checkpoint_id'] != ""? map['audit_checkpoint_id'] ?? 0:0,
      lastUpdatedByUserId: map['lastUpdatedByUserId'] != ""?map['lastUpdatedByUserId']:null,
      lastUpdatedByUserName: map['lastUpdatedByUserName'] ?? "--",
      projectId: map['project_id'], // added
      projectBuildingTowerId: map['project_building_tower_id'],
      rootCause: map['rootCause'] ?? "",
      checkerName: map['checkerName'] ?? "",
      intimateToName: map['intimateToName'] ?? "",
      correctionDetail: map['correctionDetail'] ?? "",
      actionPlan: map['actionPlan'] ?? "",
      projectFloorLevelId: map['project_floor_level_id'],
      projectAreaId: map['project_area_id'],
      categoryId: map['category_id'],
      activityId: map['activity_id'],
      isSelectedNc:false,
      isSynced: map['isSynced'] == "" ? false : map['isSynced'] ?? false,
      severity:"Minor",
      activityCategoryId: map['activity_category_id'],
      activityCategoryCheckPointId: map['activity_category_check_point_id'],
      observation: map['observation'] ?? '--',
      ncCreatedDate: DateTime.parse(map['nc_created_date']),
      ncAreaOfImprovements: map['nc_are_of_improvements'],
      ncImages: map['nc_images'] ?? '',
      nc_confirm: map['nc_confirm'] ?? 'N',
      estimatedDate: map['estimated_date'],
      // intimatedTo: map['intimated_to'],
      intimatedTo: 0,
      checkerId: map['checker_id'] == "" ? null : map['checker_id'] ,
      makerId: map['makerId'] == "" ? null : map['makerId'],
    );
  }
}
