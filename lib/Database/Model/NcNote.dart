class NcNote {
  int? sembastId; // local sembast id
  int? intId;     // server id

  int ncId;       // linked NC id
  String noteText;
  DateTime createdAt;
  // DateTime? updatedAt;
  int createdBy;  // userId of creator
  bool isSynced;

  NcNote({
    this.sembastId,
    this.intId,
    required this.ncId,
    required this.noteText,
    required this.createdAt,
    // this.updatedAt,
    required this.createdBy,
    required this.isSynced,
  });

  /// Convert NcNote -> Map
  Map<String, dynamic> toMap() {
    return {
      'intId': intId,
      'ncId': ncId,
      'noteText': noteText,
      'createdAt': createdAt.toIso8601String(),
      // 'updatedAt': updatedAt?.toIso8601String(),
      'createdBy': createdBy,
      'isSynced': isSynced,
    };
  }

  /// Convert Map -> NcNote
  static NcNote fromMap(Map<String, dynamic> map) {
    return NcNote(
      intId: map['intId'],
      ncId: map['ncId'],
      noteText: map['noteText'],
      createdAt: DateTime.parse(map['createdAt']),
      // updatedAt: map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : null,
      createdBy: map['createdBy'],
      isSynced: map['isSynced'] != "" ? (map['isSynced'] ?? true) : true,
      // isSynced: map['isSynced'],
    );
  }
}
