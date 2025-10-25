import 'package:primal_app/Utils/FlavorConfig.dart';

class NcConstants {

  static const String NC_STATUS_NEW = "NEW";
  static const String NC_STATUS_OPEN = "OPEN";
  static const String NC_STATUS_APPROVER_OPEN = "APPROVER-OPEN";
  static const String NC_STATUS_REOPEN = "REOPEN";
  static const String NC_STATUS_RECTIFIED = "RECTIFIED";
  static const String NC_STATUS_COMPLETED = "COMPLETED";
  static const String NC_STATUS_CLOSED = "CLOSED";
  static const String NC_STATUS_CONFIIRM_CLOSED = "CONFIRM-CLOSED";
  static const String NC_STATUS_DUPLICATE_CLOSED = "DUPLICATED-CLOSED";
  static const String NC_STATUS_DUPLICATE_APPROVED = "DUPLICATED-APPROVED";
  static const String NC_STATUS_IMCOMPLETE_CLOSED = "INCOMPLETE-CLOSED";
  static const String NC_STATUS_IMCOMPLETE_APPROVED = "INCOMPLETE-APPROVED";

  static const List<String> NC_STATUS_LIST = [
    NC_STATUS_NEW,
    NC_STATUS_OPEN,
    NC_STATUS_APPROVER_OPEN,
    NC_STATUS_REOPEN,
    NC_STATUS_RECTIFIED,
    NC_STATUS_COMPLETED,
    NC_STATUS_CLOSED,
    NC_STATUS_CONFIIRM_CLOSED,
    NC_STATUS_DUPLICATE_CLOSED,
    NC_STATUS_DUPLICATE_APPROVED,
    NC_STATUS_IMCOMPLETE_CLOSED,
    NC_STATUS_IMCOMPLETE_APPROVED,
  ];

  static String getStatusName(String statusName){

    String name = "";

    if (statusName == NC_STATUS_NEW){
      name = "Offline";
    }
    if (statusName == NC_STATUS_OPEN){
      name = "Open";
    }
    if (statusName == NC_STATUS_APPROVER_OPEN){
      name = "Open";
    }
    if (statusName == NC_STATUS_REOPEN){
      name = "Open";
    }
    if (statusName == NC_STATUS_RECTIFIED){
      name = "Rectified";
    }
    if (statusName == NC_STATUS_COMPLETED){
      name = "Closed";
    }
    if (statusName == NC_STATUS_CLOSED){
      name = "Closed";
    }
    if (statusName == NC_STATUS_CONFIIRM_CLOSED){
      name = "Approved";
    }
    if (statusName == NC_STATUS_DUPLICATE_CLOSED){
      name = "Closed";
    }
    if (statusName == NC_STATUS_DUPLICATE_APPROVED){
      name = "Approved";
    }
    if (statusName == NC_STATUS_IMCOMPLETE_CLOSED){
      name = "Closed";
    }
    if (statusName == NC_STATUS_IMCOMPLETE_APPROVED){
      name = "Approved";
    }

    return name;
  }

}
