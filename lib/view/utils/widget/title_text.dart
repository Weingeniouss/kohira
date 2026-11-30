// ignore_for_file: non_constant_identifier_names, strict_top_level_inference

import 'package:flutter/material.dart';
import 'package:kohira/view/utils/app_color.dart';

Widget title_text(dynamic text) {
  return Builder(
    builder: (context) {
      final isTablet = MediaQuery.of(context).size.width >= 600;
      return Text(
        text.toString(),
        style: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: isTablet ? 22.0 : 18.0,
          color: AppColor.black_color,
        ),
      );
    },
  );
}

Widget sub_titel_text(dynamic text) {
  return Builder(
    builder: (context) {
      final isTablet = MediaQuery.of(context).size.width >= 600;
      return Text(
        text.toString(),
        style: TextStyle(
          fontWeight: FontWeight.w400,
          fontSize: isTablet ? 14.0 : 12.0,
          color: AppColor.grey_color,
        ),
      );
    },
  );
}
