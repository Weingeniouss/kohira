// ignore_for_file: strict_top_level_inference

import 'package:flutter/material.dart';
import 'package:kohira/view/utils/app_color.dart';

Widget forgetpassword(dynamic text) {
  return Builder(
    builder: (context) {
      final isTablet = MediaQuery.of(context).size.width >= 600;
      return Text(
        text.toString(),
        style: TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: isTablet ? 14.0 : 12.0,
          color: AppColor.pink_color,
        ),
      );
    },
  );
}

Widget buttontext(dynamic text, {double? fontSize}) {
  return Builder(
    builder: (context) {
      final isTablet = MediaQuery.of(context).size.width >= 600;
      return Text(
        text.toString(),
        style: TextStyle(
          fontWeight: FontWeight.w500,
          color: AppColor.white_color,
          fontSize: fontSize ?? (isTablet ? 15.0 : 13.0),
        ),
      );
    },
  );
}
