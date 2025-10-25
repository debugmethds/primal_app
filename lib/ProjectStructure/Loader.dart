import 'package:flutter/material.dart';
import 'package:primal_app/Utils/ThemeConstant.dart';

class Loader extends StatefulWidget {
  final double? strokeWidth;
  const Loader({this.strokeWidth ,Key? key}) : super(key: key);

  @override
  State<Loader> createState() => _LoaderState();
}

class _LoaderState extends State<Loader> {
  @override
  Widget build(BuildContext context) {
    return Center(
        child: CircularProgressIndicator(
          color: ThemeConstant.COLOR_ENABLED,
          strokeWidth:  widget.strokeWidth ?? 4,
        )
    );
  }
}
