import 'package:flutter/material.dart';

import 'AppTheme.dart';

class TextLabelSmall extends StatelessWidget {
  final String labelText;
  final Color? textColor;
  final TextStyle? copyWith;
  final TextAlign? textAlign;
  const TextLabelSmall({super.key,required this.labelText,this.textColor,this.copyWith,this.textAlign});

  @override
  Widget build(BuildContext context) {
    return Text(
      labelText,
      textAlign: textAlign??TextAlign.start,
      style: copyWith??AppTheme.textThemeV2.bodyMedium!.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: textColor?? Colors.black,
      ),
    );
  }
}

class TextLabelRegular extends StatelessWidget {
  final String labelText;
  final Color? textColor;
  final TextStyle? copyWith;
  final TextAlign? textAlign;
  const TextLabelRegular({super.key,required this.labelText,this.textColor,this.copyWith,this.textAlign});

  @override
  Widget build(BuildContext context) {
    return Text(
      labelText,
      textAlign: textAlign??TextAlign.start,
      style: copyWith??AppTheme.textThemeV2.bodyMedium!.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: textColor?? Colors.black,
      ),
    );
  }
}
class TextLabelMedium extends StatelessWidget {
  final String labelText;
  final Color? textColor;
  final TextStyle? copyWith;
  final TextAlign? textAlign;
  const TextLabelMedium({super.key,required this.labelText,this.textColor,this.copyWith,this.textAlign});

  @override
  Widget build(BuildContext context) {
    return Text(
      labelText,
      textAlign: textAlign??TextAlign.start,
      style: copyWith??AppTheme.textThemeV2.bodyMedium!.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: textColor?? Colors.black,
      ),
    );
  }
}
class TextLabelSemiBold extends StatelessWidget {
  final String labelText;
  final Color? textColor;
  final TextStyle? copyWith;
  final TextAlign? textAlign;
  const TextLabelSemiBold({super.key,required this.labelText,this.textColor,this.copyWith,this.textAlign});

  @override
  Widget build(BuildContext context) {
    return Text(
      labelText,
      textAlign: textAlign??TextAlign.start,
      style: copyWith??AppTheme.textThemeV2.bodyMedium!.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: textColor?? Colors.black,
      ),
    );
  }
}
class TextLabelBold extends StatelessWidget {
  final String labelText;
  final Color? textColor;
  final TextStyle? copyWith;
  final TextAlign? textAlign;
  const TextLabelBold({super.key,required this.labelText,this.textColor,this.copyWith,this.textAlign});

  @override
  Widget build(BuildContext context) {
    return Text(
      labelText,
      textAlign: textAlign??TextAlign.start,
      style: copyWith??AppTheme.textThemeV2.bodyMedium!.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: textColor?? Colors.black,
      ),
    );
  }
}
class TextLabelLarge extends StatelessWidget {
  final String labelText;
  final Color? textColor;
  final TextStyle? copyWith;
  final TextAlign? textAlign;
  const TextLabelLarge({super.key,required this.labelText,this.textColor,this.copyWith,this.textAlign});

  @override
  Widget build(BuildContext context) {
    return Text(
      labelText,
      textAlign: textAlign??TextAlign.start,
      style: copyWith??AppTheme.textThemeV2.bodyMedium!.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: textColor?? Colors.black,
      ),
    );
  }
}

