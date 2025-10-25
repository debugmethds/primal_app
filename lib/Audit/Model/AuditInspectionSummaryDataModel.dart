import 'package:flutter/material.dart';

class AuditInspectionSummaryDataModel {
  final String categoryName;
  final String actionType;
  int actionValue;

  AuditInspectionSummaryDataModel({
    required this.categoryName,
    required this.actionType,
    required this.actionValue
  });

  /// Convert object to Map
  Map<String, dynamic> toMap() {
    return {
      'categoryName': categoryName,
      'actionType': actionType,
      'actionValue': actionValue,

    };
  }

  /// Create object from Map
  factory AuditInspectionSummaryDataModel.fromMap(Map<String, dynamic> map) {
    return AuditInspectionSummaryDataModel(
      categoryName: map['categoryName'] ?? '',
      actionType: map['actionType'] ?? "",
      actionValue: map['actionValue'] ?? 0,
    );
  }
}


