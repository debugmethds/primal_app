class UserRoleMaster {
  int? sembastId; // local sembast id
  int? intId;     // server id

  String roleName;
  String roleStatus; // 'Y' or 'N'
  DateTime roleCreatedDate;

  UserRoleMaster({
    this.sembastId,
    this.intId,
    required this.roleName,
    this.roleStatus = "Y",
    required this.roleCreatedDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'intId': intId,
      'role_name': roleName,
      'role_status': roleStatus,
      'role_created_date': roleCreatedDate.toIso8601String(),
    };
  }

  factory UserRoleMaster.fromMap(Map<String, dynamic> map) {
    return UserRoleMaster(
      intId: map['intId'],
      roleName: map['role_name'],
      roleStatus: map['role_status'] ?? "Y",
      roleCreatedDate: DateTime.parse(map['role_created_date']),
    );
  }
}
