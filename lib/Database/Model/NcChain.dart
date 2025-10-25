class NcChain {
  int? sembastId; // local sembast id
  int? intId;     // server id

  int ncId;       // linked NC id
  int projectId;
  int createdById;
  int? updatedById;
  int? assignedTo;
  String nc_status;
  DateTime createdAt;
  DateTime? updatedAt;
  bool isSynced;

  NcChain({
    this.sembastId,
    this.intId,
    required this.nc_status,
    required this.projectId,
    this.assignedTo,
    required this.ncId,
    required this.createdById,
    this.updatedById,
    required this.createdAt,
    this.updatedAt,
    required this.isSynced
  });

  /// Convert NcChain -> Map
  Map<String, dynamic> toMap() {
    return {
      'intId': intId,
      'nc_status': nc_status,
      'projectId': projectId,
      'ncId': ncId,
      'assignedTo': assignedTo,
      'createdById': createdById,
      'updatedById': updatedById,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'isSynced': isSynced,
    };
  }

  /// Convert Map -> NcChain
  static NcChain fromMap(Map<String, dynamic> map) {
    return NcChain(
      intId: map['intId'],
      nc_status: map['nc_status'],
      projectId: map['projectId'],
      ncId: map['ncId'],
      assignedTo: map['assignedTo'] != ""?map['assignedTo']:null,
      createdById: map['createdById'],
      updatedById: map['updatedById'],
      isSynced: map['isSynced'] == "" ? false : map['isSynced'] ?? false,
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : DateTime.now(),
    );
  }
}
