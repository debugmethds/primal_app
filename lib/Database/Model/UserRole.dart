class UserRole {
  int? sembastId; // local sembast id
  int? intId;     // server id

  int userId;
  int roleId;
  DateTime userRoleCreatedDate;

  UserRole({
    this.sembastId,
    this.intId,
    required this.userId,
    required this.roleId,
    required this.userRoleCreatedDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'intId': intId,
      'user_id': userId,
      'role_id': roleId,
      'user_role_created_date': userRoleCreatedDate.toIso8601String(),
    };
  }

  factory UserRole.fromMap(Map<String, dynamic> map) {
    return UserRole(
      intId: map['intId'],
      userId: map['user_id'],
      roleId: map['role_id'],
      userRoleCreatedDate: DateTime.parse(map['user_role_created_date']),
    );
  }
}
