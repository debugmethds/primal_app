class FileInfoModel {
  int? sembastId;             // Local Sembast record key
  final int ncId;             // Link file to an NC
  final String filePath;      // Full path where file is saved
  final String cdnUrl;
  final String fileName;      // Just the name (e.g., "edited_20250921_153045.jpg")
  final int capturedById;      // Just the name (e.g., "edited_20250921_153045.jpg")
  final String capturedByName;      // Just the name (e.g., "edited_20250921_153045.jpg")
  final int fileSize;         // File size in bytes
  final String readableSize;  // Human-readable size (KB, MB, etc.)
  final DateTime createdDate; // Date & time when saved

  FileInfoModel({
    this.sembastId,
    required this.ncId,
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
      'nc_id': ncId,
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
  factory FileInfoModel.fromMap(Map<String, dynamic> map) {
    return FileInfoModel(
      ncId: map['nc_id'],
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
