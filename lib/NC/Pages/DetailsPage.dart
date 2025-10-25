import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:primal_app/Database/Controller/NcController.dart';
import 'package:primal_app/Database/Controller/UserController.dart';
import 'package:primal_app/Database/Dao/ActivityCategoryCheckPointDao.dart';
import 'package:primal_app/Database/Dao/Location4Dao.dart';
import 'package:primal_app/Database/Dao/NcDao.dart';
import 'package:primal_app/Database/Dao/NcNoteDao.dart';
import 'package:primal_app/Database/Dao/ProjectAreaDao.dart';
import 'package:primal_app/Database/Dao/UserDao.dart';
import 'package:primal_app/Database/Model/ActivityCategoryCheckPoint.dart';
import 'package:primal_app/Database/Model/Location4.dart';
import 'package:primal_app/Database/Model/NcNote.dart';
import 'package:primal_app/Database/Model/ProjectBuildingTower.dart';
import 'package:primal_app/Database/Model/User.dart';
import 'package:primal_app/ProjectStructure/AppTheme.dart';
import 'package:primal_app/ProjectStructure/Spacers.dart';
import 'package:primal_app/ProjectStructure/TextLabelPrimary.dart';
import 'package:primal_app/Utils/ThemeConstant.dart';

import '../../Database/Dao/ProjectBuildingTowerDao.dart';
import '../../Database/Dao/ProjectFloorLevelDao.dart';
import '../../Database/Model/Nc.dart';
import '../../Database/Model/ProjectArea.dart';
import '../../Database/Model/ProjectFloorLevel.dart';

class DetailsPage extends StatefulWidget {
  final int selIndex;
  final int? ncId;
  const DetailsPage({super.key,required this.selIndex, this.ncId});

  @override
  State<DetailsPage> createState() => _DetailsPageState();
}

class _DetailsPageState extends State<DetailsPage> {
  NcController ncController = Get.put(NcController());
  Nc? ncItem;
  bool _showAllComments = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async{
      if (widget.ncId != null){
        ncItem = await NcDao().getBySembastId(widget.ncId!);
      }else{
        ncItem = await NcDao().getBySembastId(ncController.ncList[widget.selIndex].sembastId!);
      }
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return ncItem != null ? Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        const SizedBox(height: 20),
        // Location Card
        _buildInfoCard(
          title: "Location",
          children: [
            Wrap(
              spacing: 0,
              children: [
                FutureBuilder<ProjectBuildingTower?>(
                  future: ProjectBuildingTowerDao().getByServerId(ncItem!.activityCategoryCheckPointId), // only one !
                  builder: (BuildContext context, AsyncSnapshot<ProjectBuildingTower?> snapshot) {
                    return snapshot.hasData ? _buildLocationChip(
                        "${snapshot.data!.buildingTowerName}",
                        0,3
                    ) : SizedBox.shrink();
                  },
                ),

                FutureBuilder<ProjectFloorLevel?>(
                  future: ProjectFloorLevelDao().getByServerId(ncItem!.projectFloorLevelId), // only one !
                  builder: (BuildContext context, AsyncSnapshot<ProjectFloorLevel?> snapshot) {
                    return snapshot.hasData ? _buildLocationChip("${snapshot.data!.buildingFloorLevelName}",1,ncItem!.location4 != 0 ? 4 :3) : SizedBox.shrink();
                  },
                ),


                FutureBuilder<ProjectArea?>(
                  future: ProjectAreaDao().getByServerId(ncItem!.projectAreaId),
                  builder: (BuildContext context, AsyncSnapshot<ProjectArea?> snapshot) {
                    return snapshot.hasData ? _buildLocationChip("${snapshot.data!.projectAreaName}",2,ncItem!.location4 != 0 ? 4 :3) : SizedBox.shrink();
                  },
                ),



                FutureBuilder<Location4?>(
                  future: Location4Dao().getByServerId(ncItem!.location4!),
                  builder: (BuildContext context, AsyncSnapshot<Location4?> snapshot) {
                    return snapshot.hasData ? _buildLocationChip("${snapshot.data!.location4Name}",3,ncItem!.location4 != 0 ? 4 :3) : SizedBox.shrink();
                  },
                ),
              ],
            ),
          ],
        ),

        const SizedBox(height: 20),
        // Critical Issue Banner
        Container(
          decoration: BoxDecoration(
            color: Color(0XFFE34C23),
            borderRadius: BorderRadius.circular(18),

          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16,vertical: 24),
            margin: const EdgeInsets.only(left: 6),
            decoration: BoxDecoration(
              color: Color(0XFFFEE2E2),
              borderRadius: BorderRadius.circular(12),

            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [


                Row(
                  children: [
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          text: "Observation: ",
                          style: AppTheme.textThemeV2.titleMedium!.copyWith(
                            fontSize: 16,
                            // fontWeight: FontWeight.bold,

                          ),
                          children: [
                            TextSpan(
                              text: ncItem!.observation,
                              style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                  fontSize: 16,
                                  color: ThemeConstant.COLOR_ENABLED
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 20),

        _buildInfoCard(
          title: "Personal Information",
          children: [
            _buildInfoRow("Last Updated by:", "${ncItem!.lastUpdatedByUserName}"),
            FutureBuilder<User?>(
              future: UserDao().getByServerId(ncItem!.assignedTo), // only one !
              builder: (BuildContext context, AsyncSnapshot<User?> snapshot) {
                return snapshot.hasData ?  _buildInfoRow("Assigned to:",   "${snapshot.data!.userName}") : SizedBox.shrink();
              },
            ),

          ],
        ),

        const SizedBox(height: 20),

        // Issue Details Card
        _buildInfoCard(
          title: "Issue Details",
          children: [
            FutureBuilder<ActivityCategoryCheckPoint?>(
              future: ActivityCategoryCheckPointDao().getByServerId(ncItem!.activityCategoryCheckPointId), // only one !
              builder: (BuildContext context, AsyncSnapshot<ActivityCategoryCheckPoint?> snapshot) {
                return snapshot.hasData ? _buildInfoRow("Item:", "${snapshot.data!.checkPointName}") : SizedBox.shrink();
              },
            ),

            Row(
              children: [
                TextLabelRegular(labelText: 'Severity',textColor: Colors.black.withOpacity(0.5),),

                CustomSpacers.width10,

                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                      color: Color(0XFFFEF9C3),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.grey.shade200)
                  ),
                  child: TextLabelRegular(
                    labelText: ncItem!.severity ?? "",
                    textColor: Color(0XFF854D0E),
                  ),
                ),
              ],
            ),
            _buildInfoRow("Approver:",  "${ncItem!.checkerName}"),
            _buildInfoRow("Expected Date:", "${DateFormat("dd MMM, yyyy").format(ncItem!.ncCreatedDate.add(Duration(days: ncItem!.estimatedDate!)))}"),
            // _buildInfoRow("Exp Date:", "${DateFormat("MMM-dd-yyyy").format(
            //     ncItem!.ncCreatedDate.add(Duration(days: ncItem!.estimatedDate!)))
            // }"),

          ],
        ),

        // const SizedBox(height: 20),
        if(ncItem!.rootCause != "")...[
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Color(0XFFF9FAFB),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const TextLabelSemiBold(
                  labelText: "Root Cause",
                ),
                const SizedBox(height: 12),
                TextLabelRegular(labelText: "${ncItem!.rootCause}")
              ],
            ),
          ),
        ],

        if(ncItem!.actionPlan != "")...[
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Color(0XFFF9FAFB),
              borderRadius: BorderRadius.circular(12),
            ),
            child:  Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const TextLabelSemiBold(
                  labelText: "Corrective Action Plan",
                ),
                SizedBox(height: 12),
                TextLabelRegular(labelText: "${ncItem!.actionPlan}")
              ],
            ),
          ),
        ],
        if(ncItem!.correctionDetail != "")...[
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Color(0XFFF9FAFB),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const TextLabelSemiBold(
                  labelText: "Correction Details",
                ),
                const SizedBox(height: 12),
                TextLabelRegular(labelText: "${ncItem!.correctionDetail}")
              ],
            ),
          ),
        ],

        const SizedBox(height: 20),

        // Latest Comments
        _buildInfoCard(
          title: "Latest Comments",
          children: [

            FutureBuilder<List<NcNote?>>(
              future: NcNoteDao().getNotesByNcId(ncItem!.sembastId!),
              builder: (BuildContext context, AsyncSnapshot<List<NcNote?>> snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Column(
                        children: [
                          SizedBox(height: 16),
                          Icon(Icons.chat_bubble_outline, size: 40, color: Colors.grey),
                          SizedBox(height: 16),
                          Text(
                            "No comments available",
                            style: TextStyle(color: Colors.grey),
                          ),
                          SizedBox(height: 16),
                        ],
                      ),
                    ],
                  );
                }

                final allComments = snapshot.data!;
                // final allComments =
                // [
                //   NcNote(ncId: 1, noteText: "1", createdAt: DateTime.now(), createdBy: 1,isSynced: true),
                //   NcNote(ncId: 2, noteText: "2", createdAt: DateTime.now(), createdBy: 2,isSynced: true),
                //   NcNote(ncId: 3, noteText: "3", createdAt: DateTime.now(), createdBy: 3,isSynced: true),
                //   NcNote(ncId: 4, noteText: "4", createdAt: DateTime.now(), createdBy: 4,isSynced: true),
                //   NcNote(ncId: 5, noteText: "5", createdAt: DateTime.now(), createdBy: 5,isSynced: true),
                //   NcNote(ncId: 6, noteText: "6", createdAt: DateTime.now(), createdBy: 6,isSynced: true),
                // ];

                final commentsToShow =
                _showAllComments ? allComments : allComments.take(3).toList();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: commentsToShow.length,
                      itemBuilder: (context, index) {
                        final item = commentsToShow[index];
                        return Container(
                          padding: const EdgeInsets.all(12),
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TextLabelMedium(
                                labelText: item!.noteText,
                                copyWith: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              vSpacer(4),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  FutureBuilder<User?>(
                                    future: UserDao().getByServerId(item.createdBy),
                                    builder: (BuildContext context,
                                        AsyncSnapshot<User?> userSnapshot) {
                                      return userSnapshot.hasData
                                          ? Expanded(
                                        child: TextLabelRegular(
                                          labelText:
                                          "By ${userSnapshot.data!.userName}",
                                          copyWith: TextStyle(
                                            color: Colors.grey.shade700,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                      )
                                          : const SizedBox.shrink();
                                    },
                                  ),
                                  TextLabelRegular(
                                    labelText: DateFormat("dd MMM, yyyy hh:mm a")
                                        .format(item.createdAt),
                                    copyWith: TextStyle(
                                      color: Colors.grey.shade400,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                              )
                            ],
                          ),
                        );
                      },
                    ),

                    if (allComments.length > 3)
                      Center(
                        child: TextButton(
                          onPressed: () {
                            setState(() {
                              _showAllComments = !_showAllComments;
                            });
                          },
                          child: Text(
                            _showAllComments ? "Show Less" : "Show More",
                            style: const TextStyle(
                              color: Colors.blue,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            )


            // FutureBuilder<List<NcNote?>>(
            //   future: NcNoteDao().getNotesByNcId(ncItem!.sembastId!), // only one !
            //   builder: (BuildContext context, AsyncSnapshot<List<NcNote?>> snapshot) {
            //     return snapshot.hasData && snapshot.data != null && snapshot.data!.isNotEmpty ?
            //     ListView.builder(
            //       shrinkWrap: true,
            //         reverse: true,
            //         physics: NeverScrollableScrollPhysics(),
            //         itemCount: snapshot.data!.length,
            //         itemBuilder: (context, index) {
            //           final item = snapshot.data![snapshot.data!.length - 1 - index];
            //           return (index<3)?Container(
            //             padding: const EdgeInsets.all(12),
            //             margin: const EdgeInsets.symmetric(vertical: 6),
            //             decoration: BoxDecoration(
            //               color: Colors.white,
            //               borderRadius: BorderRadius.circular(12),
            //             ),
            //             child: Column(
            //               crossAxisAlignment: CrossAxisAlignment.start,
            //               children: [
            //                 TextLabelMedium(labelText: snapshot.data![index]!.noteText,
            //                   copyWith: const TextStyle(
            //                       color: Colors.black,
            //                       fontSize: 16,
            //                       fontWeight: FontWeight.w400
            //                   ),),
            //                 vSpacer(4),
            //                 Row(
            //                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //                   crossAxisAlignment: CrossAxisAlignment.start,
            //                   children: [
            //                     FutureBuilder<User?>(
            //                       future: UserDao().getByServerId(snapshot.data![index]!.createdBy), // only one !
            //                       builder: (BuildContext context, AsyncSnapshot<User?> userSnapshot) {
            //                         return userSnapshot.hasData ?
            //                         Expanded(
            //                           child: TextLabelRegular(
            //                             labelText: "By ${userSnapshot.data!.userName}",
            //                             copyWith: TextStyle(
            //                                 color: Colors.grey.shade700,
            //                                 fontSize: 12,
            //                                 fontWeight: FontWeight.w400
            //                             ),
            //                           ),
            //                         ) : SizedBox.shrink();
            //                       },
            //                     ),
            //                     TextLabelRegular(
            //                       labelText: DateFormat("dd MMM, yyyy hh:mm a").format(snapshot.data![index]!.createdAt),
            //                       copyWith: TextStyle(
            //                           color: Colors.grey.shade400,
            //                           fontSize: 12,
            //                           fontWeight: FontWeight.w400
            //                       ),
            //                     ),
            //                   ],
            //                 )
            //               ],
            //             )
            //
            //           ):SizedBox.shrink();
            //         },
            //     ):
            //     const Row(
            //       mainAxisAlignment: MainAxisAlignment.center,
            //       children: [
            //         Column(
            //           children: [
            //             SizedBox(height: 16),
            //             Icon(Icons.chat_bubble_outline, size: 40, color: Colors.grey),
            //             SizedBox(height: 16),
            //             Text(
            //               "No comments available",
            //               style: TextStyle(color: Colors.grey),
            //             ),
            //             SizedBox(height: 16),
            //           ],
            //         ),
            //       ],
            //     );
            //   },
            // ),

          ],
        ),
        const SizedBox(height: 20),
      ],
    ) : SizedBox.shrink();
  }

  static Widget _buildInfoCard({required String title, required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color(0XFFF9FAFB),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextLabelSemiBold(
            labelText: title,
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _buildInfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _buildInfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4),
      color: Color(0XFFF9FAFB),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextLabelRegular(labelText: label,textColor: Colors.black.withOpacity(0.5),),
          CustomSpacers.width10,
          Expanded(child: TextLabelMedium(labelText: value,
              copyWith: AppTheme.textThemeV2.titleMedium!.copyWith(
                fontSize: 15
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _buildLocationChip extends StatelessWidget {
  final String label;
  final int position;
  final int totalLength;
  const _buildLocationChip(this.label, this.position, this.totalLength);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: TextLabelMedium(labelText: label,),
        ),
        position != totalLength -1  ? Icon(Icons.arrow_forward_outlined, size: 18,) : SizedBox.shrink()
      ],
    );
  }
}
