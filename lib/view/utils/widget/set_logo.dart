// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import '../app_logo.dart';

Widget setLogo() {
  return Builder(
    builder: (context) {
      final isTablet = MediaQuery.of(context).size.width >= 600;
      return Padding(
        padding: EdgeInsets.symmetric(vertical: isTablet ? 16 : 12),
        child: Image.asset(
          AppLogo.logo,
          height: isTablet ? 48 : 36,
          fit: BoxFit.contain,
        ),
      );
    },
  );
}
