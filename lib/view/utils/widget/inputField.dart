// ignore_for_file: prefer_const_constructors, file_names, no_leading_underscores_for_local_identifiers, deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import '../app_String.dart';
import '../app_color.dart';

Widget inputField({
  String? hintText,
  Widget? suffixIcon,
  String? icon,
  Color? iconcolor,
  double? iconwidth,
  double? iconheight,
  int? maxLength,
  Color? textfildcolor,
  TextInputType? textInputType,
  TextEditingController? controller,
  bool empty = false,
  bool isVis = false,
  bool? readOnly,
  double? fontSize,
  double? hintFontSize,
}) {
  return StatefulBuilder(
    builder: (context, setState) {
      final isTablet = MediaQuery.of(context).size.width >= 600;
      final defaultFontSize = isTablet ? 14.0 : 12.5;
      final defaultHintFontSize = isTablet ? 14.0 : 12.0;

      bool _obscureText = isVis;
      return Column(
        children: [
          Builder(
            builder: (context) {
              return StatefulBuilder(
                builder: (context, setState) {
                  return TextField(
                    readOnly: readOnly ?? false,
                    style: TextStyle(
                      fontWeight: FontWeight.w400,
                      color: AppColor.black_color,
                      fontSize: fontSize ?? defaultFontSize,
                    ),
                    keyboardType: textInputType,
                    maxLength: maxLength,
                    controller: controller,
                    obscureText: isVis ? _obscureText : false,
                    decoration: InputDecoration(
                      counterText: "",
                      prefixIcon: icon != null
                          ? Padding(
                              padding: const EdgeInsets.all(12),
                              child: SizedBox(
                                child: SvgPicture.asset(
                                  icon,
                                  fit: BoxFit.cover,
                                  color: iconcolor,
                                  width: iconwidth ?? (isTablet ? 22 : 18),
                                  height: iconheight ?? (isTablet ? 22 : 18),
                                ),
                              ),
                            )
                          : null,
                      suffixIcon: suffixIcon ??
                          (isVis
                              ? GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _obscureText = !_obscureText;
                                    });
                                  },
                                  child: Icon(
                                    _obscureText
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                    color: AppColor.grey_color,
                                    size: isTablet ? 22 : 20,
                                  ),
                                )
                              : null),
                      hintText: '$hintText *',
                      hintStyle: TextStyle(
                        color: AppColor.black_color,
                        fontSize: hintFontSize ?? defaultHintFontSize,
                      ),
                      contentPadding:
                          EdgeInsets.symmetric(vertical: isTablet ? 14 : 10),
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(
                          width: empty ? 2 : 1,
                          color: empty
                              ? AppColor.pink_color
                              : textfildcolor ?? AppColor.textfild_color,
                        ),
                      ),
                      focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(
                          width: empty ? 2 : 1,
                          color: empty
                              ? AppColor.pink_color
                              : textfildcolor ?? AppColor.textfild_color,
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
          SizedBox(height: isTablet ? 8 : 4),
        ],
      );
    },
  );
}

Widget searchField({
  void Function(String)? onChanged,
  void Function(String)? onSubmitted,
  void Function()? onTap,
  bool? readOnly,
  FocusNode? focusNode,
  TextInputAction? textInputAction,
}) {
  return Builder(
    builder: (context) {
      final isTablet = MediaQuery.of(context).size.width >= 600;
      return Container(
        height: isTablet ? 48.0 : 42.0,
        decoration: BoxDecoration(
          border: Border.all(color: AppColor.pink_color),
          borderRadius: BorderRadiusDirectional.circular(8),
        ),
        child: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Center(
            child: TextField(
              textInputAction: textInputAction,
              focusNode: focusNode,
              readOnly: readOnly ?? false,
              onTap: onTap,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              style: TextStyle(fontSize: isTablet ? 14.0 : 12.0),
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
                suffixIcon: Icon(Icons.search,
                    color: AppColor.hintColor, size: isTablet ? 22 : 18),
                hintText: AppString.Searchs,
                hintStyle: TextStyle(
                    color: AppColor.hintColor,
                    fontSize: isTablet ? 14.0 : 12.0),
                disabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                enabledBorder: InputBorder.none,
              ),
            ),
          ),
        ),
      );
    },
  );
}
