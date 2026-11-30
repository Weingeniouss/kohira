// ignore_for_file: avoid_print, deprecated_member_use, avoid_unnecessary_containers

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:kohira/controller/user_inerface/credentials/otp_controller.dart';
import 'package:kohira/view/utils/app_color.dart';
import 'package:kohira/view/utils/app_icon.dart';
import 'package:kohira/view/utils/widget/button.dart';
import 'package:kohira/view/utils/widget/horizontalpading.dart';
import 'package:kohira/view/utils/widget/inputField.dart';
import 'package:otp_text_field/otp_field.dart';
import 'package:otp_text_field/style.dart';
import 'package:kohira/view/utils/widget/bottomNavigation/bottomNavigation.dart';
import 'package:kohira/view/utils/whatsapp_helper.dart';
import '../../utils/app_logo.dart';
import '../../utils/app_string.dart';

class Otp extends StatelessWidget {
  Otp({super.key});

  final OtpUiController controller = Get.put(OtpUiController());

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    final isTablet = screenWidth >= 600;

    return Scaffold(
      backgroundColor: AppColor.white_color,
      body: SafeArea(
        child: Container(
          height: double.infinity,
          width: double.infinity,
          decoration: BoxDecoration(color: AppColor.white_color),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: isTablet ? 500 : double.infinity),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: horizontalpadding(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(height: isTablet ? 40 : 20),
                      logo(isTablet),
                      SizedBox(height: isTablet ? 30 : 20),
                      signIn(controller: controller, isTablet: isTablet),
                      SizedBox(height: isTablet ? 24 : 16),
                      GestureDetector(
                        onTap: () => Get.offAll(() => Bottom()),
                        child: Text(
                          "Skip & Browse App",
                          style: TextStyle(
                            color: AppColor.pink_color,
                            fontSize: isTablet ? 15.0 : 13.0,
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                      SizedBox(height: isTablet ? 30 : 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Widget logo(bool isTablet) =>
    Image.asset(AppLogo.logo, height: isTablet ? 50 : 38, fit: BoxFit.contain);

Widget signIn({required OtpUiController controller, required bool isTablet}) {
  return Container(
    width: double.infinity,
    decoration: BoxDecoration(
      color: AppColor.white_color,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.08),
          spreadRadius: 2,
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Padding(
      padding: EdgeInsets.all(isTablet ? 24 : 16),
      child: Column(
        children: [
          hedingText(isTablet),
          textfield(controller: controller, isTablet: isTablet),
          buttonWidget(controller: controller, isTablet: isTablet),
        ],
      ),
    ),
  );
}

Widget hedingText(bool isTablet) {
  return Column(
    mainAxisAlignment: MainAxisAlignment.start,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        AppString.signin,
        style: TextStyle(
          fontSize: isTablet ? 22.0 : 18.0,
          fontFamily: 'Lora',
          fontWeight: FontWeight.w700,
        ),
      ),
      SizedBox(height: 6),
      Text(
        AppString.newtoKohira,
        style: TextStyle(
          fontFamily: 'Zapf',
          fontSize: isTablet ? 14.0 : 12.0,
        ),
      ),
      SizedBox(height: 12),
    ],
  );
}

Widget textfield({required OtpUiController controller, required bool isTablet}) {
  return Obx(() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: inputField(
                controller: controller.firstNameController,
                hintText: AppString.firstname,
                empty: controller.firstnameType.value,
              ),
            ),
            SizedBox(width: isTablet ? 16 : 12),
            Expanded(
              child: inputField(
                controller: controller.lastNameController,
                hintText: AppString.lastname,
                empty: controller.lastnameType.value,
              ),
            ),
          ],
        ),
        SizedBox(height: 8),
        Row(
          children: [
            GestureDetector(
              onTap: () => WhatsAppHelper.launchWhatsApp(
                  message: "Hello Kohira, I need help with OTP login."),
              child: Image.asset(AppIcon.whatsapp, width: isTablet ? 28 : 22),
            ),
            SizedBox(width: 8),
            Image.asset(AppIcon.india, width: isTablet ? 28 : 22),
            SizedBox(width: 8),
            Text(
              AppString.defaultCountryCode,
              style: TextStyle(fontSize: isTablet ? 14 : 12),
            ),
            SizedBox(width: 12),
            Expanded(
              child: inputField(
                maxLength: 10,
                textInputType: TextInputType.number,
                controller: controller.mobileController,
                hintText: AppString.hintmobile,
                empty: controller.mobileType.value,
              ),
            ),
          ],
        ),
        SizedBox(height: isTablet ? 20 : 16),
      ],
    );
  });
}

Widget buttonWidget({required OtpUiController controller, required bool isTablet}) {
  return Obx(() {
    return controller.otpApi.otpDataShow['status'] == true
        ? Column(
            children: [
              OTPTextField(
                controller: controller.otpFieldController,
                length: 6,
                width: double.infinity,
                fieldWidth: isTablet ? 50 : 42,
                style: TextStyle(fontSize: isTablet ? 18 : 16),
                textFieldAlignment: MainAxisAlignment.spaceAround,
                fieldStyle: FieldStyle.box,
                onChanged: (pin) {
                  controller.otpController.text = pin;
                },
                onCompleted: (pin) {
                  controller.otpController.text = pin;
                },
              ),
              SizedBox(height: isTablet ? 20 : 16),
              GestureDetector(
                onTap: controller.verifyOtpApi.isLoading.value
                    ? null
                    : controller.verifyOtpCode,
                child: button(
                  controller.verifyOtpApi.isLoading.value
                      ? AppString.verifying
                      : AppString.verifyotp,
                  fontSize: isTablet ? 15.0 : 13.0,
                  padding: const EdgeInsets.all(14),
                ),
              ),
              SizedBox(height: 12),
              Obx(
                () => controller.otpApi.minutes.value == 0 &&
                        controller.otpApi.seconds.value == 0
                    ? TextButton(
                        onPressed: () {
                          controller.otpApi.minutes.value = 10;
                          controller.otpApi.seconds.value = 0;
                          controller.otpApi.startTimer();
                        },
                        child: Text(AppString.resendOtp),
                      )
                    : Text(
                        '${AppString.resendOtpIn} ${controller.otpApi.minutes.value}:${controller.otpApi.seconds.value.toString().padLeft(2, '0')}',
                        style: TextStyle(fontSize: isTablet ? 13.0 : 11.0),
                      ),
              )
            ],
          )
        : GestureDetector(
            onTap:
                controller.otpApi.isLoading.value ? null : controller.submitOtp,
            child: button(
              controller.otpApi.isLoading.value
                  ? AppString.pleaseWait
                  : AppString.submit.toUpperCase(),
              fontSize: isTablet ? 15.0 : 13.0,
              padding: const EdgeInsets.all(14),
            ),
          );
  });
}
