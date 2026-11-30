// ignore_for_file: deprecated_member_use, non_constant_identifier_names

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:kohira/controller/API/credentials/forgetpasssword.dart';
import 'package:kohira/view/utils/app_color.dart';
import 'package:kohira/view/utils/app_icon.dart';
import 'package:kohira/view/utils/widget/button.dart';
import 'package:kohira/view/utils/widget/horizontalpading.dart';

import '../../utils/app_String.dart';
import '../../utils/widget/inputField.dart';
import '../../utils/widget/title_text.dart';

class Forgetpassword extends StatelessWidget {
  final forgetpassswordCalling = Get.put(ForgetpassswordCalling());
  Forgetpassword({super.key});

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    final isTablet = screenWidth >= 600;
    final email_controller = TextEditingController();

    return Scaffold(
      backgroundColor: AppColor.white_color,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: isTablet ? 500 : double.infinity),
            child: horizontalpadding(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: isTablet ? 40 : 20),
                  SvgPicture.asset(
                    AppIcon.forgetpassword,
                    width: isTablet ? 80 : 60,
                    height: isTablet ? 80 : 60,
                  ),
                  SizedBox(height: isTablet ? 20 : 16),
                  title_text(AppString.forgetPassword),
                  SizedBox(height: isTablet ? 12 : 8),
                  sub_titel_text(AppString.subHadingforgat),
                  SizedBox(height: isTablet ? 30 : 20),

                  // Input field
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        children: [
                          inputField(
                            hintText: AppString.hintemail,
                            icon: AppIcon.mail,
                            controller: email_controller,
                          ),
                          SizedBox(height: isTablet ? 40 : 30),

                          // Button
                          GestureDetector(
                            onTap: () => forgetpassswordCalling.forgetpassworduser(
                              email: email_controller.text,
                            ),
                            child: button(AppString.GetEmailLink),
                          ),
                        ],
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
