import 'package:get_storage/get_storage.dart';

final prefServices = PreferenceManager();

class PreferenceManager {
  final storage = GetStorage();

  saveUserRole({required String userRole}) async {
    storage.write('userRole', userRole);
  }

  Future<String> getUserRole() async {
    return storage.read('userRole') ?? "";
  }

  saveLastSync({required String lastSync}) async {
    storage.write('lastSync', lastSync);
  }

  Future<String> getLastSync() async {
    return storage.read('lastSync') ?? "";
  }

  saveEmail({required String email}) async {
    storage.write('email', email);
  }

  String getEmail() {
    return storage.read('email') ?? "";
  }

  saveLogin({required bool isLoggedIn}) async {
    storage.write('isLoggedIn', isLoggedIn);
  }

  Future<bool> getLogin() async {
    return storage.read('isLoggedIn') ?? false;
  }

  saveToken({required String? token}) async {
    storage.write('token', token);
  }

  String getToken() {
    return storage.read('token') ?? "";
  }

  saveProfileId({required String? profileId}) async {
    storage.write('profileId', profileId);
  }

  String getProfileId() {
    return storage.read('profileId') ?? "";
  }

  saveUserId({required int? userId}) async {
    storage.write('userId', userId);
  }

  int getUserId() {
    return storage.read('userId') ?? 0;
  }

  saveName({required String? name}) async {
    storage.write('name', name);
  }

  String getName() {
    return storage.read('name') ?? "";
  }

  saveSelProjectId({required int? selProjectId}) async {
    storage.write('selProjectId', selProjectId);
  }

  int getSelProjectId() {
    return storage.read('selProjectId') ?? 0;
  }


  savePhone({required String? phone}) async {
    storage.write('phone', phone);
  }

  String getPhone() {
    return storage.read('phone') ?? "";
  }
}
