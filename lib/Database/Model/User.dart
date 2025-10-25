class User {
  int? sembastId; // local sembast record key
  int? intId;     // server id
  String userName;
  String userEmail;
  String roleEnum;
  String userUsername;
  String userPassword;
  String? userPhone; // NEW: user's phone number
  String? userDeviceId;
  String? userDeviceToken;
  String? userAppVersion;
  DateTime? userLastLogin;
  DateTime? userLastSync;
  String userBlockStatus; // 'Y' or 'N'


  User({
    this.sembastId,
    this.intId,
    required this.userName,
    required this.roleEnum,
    required this.userEmail,
    required this.userUsername,
    required this.userPassword,
    this.userPhone, // NEW
    this.userDeviceId,
    this.userDeviceToken,
    this.userAppVersion,
    this.userLastLogin,
    this.userLastSync,
    required this.userBlockStatus,

  });

  Map<String, dynamic> toMap() {
    return {
      'intId': intId, // keep server id separate
      'userName': userName,
      'roleEnum': roleEnum,
      'userEmail': userEmail,
      'userUsername': userUsername,
      // 'userPassword': userPassword,
      'userPhone': userPhone, // NEW
      'userDeviceId': userDeviceId,
      'userDeviceToken': userDeviceToken,
      'userAppVersion': userAppVersion,
      'userLastLogin': userLastLogin?.toIso8601String(),
      'userLastSync': userLastSync?.toIso8601String(),
      'userBlockStatus': userBlockStatus,

    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      intId: map['intId'], // server id
      userName: map['userName'],
      userEmail: map['userEmail'],
      roleEnum: map['roleEnum'] ?? "",
      userUsername: map['userName'],
      userPassword: map['userPassword'] ?? "",
      userPhone: map['userPhone'], // NEW
      userDeviceId: map['userDeviceId'],
      userDeviceToken: map['userDeviceToken'],
      userAppVersion: map['userAppVersion'],
      userLastLogin: map['userLastLogin'] != null ? DateTime.parse(map['userLastLogin']) : null,
      userLastSync: map['userLastSync'] != null ? DateTime.parse(map['userLastSync']) : null,
      userBlockStatus: map['userBlockStatus'] ?? "",

    );
  }
}
