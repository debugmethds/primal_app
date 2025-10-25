class AuditFileInfoModel {
  int? sembastId;
  final int auditId;
  final int checkPointId;
  final String filePath;
  final String cdnUrl;
  final String fileName;
  final int capturedById;
  final String capturedByName;
  final int fileSize;
  final String readableSize;
  final DateTime createdDate;

  AuditFileInfoModel({
    this.sembastId,
    required this.auditId,
    required this.checkPointId,
    required this.capturedById,
    required this.capturedByName,
    required this.filePath,
    required this.cdnUrl,
    required this.fileName,
    required this.fileSize,
    required this.readableSize,
    required this.createdDate,
  });

  // Convert to Map (for DB)
  Map<String, dynamic> toMap() {
    return {
      'auditId': auditId,
      'checkPointId': checkPointId,
      'capturedById': capturedById,
      'capturedByName': capturedByName,
      'cdnUrl': cdnUrl,
      'filePath': filePath,
      'file_name': fileName,
      'file_size': fileSize,
      'readable_size': readableSize,
      'created_date': createdDate.toIso8601String(),
    };
  }

  // From Map (for DB retrieval)
  factory AuditFileInfoModel.fromMap(Map<String, dynamic> map) {
    return AuditFileInfoModel(
      auditId: map['auditId'],
      checkPointId: map['checkPointId'],
      capturedByName: map['capturedByName'] ?? "",
      capturedById: map['capturedById'] ?? 0,
      filePath: map['filePath'],
      cdnUrl: map['cdnUrl'] ?? "",
      fileName: map['file_name'],
      fileSize: map['file_size'],
      readableSize: map['readable_size'],
      createdDate: DateTime.parse(map['created_date']),
    );
  }
}
