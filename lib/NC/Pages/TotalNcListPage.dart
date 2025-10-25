import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:primal_app/Database/Controller/FileInfoController.dart';
import 'package:primal_app/Database/Controller/ProjectController.dart';
import 'package:primal_app/Database/Model/Nc.dart';
import 'package:primal_app/ProjectStructure/BorderButtonV2Medium.dart';
import 'package:primal_app/ProjectStructure/CustomAppBar.dart';
import 'package:primal_app/ProjectStructure/PrimaryButtonV2Medium.dart';
import 'package:primal_app/ProjectStructure/ShowMessages.dart';

import '../../Database/Controller/ActivityController.dart';
import '../../Database/Controller/NcController.dart';
import '../../Database/Controller/UserController.dart';
import '../../ProjectStructure/AppTheme.dart';
import '../../ProjectStructure/BorderButtonV2.dart';
import '../../ProjectStructure/CustomNavigator.dart';
import '../../ProjectStructure/DropDownSecondary.dart';
import '../../ProjectStructure/Loader.dart';
import '../../ProjectStructure/PrimaryButtonV2.dart';
import '../../ProjectStructure/Spacers.dart';
import '../../Routing/AppRoutes.dart';
import '../../Utils/PreferenceManager.dart';
import '../../Utils/ThemeConstant.dart';
import 'CheckStatus.dart';
import 'DetailsPage.dart';
import 'MediaPage.dart';

class TotalNcListPage extends StatefulWidget {
  const TotalNcListPage({super.key});

  @override
  State<TotalNcListPage> createState() => _TotalNcListPageState();
}

class _TotalNcListPageState extends State<TotalNcListPage> {

  final List<NavigationTabsModel> checkStatusTabs = [
    NavigationTabsModel(
      name: "Details",
      isSelected:true,
    ),
    NavigationTabsModel(
      name: "Media",
      isSelected:false,
    ),
  ];

  final List<String> arrActionType = ["New","Reopen","Completed","Open","Closed"];

  String selActionType = "New";

  int selectedIndex = 0;
  NcController ncController = Get.put(NcController());
  UserController userController = Get.put(UserController());
  ActivityController activityController = Get.put(ActivityController());


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: "Back To Dashboard",
        showBackButton: true,
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.only(left: 16.0,right:16,top: 12,bottom: 24),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: BorderButtonV2(
                onTap: () {},
                buttonText: "Delete",
              ),
            ),
            hSpacer(18),
            Expanded(
              child: PrimaryButtonV2(
                onTap: () {},
                buttonText: "Confirm Status",
              ),
            )
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Obx(() {
          return (ncController.ncList.isNotEmpty)?
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              vSpacer(16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropDownSecondary(
                        value: selActionType,
                        typeList: arrActionType,
                        title: "Status",
                        mandatory: false,
                        borderColor: Colors.grey.shade400,
                        onChanged: (v){
                          selActionType = v;
                          setState(() {

                          });
                        }
                    ),
                    vSpacer(14),
                    // Header Card
                    ListView.builder(
                      itemCount: ncController.ncList.length,
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemBuilder: (context, index) {
                        var ncItem = ncController.ncList[index];
                        return  Column(
                          children: [
                            InkWell(
                              onTap: (){
                                ncController.ncList.forEach((e){
                                  if (ncItem != e){
                                    ncItem.isSelectedNc = false;
                                  }
                                });
                                ncItem.isSelectedNc = !ncItem.isSelectedNc!;
                                setState(() {});
                              },
                              child: Container(
                                padding: EdgeInsets.only(top: 12, bottom: 8, left: 16, right: 16),
                                margin: EdgeInsets.symmetric(vertical: 4),
                                decoration: BoxDecoration(
                                  // color: Colors.grey.shade700,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                        color: ncItem.isSelectedNc! ? ThemeConstant.COLOR_ENABLED : Colors.grey.shade400,
                                        width: 1
                                    )
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                              color: Colors.black,
                                              borderRadius: BorderRadius.circular(24),
                                              border: Border.all(
                                                  color:Colors.grey.shade700,
                                                  width: 1
                                              )
                                          ),
                                          child: Text("ID: ${PreferenceManager().getUserId()+100}/${ncController.ncList[index].sembastId}", style: TextStyle(color: Colors.white,)),
                                        ),
                                        Row(
                                          children: [
                                            Container(
                                              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: Colors.green,
                                                borderRadius: BorderRadius.circular(24),
                                              ),
                                              child: Text("New", style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                                  fontSize: 14,
                                                  color: Colors.white
                                              ),),
                                            ),
                                            SizedBox(width: 8),
                                            GestureDetector(
                                              onTap: (){
                                                CustomNavigator.pushTo("${Routes.ADD_NC_DETAILS}?ncId=${ncItem.sembastId}&indexOfNc=$index");
                                              },
                                              child: Container(
                                                height: 40,
                                                padding: EdgeInsets.only(left: 22, right: 22),
                                                decoration: BoxDecoration(
                                                    borderRadius: BorderRadius.circular(25),
                                                    border: Border.all(color: ThemeConstant.COLOR_ENABLED.withOpacity(0.7))
                                                ),
                                                child: Center(
                                                  child: Text("Add Detail",
                                                    style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                                      fontSize: 14,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            )
                                          ],
                                        )
                                      ],
                                    ),
                                    SizedBox(height: 12),
                                    Text(ncController.activityList[index].activityName,
                                      style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                        fontSize: 16,
                                      ),
                                    ),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(ncController.categoryList[index].activityCategoryName,
                                          style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                              fontSize: 14,
                                              color: Colors.grey
                                          ),
                                        ),
                                        Row(
                                          children: [
                                            Text("Details",
                                              style: AppTheme.textThemeV2.titleMedium!.copyWith(
                                                  fontSize: 14,
                                                  color: Colors.grey.shade800
                                              ),
                                            ),

                                            CustomSpacers.width6,

                                            Container(
                                              height: 22,
                                              width: 22,
                                              decoration: BoxDecoration(
                                                color: ThemeConstant.COLOR_ENABLED,
                                                borderRadius: BorderRadius.circular(25),

                                              ),
                                              child: Center(
                                                child: !ncItem.isSelectedNc! ? Icon(Icons.keyboard_arrow_down_rounded,color: Colors.white,size: 18,) : Icon(Icons.keyboard_arrow_up_rounded,color: Colors.white,size: 18,),
                                              ),
                                            )
                                          ],
                                        )
                                      ],
                                    ),
                                    // SizedBox(height: 6),
                                    const SizedBox(height: 8),
                                    if(ncController.ncList[index].isSelectedNc!)...[
                                      Container(
                                        // height: BasicFunctions.getResponsiveHt(46),
                                        alignment: Alignment.centerLeft,
                                        child: DecoratedBox(
                                            decoration:  BoxDecoration(
                                                border: Border(bottom: BorderSide(color: ThemeConstant.COLOR_BORDER)),
                                                borderRadius: BorderRadius.circular(10)
                                            ),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: checkStatusTabs.map((e) =>
                                                  Expanded(
                                                    child: InkWell(
                                                      onTap: () {
                                                        checkStatusTabs.forEach((element) => element.isSelected=false);
                                                        e.isSelected = true;
                                                        selectedIndex = checkStatusTabs.indexOf(e);
                                                        setState(() {});
                                                      },
                                                      child: Container(
                                                        padding: EdgeInsets.only(
                                                            left: Get.textScaleFactor>1?10: 20,
                                                            right: Get.textScaleFactor>1?10:20,
                                                            bottom: 6,top: 6
                                                        ),
                                                        decoration: BoxDecoration(
                                                            borderRadius: BorderRadius.circular(10),
                                                            color: e.isSelected
                                                                ? const Color(0XFFFEE2E2)
                                                                : Colors.transparent,
                                                            border: Border(
                                                              bottom: BorderSide(
                                                                  color: e.isSelected
                                                                      ? ThemeConstant.COLOR_ENABLED
                                                                      : Colors.transparent,
                                                                  width: 2
                                                              ),

                                                            )
                                                        ),
                                                        child: Row(
                                                          mainAxisAlignment: MainAxisAlignment.center,
                                                          children: [
                                                            Text(
                                                              e.name,
                                                              style: AppTheme.textThemeV2.titleSmall?.copyWith(
                                                                color: e.isSelected
                                                                    ? ThemeConstant.COLOR_ENABLED
                                                                    : ThemeConstant.COLOR_TEXT_BODY,
                                                                fontWeight: e.isSelected?FontWeight.w600:FontWeight.w500,
                                                                fontSize: 14,
                                                              ),

                                                            ),


                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  )).toList(),
                                            )
                                        ),
                                      ),
                                      const SizedBox(height: 20),
                                      if(selectedIndex ==0)...[
                                         DetailsPage(
                                          selIndex: index,
                                        )
                                      ] else if(selectedIndex ==1)...[
                                         MediaPage(
                                          ncId: ncController.ncList[index].sembastId??0,
                                        )
                                      ],
                                      Container(
                                        padding: const EdgeInsets.only(left: 16.0,right:16,top: 12,bottom: 24),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(child: Container()),
                                            hSpacer(18),
                                            Expanded(
                                              child: PrimaryButtonV2Medium(
                                                onTap: () async{
                                                  Nc ncModel = ncItem;
                                                  var imageList = await Get.put(FileInfoController()).loadFilesByNcId(ncItem.sembastId!);
                                                  userController.getCurrentUserRole();

                                                },
                                                buttonText: "Confirm",
                                              ),
                                            )
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 20),
                                    ]
                                  ],
                                ),
                              ),
                            ),

                          ],
                        );

                      },
                    ),


                  ],
                ),
              ),

              // else if(selectedIndex ==2)...[
              //   const HistoryPage()
              // ]

            ],
          ): Loader();
        }
        ),
      ),
    );
  }
}
