class ActivityCategory {
  int? sembastId;   // Local Sembast record key
  int? intId;       // Server ID (MySQL auto_increment)
  int activityId;   // Foreign key to Activity
  String activityCategoryName;
  int? is_mandatory;

  ActivityCategory({
    this.sembastId,
    this.intId,
    required this.activityId,
    required this.is_mandatory,
    required this.activityCategoryName,
  });

  Map<String, dynamic> toMap() {
    return {
      'intId': intId,
      'activity_id': activityId,
      'is_mandatory': is_mandatory,
      'activity_category_name': activityCategoryName,
    };
  }

  factory ActivityCategory.fromMap(Map<String, dynamic> map) {
    return ActivityCategory(
      intId: map['intId'],
      activityId: map['activity_id'],
      is_mandatory: map['is_mandatory'] ?? 0,
      activityCategoryName: map['activity_category_name'],
    );
  }
}
