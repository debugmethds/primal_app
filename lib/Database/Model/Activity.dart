class Activity {
  int? sembastId;
  int? intId;
  int categoryId;
  String activityName;

  Activity({
    this.sembastId,
    this.intId,
    required this.categoryId,
    required this.activityName,
  });

  Map<String, dynamic> toMap() {
    return {
      'intId': intId,
      'category_id': categoryId,
      'activity_name': activityName,
    };
  }

  factory Activity.fromMap(Map<String, dynamic> map) {
    return Activity(
      intId: map['intId'],
      categoryId: map['category_id'],
      activityName: map['activity_name'],
    );
  }
}
