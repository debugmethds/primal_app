import 'package:flutter/material.dart';

class BackGroundContainer extends StatelessWidget {
  final Widget child;
  final Color? color;
  final Color? borderColor;
  final double? borderRadius;
  final EdgeInsets? padding;
  final List<BoxShadow>? boxShadow;
  const BackGroundContainer({super.key, this.boxShadow, required this.child,this.color,this.borderRadius,this.padding,this.borderColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding??EdgeInsets.symmetric(horizontal: 8,vertical: 8),
      decoration: BoxDecoration(
        color: color,
        border: Border.all(
          width: 1,
          color: borderColor??Color(0XFFE5E7EB),
        ),
        borderRadius: BorderRadius.circular(borderRadius??12),
        boxShadow: boxShadow
      ),
      child: child,
    );
  }
}
