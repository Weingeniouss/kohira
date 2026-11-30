// ignore_for_file: deprecated_member_use, prefer_const_constructors, prefer_const_literals_to_create_immutables, non_constant_identifier_names, must_be_immutable

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:kohira/controller/API/credentials/login.dart';
import 'package:kohira/controller/database/local/localstore.dart';
import 'package:kohira/controller/user_inerface/checkinternet/checkinternet.dart';
import 'package:kohira/controller/user_inerface/credentials/login_controller.dart';
import 'package:kohira/view/screen/credentials/forgetpassword.dart';
import 'package:kohira/view/screen/credentials/otp.dart';
import 'package:kohira/view/screen/credentials/signup.dart';
import 'package:kohira/view/utils/app_color.dart';
import 'package:kohira/view/utils/app_icon.dart';
import 'package:kohira/view/utils/app_string.dart';
import 'package:kohira/view/utils/widget/bottomNavigation/bottomNavigation.dart';
import 'package:kohira/view/utils/widget/horizontalpading.dart';
import '../../utils/app_json.dart';
import '../../utils/widget/app_size_text.dart';
import '../../utils/widget/button.dart';
import '../../utils/widget/inputField.dart';
import '../../utils/widget/lodingstate.dart';
import '../../utils/widget/pop.dart';
import '../../utils/widget/set_logo.dart';
import '../../utils/widget/title_text.dart';

class Login extends StatelessWidget {
  LoginController validation = Get.put(LoginController());
  LoginCalling login = Get.put(LoginCalling());
  final internetController = Get.put(InternetCheckerController());

  Login({super.key});

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    final isTablet = screenWidth >= 600;

    ever(login.isLoading, (isLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (isLoading) {
          LoadingState.show(AppJson.loading2);
        } else {
          LoadingState.hide();
        }
      });
    });

    return Obx(() {
      if (!internetController.isConnected.value) {
        return NoInternetWidget(isTablet);
      }

      return Scaffold(
        body: Container(
          height: double.infinity,
          width: double.infinity,
          decoration: BoxDecoration(color: AppColor.white_color),
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isTablet ? 500 : double.infinity,
                ),
                child: horizontalpadding(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: isTablet ? 20 : 10),
                      LoginHeaderWidget(isTablet),
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            children: [
                              LoginFormFieldsWidget(isTablet),
                              SizedBox(height: isTablet ? 30 : 20),
                              LoginSubmitButton(isTablet),
                              SizedBox(height: isTablet ? 24 : 16),
                              OrDividerWidget(isTablet),
                              SizedBox(height: isTablet ? 24 : 16),
                              LoginWithOtpWidget(isTablet),
                              SizedBox(height: isTablet ? 24 : 16),
                              ContinueButtonWidget(isTablet),
                              SizedBox(height: isTablet ? 20 : 10),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        bottomNavigationBar: SignUpBottomNavBar(isTablet),
      );
    });
  }

  /// Widget to display when there is no internet connection
  Widget NoInternetWidget(bool isTablet) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.wifi_off, size: isTablet ? 100 : 80, color: AppColor.pink_color),
            SizedBox(height: isTablet ? 24 : 16),
            Text(
              AppString.noInternetConnection,
              style: TextStyle(
                fontSize: isTablet ? 22 : 18,
                color: AppColor.pink_color,
                fontWeight: FontWeight.w600,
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
              ),
              child:
                  Text(AppString.retry, style: TextStyle(color: Colors.white, fontSize: isTablet ? 16 : 14)),
            ),
          ],
        ),
      ),
    );
  }

  /// Header section with logo, title, and subtitle
  Widget LoginHeaderWidget(bool isTablet) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            setLogo(),
          ],
        ),
        SizedBox(height: isTablet ? 12 : 8),
        title_text(AppString.signin),
        SizedBox(height: isTablet ? 8 : 4),
        sub_titel_text(AppString.subsignin),
        SizedBox(height: isTablet ? 24 : 16),
      ],
    );
  }

  /// Input fields section (Email, Password, Forgot Password)
  Widget LoginFormFieldsWidget(bool isTablet) {
    return Obx(() {
      return Column(
        children: [
          inputField(
            hintText: AppString.hintemail,
            icon: AppIcon.mail,
            controller: validation.email_controller,
            empty: validation.email_type.value,
          ),
          inputField(
            hintText: AppString.hintpassword,
            icon: AppIcon.password,
            controller: validation.password_controller,
            empty: validation.password_type.value,
            isVis: true,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              GestureDetector(
                onTap: () => Get.to(() => Forgetpassword()),
                child: forgetpassword(AppString.forgetPassword),
              ),
            ],
          ),
        ],
      );
    });
  }

  /// Sign-in button widget with form validation and submit logic
  Widget LoginSubmitButton(bool isTablet) {
    return Obx(() {
      var email = validation.email_controller.value.text;
      var password = validation.password_controller.value.text;
      return GestureDetector(
        onTap: () {
          if (email.isEmpty && password.isEmpty) {
            ToastificationError.Error(AppString.errorFillAll);
            validation.email_type.value = true;
            validation.password_type.value = true;
            return;
          } else if (password.isEmpty) {
            ToastificationError.Error(AppString.errorFillPassword);
            validation.password_type.value = true;
            validation.email_type.value = false;
            return;
          } else if (email.isEmpty) {
            ToastificationError.Error(AppString.errorFillEmail);
            validation.email_type.value = true;
            validation.password_type.value = false;
            return;
          } else {
            validation.SiginTab(
              login.loginUser(
                email,
                password,
              ),
            );
            localdatabase().loginstrore(
              email: email,
              password: password,
            );
          }
        },
        child: button(
          validation.login.isLoading.value
              ? AppString.loading
              : AppString.signin,
        ),
      );
    });
  }

  /// 'Or' divider line widget
  Widget OrDividerWidget(bool isTablet) {
    return Row(
      children: [
        Expanded(child: Divider(color: AppColor.textfild_color)),
        SizedBox(width: isTablet ? 16 : 12),
        Text(
          AppString.or,
          style: TextStyle(
            color: AppColor.othersub_color,
            fontSize: isTablet ? 15.0 : 13.0,
          ),
        ),
        SizedBox(width: isTablet ? 16 : 12),
        Expanded(child: Divider(color: AppColor.textfild_color)),
      ],
    );
  }

  /// 'Login with OTP' button widget
  Widget LoginWithOtpWidget(bool isTablet) {
    return GestureDetector(
      onTap: () => Get.to(() => Otp()),
      child: Container(
        height: isTablet ? 52 : 48,
        width: double.infinity,
        decoration: BoxDecoration(
          border: Border.all(color: AppColor.pink_color, width: 1.5),
          borderRadius: BorderRadius.circular(8),
          color: AppColor.white_color,
        ),
        child: Center(
          child: Text(
            "Login with OTP",
            style: TextStyle(
              color: AppColor.pink_color,
              fontSize: isTablet ? 15.0 : 13.0,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  /// 'Continue' button widget
  Widget ContinueButtonWidget(bool isTablet) {
    return GestureDetector(
      onTap: () => Get.off(() => Bottom()),
      child: Text(
        AppString.continues,
        style: TextStyle(
          color: AppColor.pink_color,
          fontSize: isTablet ? 15.0 : 13.0,
          fontWeight: FontWeight.w500,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  /// Bottom navigation bar widget containing Sign Up option
  Widget SignUpBottomNavBar(bool isTablet) {
    return SafeArea(
      child: GestureDetector(
        onTap: () {
          Get.to(
            () => Signup(),
            duration: Duration(milliseconds: 800),
            curve: Curves.easeInOut,
            transition: Transition.rightToLeft,
          );
        },
        child: Container(
          height: isTablet ? 56 : 48,
          decoration: BoxDecoration(color: AppColor.white_color),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                AppString.donthaveanaccount,
                style: TextStyle(fontSize: isTablet ? 14.0 : 12.0),
              ),
              SizedBox(width: 6),
              Text(
                AppString.signUp,
                style: TextStyle(
                  fontSize: isTablet ? 14.0 : 12.0,
                  fontWeight: FontWeight.w600,
                  color: AppColor.pink_color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
