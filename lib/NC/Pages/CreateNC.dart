import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:primal_app/Database/Controller/NcController.dart';
import 'package:primal_app/NC/Pages/SelectCategory.dart';
import 'package:primal_app/NC/Pages/SelectLocation.dart';
import 'package:primal_app/ProjectStructure/AppTheme.dart';
import 'package:primal_app/ProjectStructure/BackgroundContainer.dart';
import 'package:primal_app/ProjectStructure/CustomAppBar.dart';
import 'package:primal_app/ProjectStructure/Spacers.dart';
import 'package:primal_app/ProjectStructure/TextLabelPrimary.dart';

import '../../Database/Controller/ProjectBuildingTowerController.dart';
import '../../ProjectStructure/BorderButtonV2.dart';
import '../../ProjectStructure/PrimaryButtonV2.dart';
import 'CheckStatus.dart';
import 'ConnectServer.dart';

class CreateNC extends StatefulWidget {
  const CreateNC({super.key});

  @override
  State<CreateNC> createState() => _CreateNCState();
}

class _CreateNCState extends State<CreateNC> {

  NcController ncController = Get.put(NcController());
  ProjectBuildingTowerController projectBuildingTowerController = ProjectBuildingTowerController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: "Back To Dashboard",
        showBackButton: true,
      ),
      bottomNavigationBar: (ncController.selectedIndex.value ==3)?Container(
        padding: const EdgeInsets.only(left: 16,right: 16, top: 12,bottom: 24),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB), // light gray background
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300), // light border
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: BorderButtonV2(
                  onTap: (){

                  },
                  buttonText: "Delete"
              ),
            ),
            hSpacer(12),
            Expanded(
              child: PrimaryButtonV2(
                  onTap: (){

                  },
                  buttonText: "Confirm"
              ),
            ),
          ],
        ),
      ):SizedBox.shrink(),
      body: SingleChildScrollView(
        child: Obx(() {
            return Column(
              children: [
                Container(
                  height: 80,
                  color: const Color(0XFFFEF2F2),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemCount: ncController.buttons.length,
                      itemBuilder: (context, index) {
                        final button = ncController.buttons[index];
                        return InkWell(
                          onTap: (){
                            if(index ==1) {
                              if (projectBuildingTowerController.selectedBuilding.value != "") {
                                ncController.buttons.forEach((element) => element["isSelected"] = false);
                                button["isSelected"] = true;
                                ncController.selectedIndex.value = index;
                                setState(() {});
                              }
                            }else{
                              ncController.buttons.forEach((element) => element["isSelected"] = false);
                              button["isSelected"] = true;
                              ncController.selectedIndex.value = index;
                              setState(() {});
                            }
                          },
                          child: BackGroundContainer(
                              color: button["isSelected"]?const Color(0XFFE34C23):Color(0XFFF9FAFB),
                              borderRadius: 32,
                              borderColor: button["isSelected"]?null:const Color(0XFFE5E7EB),
                              boxShadow: [BoxShadow(
                                color: Colors.grey.shade300,
                                blurRadius: 5.0,
                              ),],
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                                child: Row(
                                  children: [
                                    Icon(
                                      button["icon"],
                                      size: 20,
                                      color: button["isSelected"]? Colors.white:Color(0XFF6B7280),
                                    ),
                                    hSpacer(6),
                                    TextLabelMedium(
                                        labelText: button["label"],
                                      copyWith: AppTheme.textThemeV2.titleMedium!.copyWith(
                                        fontSize: 14,
                                        color: button["isSelected"]? Colors.white:Color(0XFF6B7280),
                                      ),
                                    )

                                  ],
                                ),
                              )
                          ),
                        );
                      },
                      separatorBuilder: (BuildContext context, int index) {
                        return hSpacer(16);
                    },
                    ),
                  ),
                ),
                vSpacer(16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    children: [
                      const TextLabelRegular(labelText: "Dashboard"),
                      hSpacer(6),
                      const Icon(
                        Icons.chevron_right,
                        size: 20,
                        color: Colors.black54,
                      ),
                      hSpacer(6),
                      const TextLabelRegular(labelText: "NC",textColor: Color(0XFFE34C23),),
                    ],
                  ),
                ),
                vSpacer(16),
                if(ncController.selectedIndex.value ==0)...[
                  const SelectLocation()
                ]else if(ncController.selectedIndex.value ==1)...[
                  // const SelectCategory()
                ]else if(ncController.selectedIndex.value ==2)...[
                  const ConnectServer()
                ]else if(ncController.selectedIndex.value ==3)...[
                  CheckStatus()
                ],
                // if(ncController.selectedIndex.value !=3 && ncController.selectedIndex.value !=2 )...[
                //   vSpacer(32),
                //   Padding(
                //     padding: const EdgeInsets.symmetric(horizontal: 16.0),
                //     child: PrimaryButtonV2(
                //       onTap: (){
                //         print("projectBuildingTowerController.selectedTower.value>>> ${projectBuildingTowerController.selectedBuilding.value}");
                //         if(ncController.selectedIndex.value ==0) {
                //           print("projectBuildingTowerController.selectedTower.value>>> ${projectBuildingTowerController.selectedBuilding.value}");
                //           ncController.selectedIndex.value = 1;
                //
                //         }else if(ncController.selectedIndex.value ==1) {
                //           print("projectBuildingTowerController.selectedTower.value>>> ${projectBuildingTowerController.selectedBuilding.value}");
                //           ncController.selectedIndex.value = 3;
                //         }
                //         buttons.forEach((element) => element["isSelected"]=false);
                //         buttons[ncController.selectedIndex.value]["isSelected"] = true;
                //
                //         setState(() {
                //         });
                //
                //       },
                //       buttonText: "Next",
                //     ),
                //   ),
                //   vSpacer(24),
                // ]


              ],
            );
          }
        ),
      ),
    );
  }
}
