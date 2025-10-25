import 'package:flutter/material.dart';

class DashboardItemDataModel {
  final String title;
  final String subtitle;
  int pending;
  int total;
  int offline;
  final String assetImage;
  final String routes;
  final String pendingRoutes;
  final String totalRoutes;
  final String offlineRoutes;
  final int color;
  double progressValue;
  Color progressColor;

  DashboardItemDataModel({
    required this.title,
    required this.subtitle,
    required this.pending,
    required this.total,
    required this.offline,
    required this.assetImage,
    required this.routes,
    required this.color,
    required this.progressColor,
    required this.pendingRoutes,
    required this.progressValue,
    required this.totalRoutes,
    required this.offlineRoutes,
  });

  /// Convert object to Map
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'subtitle': subtitle,
      'pending': pending,
      'total': total,
      'offline': offline,
      'assetImage': assetImage,
      'routes':routes,
      'pendingRoutes':pendingRoutes,
      'offlineRoutes':offlineRoutes,
      'totalRoutes':totalRoutes,
      'color': color,
      "progressValue":progressValue,
      'progressColor': progressColor,
    };
  }

  /// Create object from Map
  factory DashboardItemDataModel.fromMap(Map<String, dynamic> map) {
    return DashboardItemDataModel(
      title: map['title'] ?? '',
      subtitle: map['subtitle'] ?? '',
      pending: map['pending'] ?? 0,
      total: map['total'] ?? 0,
      offline: map['offline'] ?? 0,
      routes:map['routes']??"",
      progressValue:map['progressValue']??0,
      pendingRoutes:map['pendingRoutes']??"",
      offlineRoutes:map['offlineRoutes']??"",
      totalRoutes:map['totalRoutes']??"",
      assetImage: map['assetImage'] ?? '',
      color: map['color'] ?? 0xFF000000,
      progressColor: map['progressColor'] ?? Colors.grey.shade400,
    );
  }
}
