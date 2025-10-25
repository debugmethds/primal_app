import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:primal_app/Database/Dao/AuditDetailDao.dart';
import 'package:primal_app/Database/Dao/NcDao.dart';
import 'package:primal_app/Database/Model/ActivityCategoryCheckPoint.dart';
import 'package:primal_app/Database/Model/AuditDetail.dart';
import 'package:primal_app/Database/Model/Nc.dart';
import 'package:primal_app/ProjectStructure/CustomAppBar.dart';
import 'package:primal_app/ProjectStructure/TextLabelPrimary.dart';
import 'package:primal_app/Utils/ThemeConstant.dart';

import '../../Database/Controller/ActivityCategoryCheckPointController.dart';
import '../../ProjectStructure/CustomNavigator.dart';
import '../../ProjectStructure/Spacers.dart';
import '../../Routing/AppRoutes.dart';
import '../Controller/AuditController.dart';

class CheckpointListPage extends StatefulWidget {
  final String selCategoryName, selCategoryId,selTradeId,selActivityId;
  final String selectedLocation1, selectedLocation2,selectedLocation3;
  final String? selectedLocation4;
  const CheckpointListPage({super.key,required this.selCategoryName,
    required this.selectedLocation1,required this.selectedLocation2,
    required this.selectedLocation3,required this.selectedLocation4,
    required this.selCategoryId,required this.selTradeId,
    required this.selActivityId});

  @override
  State<CheckpointListPage> createState() => _CheckpointListPageState();
}

class _CheckpointListPageState extends State<CheckpointListPage> {
  AuditController auditController = Get.put(AuditController());
  ActivityCategoryCheckPointController checkpointController = ActivityCategoryCheckPointController();

  Color _getColorByType(String type) {
    switch (type) {
      case "PASS":
        return Colors.green;
      case "NC":
        return Colors.orange;
      case "NA":
        return Colors.blue;
      case "Pending Checkpoints":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
  Color _getBgColorByResult(String result) {
    switch (result) {
      case "PASS":
        return const Color(0xFFE8F5E9); // light green
      case "NC":
        return const Color(0xFFFFF3E0); // light orange
      case "NA":
        return const Color(0xFFE3F2FD); // light blue
      default:
        return const Color(0xFFF5F5F5); // light grey
    }
    // switch (result.toUpperCase()) {
    //   case 'PASS':
    //     return const Color(0xFFE8F5E9);
    //   case 'NC':
    //     return const Color(0xFFFFEBEE);
    //   case 'NA':
    //     return const Color(0xFFE3F2FD);
    //   default:
    //     return const Color(0xFFF5F5F5);
    // }
  }


  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async{
      await checkpointController.loadByCategoryId(
          int.parse(widget.selCategoryId)
      );
      checkFilledCheckpoints();
      await auditController.getActiveAuditList(buildingId:widget.selectedLocation1);
    });
  }

  checkFilledCheckpoints() async{
    List<AuditDetail> list = await AuditDetailDao().getByActivityCategoryIdAndResults(auditController.activeAuditCycleDateModel.value!.intId!, int.parse(widget.selCategoryId), ['All']);
    print("filled list for activity category id ${widget.selCategoryId} length ${list.length}>>> ");
      checkpointController.checkPoints.forEach((element) {
        element.bgColor = _getColorByType("");
        list.forEach((e){
          print("element.bgColor>>> ${e.result}");
        if (e.activityCategoryCheckPointId == element.intId!){
          element.bgColor = _getColorByType(e.result!);
          print("element.bgColor>>> ${element.bgColor}");
        }
      },);

        print("element.bgColor>>> ${element.bgColor}");


    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: (){
        CustomNavigator.pop(result: "backFromCheckpoint");
        return Future.value(false);
      },
      child: Scaffold(
        appBar: CustomAppBar(
          title: widget.selCategoryName,
          showBackButton: true,
          onBack: (){
            CustomNavigator.pop(result: "backFromCheckpoint");
          },
        ),
        body:Obx(() {
          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            physics: const BouncingScrollPhysics(),
            itemCount: checkpointController.checkPoints.length,
            itemBuilder: (context, position) {
              var listItem = checkpointController.checkPoints[position];

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6.0),
                child: FutureBuilder<List<AuditDetail>?>(
                  future: AuditDetailDao().getByActivityCategoryIdAndResults(
                    auditController.activeAuditCycleDateModel.value!.intId!,
                    int.parse(widget.selCategoryId),
                    ['All'],
                  ),
                  builder: (context, snapshot) {
                    String result = '';
                    bool isFound = false;

                    if (snapshot.hasData) {
                      for (var e in snapshot.data!) {
                        if (e.activityCategoryCheckPointId == listItem.intId!) {
                          result = e.result ?? '';
                          if (result.isNotEmpty) isFound = true;
                          break;
                        }
                      }
                    }

                    final bgColor = _getBgColorByResult(result);

                    return InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () async {
                        var routeParams =
                            "?selCategoryName=${widget.selCategoryName}"
                            "&selCategoryId=${widget.selCategoryId}"
                            "&selCheckPointName=${listItem.checkPointName}"
                            "&selCheckPointId=${listItem.intId}"
                            "&selTradeId=${widget.selTradeId}"
                            "&selActivityId=${widget.selActivityId}"
                            "&selectedLocation1=${widget.selectedLocation1}"
                            "&selectedLocation2=${widget.selectedLocation2}"
                            "&selectedLocation3=${widget.selectedLocation3}"
                            "&auditId=${auditController.activeAuditCycleDateModel.value!.intId!}";

                        if (widget.selectedLocation4 != null &&
                            widget.selectedLocation4 != "null" &&
                            widget.selectedLocation4 != "") {
                          routeParams += "&location4=${widget.selectedLocation4}"
                              "&estimatedDays=${listItem.days}";
                        }

                        var navResult =
                        await CustomNavigator.pushTo("${Routes.FILL_CHECKPOINTS}$routeParams");

                        checkFilledCheckpoints();
                        updateCheckpointList(navResult, listItem);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: bgColor,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding:
                          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // ✅ Left Icon
                              Container(
                                height: 42,
                                width: 42,
                                decoration: BoxDecoration(
                                  color: isFound
                                      ? Colors.white.withOpacity(0.9)
                                      : Colors.white.withOpacity(0.6),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  isFound
                                      ? CupertinoIcons.check_mark_circled_solid
                                      : CupertinoIcons.question_circle_fill,
                                  color:
                                  isFound ? Colors.green : Colors.grey.shade600,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 12),

                              // ✅ Content
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      listItem.checkPointName,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    result.isNotEmpty
                                        ? Row(
                                      children: [
                                        Text(
                                          "Result: ",
                                          style: TextStyle(
                                            color: Colors.grey.shade700,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        Text(
                                          result,
                                          style: TextStyle(
                                            color: _getColorByType(result),
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Spacer(),
                                        if(result == "NC")...[
                                          FutureBuilder<AuditDetail?>(
                                            future: AuditDetailDao().getByAuditAndCheckPoint(auditController.activeAuditCycleDateModel.value!.intId!,listItem.intId!),
                                            builder: (BuildContext context, AsyncSnapshot<AuditDetail?> snapshot) {
                                              return snapshot.hasData ? snapshot.data!.ncId != null?
                                              InkWell(
                                                onTap: (){
                                                  CustomNavigator.pushTo("${Routes.NC_REVIEW_DETAIL}?ncId=${snapshot.data!.ncId}");
                                                },
                                                child: Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 16,vertical: 4),
                                                  decoration:  const BoxDecoration(
                                                      color: ThemeConstant.COLOR_ENABLED,
                                                      borderRadius: BorderRadius.all(Radius.circular(20))
                                                  ),
                                                  child: Text(
                                                    "Id: ${snapshot.data!.ncId}",
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 13,
                                                      fontWeight: FontWeight.w600,

                                                    ),
                                                  ),
                                                ),
                                              ) : SizedBox.shrink() : SizedBox.shrink();
                                            },
                                          ),

                                        ]

                                      ],
                                    )
                                        : const SizedBox.shrink(),
                                  ],
                                ),
                              ),

                              const Icon(
                                Icons.keyboard_arrow_right_rounded,
                                color: Colors.black45,
                                size: 22,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        })


      ),
    );
  }

  void updateCheckpointList(result, ActivityCategoryCheckPoint listItem) {
     print('result>217>> $result');
    if(result != null){
      listItem.isAssessmentFilled = true;
      listItem.bgColor = _getColorByType(result);
      setState(() {});
    }
  }
}
