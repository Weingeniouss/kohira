// ignore_for_file: dead_null_aware_expression, non_constant_identifier_names, avoid_unnecessary_containers, prefer_const_constructors, unused_import, unnecessary_null_comparison, deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:kohira/controller/API/menu/category/wishlist.dart';
import 'package:kohira/controller/API/menu/others/count.dart';
import 'package:kohira/controller/user_inerface/menu/myCart/myCart.dart';
import 'package:kohira/view/screen/menu/myCart/myCart.dart';
import 'package:kohira/view/screen/menu/myCart/wishList/wishlist.dart';
import 'package:kohira/view/utils/app_icon.dart';
import 'package:kohira/view/utils/app_routes.dart';
import '../../../controller/user_inerface/bottamNavigation/bottamNavigation.dart';
import '../../../controller/user_inerface/menu/home/home.dart';
import '../../screen/menu/category/showproduct.dart';
import '../app_color.dart';
import '../app_constants.dart';
import 'bottomNavigation/bottomNavigation.dart';
import 'horizontalpading.dart';

class Appbar extends StatelessWidget implements PreferredSizeWidget {
  final String? prefixicon;
  final String? logo;
  final void Function()? prefixonTap;
  final String? lefticon;
  final String? hedingname;
  final String? hedingname_2;
  final String? suffixicon_1;
  final String? suffixicon_2;
  final void Function()? onTaplefticon;

  const Appbar({
    super.key,
    this.prefixicon,
    this.logo,
    this.prefixonTap,
    this.lefticon,
    this.hedingname,
    this.hedingname_2,
    this.suffixicon_1,
    this.suffixicon_2,
    this.onTaplefticon,
  });

  @override
  Size get preferredSize {
    final context = Get.context;
    final isTablet =
        context != null ? MediaQuery.of(context).size.width >= 600 : false;
    return Size.fromHeight(isTablet ? 64.0 : 56.0);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth >= 600;
    final appBarHeight = isTablet ? 64.0 : 56.0;

    final bottamSelect = Get.isRegistered<Bottamnavigation>()
        ? Get.find<Bottamnavigation>()
        : Get.put(Bottamnavigation());
    final count = Get.isRegistered<CountController>()
        ? Get.find<CountController>()
        : Get.put(CountController());

    final bool isGuest = (tokans.isEmpty);

    if (isGuest && pref != null) {
      cartCount = pref!.getString('count') ?? '0';
      wishCount = pref!.getString('wishcount') ?? '0';
    }

    final String? titleText = hedingname ?? hedingname_2;
    final iconSize = isTablet ? 26.0 : 22.0;

    return Container(
      color: AppColor.white_color,
      child: SafeArea(
        child: Container(
          height: appBarHeight,
          decoration: BoxDecoration(
            color: AppColor.white_color,
            boxShadow: kElevationToShadow[2],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // 1. Title or Logo (Responsive Centered)
              if (titleText != null && titleText.isNotEmpty)
                Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: isTablet ? 120.0 : 70.0),
                  child: Text(
                    titleText,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: isTablet ? 20.0 : 16.0,
                      fontWeight: FontWeight.w600,
                      color: AppColor.pink_color,
                    ),
                  ),
                )
              else if (logo != null)
                Image.asset(
                  logo!,
                  height: isTablet ? 36.0 : 28.0,
                  fit: BoxFit.contain,
                ),

              // 2. Left Action Icons
              Positioned(
                left: isTablet ? 24.0 : 16.0,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (prefixicon != null && prefixonTap != null)
                      GestureDetector(
                        onTap: prefixonTap,
                        child: Container(
                          color: AppColor.white_color,
                          padding: const EdgeInsets.symmetric(
                              vertical: 8, horizontal: 4),
                          child: SvgPicture.asset(
                            prefixicon!,
                            width: iconSize,
                            height: iconSize,
                          ),
                        ),
                      ),
                    if (lefticon != null)
                      GestureDetector(
                        onTap: () {
                          if (onTaplefticon != null) {
                            onTaplefticon!();
                          } else {
                            Get.back();
                          }
                        },
                        child: Container(
                          color: AppColor.white_color,
                          padding: const EdgeInsets.symmetric(
                              vertical: 8, horizontal: 4),
                          child: SvgPicture.asset(
                            lefticon!,
                            width: iconSize,
                            height: iconSize,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // 3. Right Action Icons (Wishlist & Cart)
              Positioned(
                right: isTablet ? 24.0 : 16.0,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Wishlist Icon
                    if (suffixicon_1 != null)
                      _buildWishlistIcon(
                          suffixicon_1!, isGuest, count, isTablet),

                    if (suffixicon_1 != null && suffixicon_2 != null)
                      SizedBox(width: isTablet ? 16.0 : 12.0),

                    // Cart Icon
                    if (suffixicon_2 != null)
                      _buildCartIcon(suffixicon_2!, isGuest, count,
                          bottamSelect, isTablet),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWishlistIcon(
      String iconPath, bool isGuest, CountController count, bool isTablet) {
    final iconSize = isTablet ? 26.0 : 22.0;
    final badgeRadius = isTablet ? 11.0 : 9.5;
    final badgeFontSize = isTablet ? 11.0 : 9.0;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        GestureDetector(
          onTap: () => AppRoutes.toWishlist(),
          child: Container(
            color: AppColor.white_color,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            child: SvgPicture.asset(iconPath, width: iconSize, height: iconSize),
          ),
        ),
        Positioned(
          right: -6,
          top: 2,
          child: Obx(() {
            final wishCountVal = count.wishCountRx.value;
            if (wishCountVal <= 0) {
              return const SizedBox.shrink();
            }
            return CircleAvatar(
              radius: badgeRadius,
              backgroundColor: AppColor.pink_color,
              child: Text(
                wishCountVal.toString(),
                style: TextStyle(
                  color: AppColor.white_color,
                  fontSize: badgeFontSize,
                  fontWeight: FontWeight.bold,
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildCartIcon(String iconPath, bool isGuest, CountController count,
      Bottamnavigation bottamSelect, bool isTablet) {
    final iconSize = isTablet ? 26.0 : 22.0;
    final badgeRadius = isTablet ? 11.0 : 9.5;
    final badgeFontSize = isTablet ? 11.0 : 9.0;

    void navigateToCart() {
      final myCart = Get.isRegistered<MyCartValueChange>()
          ? Get.find<MyCartValueChange>()
          : Get.put(MyCartValueChange());
      myCart.loadCartData();
      AppRoutes.toCart();
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        GestureDetector(
          onTap: navigateToCart,
          child: Container(
            color: AppColor.white_color,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            child: SvgPicture.asset(iconPath, width: iconSize, height: iconSize),
          ),
        ),
        Positioned(
          right: -6,
          top: 2,
          child: Obx(() {
            final cartCountVal = count.cartCountRx.value;
            if (cartCountVal <= 0) {
              return const SizedBox.shrink();
            }
            return GestureDetector(
              onTap: navigateToCart,
              child: CircleAvatar(
                radius: badgeRadius,
                backgroundColor: AppColor.pink_color,
                child: Text(
                  cartCountVal.toString(),
                  style: TextStyle(
                    color: AppColor.white_color,
                    fontSize: badgeFontSize,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}
