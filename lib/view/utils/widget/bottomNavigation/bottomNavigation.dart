// ignore_for_file: dead_null_aware_expression, prefer_const_constructors, prefer_const_literals_to_create_immutables, avoid_unnecessary_containers, unnecessary_import, file_names, deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:kohira/controller/user_inerface/bottamNavigation/bottamNavigation.dart';
import 'package:kohira/view/utils/app_color.dart';
import 'package:kohira/view/utils/app_constants.dart';
import 'package:kohira/view/utils/app_icon.dart';
import 'package:kohira/view/utils/app_string.dart';
import '../../../../controller/user_inerface/checkinternet/checkinternet.dart';

class Bottom extends StatelessWidget {
  final void Function()? onTap;

  const Bottom({super.key, this.onTap});

  InternetCheckerController get internetController =>
      Get.isRegistered<InternetCheckerController>()
          ? Get.find<InternetCheckerController>()
          : Get.put(InternetCheckerController());

  Bottamnavigation get bottamSelect => Get.isRegistered<Bottamnavigation>()
      ? Get.find<Bottamnavigation>()
      : Get.put(Bottamnavigation());

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    final isTablet = screenWidth >= 600;

    return Obx(() {
      if (!internetController.isConnected.value) {
        return Scaffold(
          body: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.wifi_off,
                    size: isTablet ? 100 : 80,
                    color: AppColor.pink_color,
                  ),
                  SizedBox(height: isTablet ? 24 : 16),
                  Text(
                    "No Internet Connection",
                    style: TextStyle(
                      fontSize: isTablet ? 22 : 18,
                      fontWeight: FontWeight.w600,
                      color: AppColor.pink_color,
                    ),
                  ),
                  SizedBox(height: isTablet ? 24 : 16),
                  ElevatedButton(
                    onPressed: () => internetController.retryConnection(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.pink_color,
                      padding: EdgeInsets.symmetric(
                        horizontal: isTablet ? 36 : 24,
                        vertical: isTablet ? 16 : 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      "Retry",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isTablet ? 16 : 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }

      final barHeight = isTablet ? 72.0 : 64.0;

      return Scaffold(
        backgroundColor: AppColor.white_color,
        bottomNavigationBar: SafeArea(
          child: Container(
            height: barHeight,
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: AppColor.textfild_color)),
              color: AppColor.white_color,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isTablet ? 700 : double.infinity,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    // Default home Screen
                    Expanded(
                      child: bottamIconItem(
                        context: context,
                        icon: AppIcon.home,
                        name: AppString.home,
                        onTap: onTap ?? bottamSelect.indexOne,
                        condition: bottamSelect.selectindex.value == 0,
                        isTablet: isTablet,
                      ),
                    ),

                    // Category Screen
                    Expanded(
                      child: bottamIconItem(
                        context: context,
                        icon: AppIcon.category,
                        name: AppString.category,
                        onTap: bottamSelect.indexTwo,
                        condition: bottamSelect.selectindex.value == 1,
                        isTablet: isTablet,
                      ),
                    ),

                    // Mycart Screen
                    Expanded(
                      child: bottamIconItem(
                        context: context,
                        icon: AppIcon.cart,
                        name: AppString.cart,
                        onTap: bottamSelect.indexThree,
                        condition: bottamSelect.selectindex.value == 2,
                        isTablet: isTablet,
                      ),
                    ),

                    // Our Store
                    Expanded(
                      child: bottamIconItem(
                        context: context,
                        icon: AppIcon.location,
                        name: AppString.Our,
                        onTap: bottamSelect.indexFour,
                        condition: bottamSelect.selectindex.value == 3,
                        isTablet: isTablet,
                      ),
                    ),

                    // Account
                    Expanded(
                      child: (islogin && tokans.isNotEmpty)
                          ? bottamIconItem(
                              context: context,
                              icon: AppIcon.account,
                              name: AppString.account,
                              onTap: bottamSelect.indexFive,
                              condition: bottamSelect.selectindex.value == 4,
                              isTablet: isTablet,
                            )
                          : bottamIconItem(
                              context: context,
                              icon: AppIcon.account,
                              name: AppString.account,
                              color: AppColor.desbaleiconColor,
                              isTablet: isTablet,
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        body: IndexedStack(
          index: bottamSelect.selectindex.value,
          children: bottamSelect.scrren,
        ),
      );
    });
  }
}

Widget bottamIconItem({
  void Function()? onTap,
  required String icon,
  required String name,
  bool condition = false,
  Color? color,
  required BuildContext context,
  required bool isTablet,
}) {
  final iconSize = isTablet ? 26.0 : 22.0;
  final fontSize = isTablet ? 13.0 : 11.0;
  final activeColor =
      color ?? (condition ? AppColor.pink_color : AppColor.black_color);

  return InkWell(
    onTap: onTap,
    splashColor: AppColor.pink_color.withOpacity(0.1),
    highlightColor: Colors.transparent,
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: isTablet ? 6.0 : 4.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            icon,
            color: activeColor,
            width: iconSize,
            height: iconSize,
          ),
          SizedBox(height: isTablet ? 4.0 : 3.0),
          Text(
            name,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: activeColor,
              fontWeight: condition ? FontWeight.w600 : FontWeight.w500,
              fontSize: fontSize,
            ),
          ),
        ],
      ),
    ),
  );
}
