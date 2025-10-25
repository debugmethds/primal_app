class AuditDetail {
  int? sembastId; // Local Sembast key
  int? intId; // Server ID
  int? auditId;
  int? ncId;
  int? categoryId;
  int? activityId;
  int? activityCategoryId;
  int? activityCategoryCheckPointId;
  String? result;
  String? observation;
  String? areaOfImprovement;
  String? image;
  String? score;
  String? createdDate;
  int? createdBy;
  String? updatedDate;
  int? updatedBy;
  bool? isSynced;

  AuditDetail({
    this.sembastId,
    this.intId,
    required this.auditId,
    this.ncId,
    this.categoryId,
    this.activityId,
    this.activityCategoryId,
    this.activityCategoryCheckPointId,
    this.result,
    this.observation,
    this.areaOfImprovement,
    this.image,
    this.score,
    this.createdDate,
    this.createdBy,
    this.updatedDate,
    this.updatedBy,
    required this.isSynced
  });

  factory AuditDetail.fromMap(Map<String, dynamic> map) {
    return AuditDetail(
      intId: map['intId'],
      isSynced: map['isSynced'] == "" ? false : map['isSynced'] ?? false,
      auditId: map['audit_id'],
      ncId: map['nc_id'],
      categoryId: map['category_id'],
      activityId: map['activity_id'],
      activityCategoryId: map['activity_category_id'],
      activityCategoryCheckPointId: map['activity_category_check_point_id'],
      result: map['result'],
      observation: map['observation'],
      areaOfImprovement: map['area_of_improvement'],
      image: map['image'],
      score: map['score'],
      createdDate: map['created_date'],
      createdBy: map['created_by'] != ""?map['created_by']:0,
      updatedDate: map['updated_date'],
      updatedBy: map['updated_by'] != ""? map['updated_by']:0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'intId': intId,
      'isSynced': isSynced,
      'audit_id': auditId,
      'nc_id': ncId,
      'category_id': categoryId,
      'activity_id': activityId,
      'activity_category_id': activityCategoryId,
      'activity_category_check_point_id': activityCategoryCheckPointId,
      'result': result,
      'observation': observation,
      'area_of_improvement': areaOfImprovement,
      'image': image,
      'score': score,
      'created_date': createdDate,
      'created_by': createdBy,
      'updated_date': updatedDate,
      'updated_by': updatedBy,
    };
  }
}
