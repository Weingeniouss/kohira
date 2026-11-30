// ignore_for_file: prefer_const_constructors

import 'package:flutter/cupertino.dart';
import '../app_color.dart';
import 'app_size_text.dart';

Widget button(dynamic content,
    {double? fontSize, EdgeInsetsGeometry? padding}) {
  return Builder(
    builder: (context) {
      final isTablet = MediaQuery.of(context).size.width >= 600;
      return Container(
        padding: padding ??
            EdgeInsets.symmetric(
                vertical: isTablet ? 14 : 12, horizontal: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: AppColor.black_color,
        ),
        child: Center(
          child: content is String
              ? buttontext(content,
                  fontSize: fontSize ?? (isTablet ? 15.0 : 13.0))
              : content,
        ),
      );
    },
  );
}

Widget circle(Widget? widget) {
  return Builder(
    builder: (context) {
      final isTablet = MediaQuery.of(context).size.width >= 600;
      return Container(
        padding: EdgeInsets.all(isTablet ? 12 : 9),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: AppColor.pink_color,
        ),
        child: Center(child: widget),
      );
    },
  );
}
