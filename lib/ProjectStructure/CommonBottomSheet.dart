import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../Utils/ThemeConstant.dart';
import 'AppTheme.dart';
import 'Spacers.dart';



class CommonBottomSheet extends StatelessWidget {
  final String title;
  final String subtitle;

  const CommonBottomSheet({
    Key? key,
    required this.title,
    required this.subtitle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: Get.width,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      padding: const EdgeInsets.only(left: 16, top: 16, right:8, bottom: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.center,
            child: Container(
              height: 4,
              width: 100,
              decoration: BoxDecoration(
                color: ThemeConstant.COLOR_BORDER,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              InkWell(
                onTap: () {
                  Get.back();
                },
                child: const Icon(
                  Icons.close,
                  size: 24,
                  color: Colors.black,
                ),
              ),
            ],
          ),
          CustomSpacers.height24,
          Text(
            title??"",
            style: AppTheme.textThemeV2.titleMedium!.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 16,
              height: 24 / 16,
              color: ThemeConstant.COLOR_TEXT_HEADING,
            ),
          ),
          CustomSpacers.height8,
          Text(
            subtitle??"",
            style: AppTheme.textThemeV2.titleMedium!.copyWith(
              fontWeight: FontWeight.w400,
              fontSize: 16,
              height: 24 / 16,
              color: ThemeConstant.COLOR_TEXT_BODY,
            ),
          ),
          CustomSpacers.height24,
        ],
      ),
    );
  }
}
