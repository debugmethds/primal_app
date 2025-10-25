import 'package:flutter/material.dart';

class ActivityCategoryCheckPoint {
  int? sembastId;
  int? intId;
  int activityCategoryId;
  String checkPointName;
  bool? isExpanded;
  String? severity;
  int? days;
  int? weightage;
  bool? isAssessmentFilled;
  Color? bgColor;

  ActivityCategoryCheckPoint({
    this.sembastId,
    this.intId,
    this.severity,
    this.days,
    this.weightage,
    this.isExpanded,
    this.isAssessmentFilled,
    this.bgColor,
    required this.activityCategoryId,
    required this.checkPointName,
  });

  Map<String, dynamic> toMap() {
    return {
      'intId': intId,
      'severity': severity,
      'isExpanded':isExpanded,
      'days': days,
      'weightage': weightage,
      'isAssessmentFilled':isAssessmentFilled,
      'activity_category_id': activityCategoryId,
      'activity_category_check_point_name': checkPointName,
    };
  }

  factory ActivityCategoryCheckPoint.fromMap(Map<String, dynamic> map) {
    return ActivityCategoryCheckPoint(
      intId: map['intId'],
      days: map['days'],
      isAssessmentFilled:false,
      isExpanded:false,
      bgColor:Colors.grey.shade50,
      weightage: map['weightage'],
      severity: map['severity'],
      activityCategoryId: map['activity_category_id'],
      checkPointName: map['activity_category_check_point_name'],
    );
  }
}
