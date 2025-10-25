import 'package:flutter/material.dart';

class LinearProgressBar extends StatelessWidget {
  final double filledValue;
  final Color filledColor;
  final double? minHeight;
  const LinearProgressBar({super.key,required this.filledValue,required this.filledColor,this.minHeight});


  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: LinearProgressIndicator(
        value:filledValue,
        minHeight: minHeight??8,
        backgroundColor: Colors.grey.shade200,
        valueColor: AlwaysStoppedAnimation<Color>(filledColor),
      ),
    );
  }
}