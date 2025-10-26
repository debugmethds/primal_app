import 'package:flutter/material.dart';

import '../../ProjectStructure/AppTheme.dart';
import '../../ProjectStructure/Spacers.dart';
import '../../Utils/ThemeConstant.dart';

class PiramalIntro extends StatelessWidget {
  const PiramalIntro({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24,10,48,16),
      decoration: BoxDecoration(
      //   color: Colors.white,
      //   borderRadius: BorderRadius.circular(16),
      //   border: Border.all(
      //       color: const Color(0XFF6B7280).withOpacity(0.3),
      //       width: 1
      //   ),
      //   boxShadow: [
      //     BoxShadow(
      //       color: Colors.grey.withOpacity(0.2),
      //       spreadRadius: 2,
      //       blurRadius: 6,
      //       offset: const Offset(0, 3),
      //     ),
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: Colors.grey.shade200,//const Color(0XFF6B7280).withOpacity(0.3),
            width: 2
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,//.withOpacity(0.2),
            spreadRadius: 2,
            blurRadius: 3,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all( 6),
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(16)),
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0xFFE34C23),
                  Color(0xFFB91C1C),
                ],
              ),
            ),
            child:  Image.asset(
              'assets/ic_building.png',
              height: 28,
              width: 28,
            ),
          ),

          // hSpacer(8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/param_name.png',
                height: 40,
                width: 185,
              ),
              vSpacer(8),
              Text(
                "Quality Excellence Portal",
                style: AppTheme.textThemeV2.titleSmall?.copyWith(
                    color: const Color(0XFF6B7280),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    height: 16/12
                ),
              ),
              const SizedBox(height: 8),
              Container(
                  height: 2,
                  width: 96,
                  color: ThemeConstant.COLOR_ENABLED
              ),
            ],
          )
        ],
      ),
    );
  }
}