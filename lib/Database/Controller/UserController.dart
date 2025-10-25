import 'package:get/get.dart';
import 'package:primal_app/Database/Dao/UserDao.dart';
import 'package:primal_app/Database/Model/User.dart';
import 'package:primal_app/Utils/NcContants.dart';
import 'package:primal_app/Utils/PreferenceManager.dart';

class UserController extends GetxController {
  final UserDao _dao = UserDao();

  /// Reactive variables
  var users = <User>[].obs;
  var intimateUserList = <User>[].obs;
  var approverUserList = <User>[].obs;
  var selectedUser = Rx<User?>(null);
  var isLoading = false.obs;
  RxString currentUserRole = "".obs;


  Future<String> getCurrentUserRole() async{
    var myEmail = await PreferenceManager().getEmail();
    User? myUser = await selectByEmail(myEmail);
    var myRole = myUser?.roleEnum;
    if (myRole != null){
      currentUserRole.value = myRole;
      print("Current user role ${currentUserRole.value}");
      return myRole;
    }else{
      return "";
    }
  }

  Future<void> getUsersToIntimate() async{
    intimateUserList.clear();
    var myEmail = await PreferenceManager().getEmail();
    User? myUser = await selectByEmail(myEmail);
    if (myUser != null){
      print("my user came ${myUser.userEmail} and role ${myUser.roleEnum}");
      var myRole = myUser.roleEnum;
      var myUserId = await PreferenceManager().getUserId();
      var tempList1 = await loadUsersByRoleEnum("MAKER");
      var tempList2 = await loadUsersByRoleEnum("CHECKER");
      var tempList3 = await loadUsersByRoleEnum("APPROVER");
      var tempList4 = await loadUsersByRoleEnum("MANAGEMENT");
      tempList1.forEach((e){
        if (e.intId != myUserId){
          intimateUserList.add(e);
        }
      });
      tempList2.forEach((e){
        if (e.intId != myUserId){
          intimateUserList.add(e);
        }
      });
      tempList3.forEach((e){
        if (e.intId != myUserId){
          intimateUserList.add(e);
        }
      });
      tempList4.forEach((e){
        if (e.intId != myUserId){
          intimateUserList.add(e);
        }
      });
      // if (myRole == "MAKER"){
      //   var tempList = await loadUsersByRoleEnum("CHECKER");
      //   approverUserList.addAll(tempList);
      // }
      // if (myRole == "CHECKER"){
      //   var tempList1 = await loadUsersByRoleEnum("MAKER");
      //   var tempList2 = await loadUsersByRoleEnum("APPROVER");
      //   approverUserList.addAll(tempList1);
      //   approverUserList.addAll(tempList2);
      // }
      // if (myRole == "APPROVER"){
      //   var tempList1 = await loadUsersByRoleEnum("CHECKER");
      //   var tempList2 = await loadUsersByRoleEnum("MANAGEMENT");
      //   approverUserList.addAll(tempList1);
      //   approverUserList.addAll(tempList2);
      // }
      // if (myRole == "MANAGEMENT"){
      //   var tempList = await loadUsersByRoleEnum("APPROVER");
      //   approverUserList.addAll(tempList);
      // }
      print("my role $myRole");
      print("final length ${approverUserList.length}");
    }else{
      print("my user came null");
    }

  }

  Future<void> getUsersToApprove({required ncStatus,required ctaEnum}) async{
    approverUserList.clear();
    var myEmail = await PreferenceManager().getEmail();
    User? myUser = await selectByEmail(myEmail);
    if (myUser != null){
      print("my user came ${myUser.userEmail} and role ${myUser.roleEnum}");
      var myRole = myUser.roleEnum;
      if (myRole == "MAKER"){
        var tempList = await loadUsersByRoleEnum("CHECKER");
        approverUserList.addAll(tempList);
      }
      if (myRole == "CHECKER"){
        if (ncStatus == NcConstants.NC_STATUS_NEW){
          var tempList1 = await loadUsersByRoleEnum("MAKER");
          approverUserList.addAll(tempList1);
        }

        if (ncStatus == NcConstants.NC_STATUS_OPEN){
          var tempList1 = await loadUsersByRoleEnum("MAKER");
          approverUserList.addAll(tempList1);
        }

        if (ncStatus == NcConstants.NC_STATUS_REOPEN){
          if(ctaEnum == "ASSIGN"){
            var tempList2 = await loadUsersByRoleEnum("MAKER");
            approverUserList.addAll(tempList2);
          }else if(ctaEnum == "CLOSE") {
            var tempList1 = await loadUsersByRoleEnum("APPROVER");
            approverUserList.addAll(tempList1);
          }

        }

        if (ncStatus == NcConstants.NC_STATUS_APPROVER_OPEN){

          if(ctaEnum == "SAVE_ASSIGN"){
            var tempList2 = await loadUsersByRoleEnum("MAKER");
            approverUserList.addAll(tempList2);
          }else {
            var tempList1 = await loadUsersByRoleEnum("APPROVER");
            approverUserList.addAll(tempList1);
          }
        }

        if (ncStatus == NcConstants.NC_STATUS_RECTIFIED){
          if(ctaEnum == "REOPEN"){
            var tempList2 = await loadUsersByRoleEnum("MAKER");
            approverUserList.addAll(tempList2);
          }else if(ctaEnum == "CLOSE"){
            var tempList1 = await loadUsersByRoleEnum("APPROVER");
            approverUserList.addAll(tempList1);
          }
          // var tempList1 = await loadUsersByRoleEnum("APPROVER");
          // var tempList2 = await loadUsersByRoleEnum("MAKER");
          // approverUserList.addAll(tempList1);
          // approverUserList.addAll(tempList2);
        }

        // approverUserList.addAll(tempList2);
      }
      if (myRole == "APPROVER"){

        if (ncStatus == NcConstants.NC_STATUS_DUPLICATE_CLOSED || ncStatus == NcConstants.NC_STATUS_IMCOMPLETE_CLOSED){
          var tempList1 = await loadUsersByRoleEnum("MANAGEMENT");
          approverUserList.addAll(tempList1);
        }else{

          var tempList2 = await loadUsersByRoleEnum("CHECKER");
          approverUserList.addAll(tempList2);

          // if(ctaEnum == "REOPEN" || ctaEnum == "SAVE"){
          //   var tempList2 = await loadUsersByRoleEnum("CHECKER");
          //   approverUserList.addAll(tempList2);
          // }
          // var tempList1 = await loadUsersByRoleEnum("CHECKER");
          // var tempList2 = await loadUsersByRoleEnum("MAKER");
          // approverUserList.addAll(tempList1);
          // approverUserList.addAll(tempList2);
        }

        // if (ncStatus == NcConstants.NC_STATUS_OPEN){
        //   approverUserList.clear();
        //   var tempList1 = await loadUsersByRoleEnum("CHECKER");
        //   approverUserList.addAll(tempList1);
        // }

      }
      if (myRole == "MANAGEMENT"){
        var tempList = await loadUsersByRoleEnum("APPROVER");
        approverUserList.addAll(tempList);
      }
      print("my role $myRole");
      print("final length ${approverUserList.length}");
    }else{
      print("my user came null");
    }

  }

  /// Load all users
  Future<void> loadAll() async {
    isLoading.value = true;
    final list = await _dao.getAll();
    users.assignAll(list);
    isLoading.value = false;
  }

  /// Insert
  Future<void> addUser(User user) async {
    final id = await _dao.insert(user);
    user.sembastId = id;
    users.add(user);
  }

  /// Update
  Future<void> updateUser(User user) async {
    await _dao.update(user);

    final index = users.indexWhere((u) => u.intId == user.intId);
    if (index != -1) {
      users[index] = user;
      users.refresh();
    }
  }

  /// Delete
  Future<void> deleteUser(int intId) async {
    await _dao.delete(intId);
    users.removeWhere((u) => u.intId == intId);
  }

  /// Get user by email
  Future<User?> selectByEmail(String email) async {
    final user = await _dao.getUserByEmail(email);
    return user;
  }

  // Load users by roleEnum
  Future<List<User>> loadUsersByRoleEnum(String roleEnum) async {
    isLoading.value = true;
    final list = await _dao.getUsersByRoleEnum(roleEnum);
    isLoading.value = false;
    return list;
  }

  /// Get user by email
  Future<User?> getBySembastId(int sembastId) async {
    final user = await _dao.getBySembastId(sembastId);
    return user;
  }


}
