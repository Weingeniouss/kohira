// ignore_for_file: deprecated_member_use, dead_null_aware_expression, prefer_const_constructors, avoid_print
// Registered a new Firebase ios app on Firebase project kohira-2ac25.
// Firebase configuration file lib\firebase_options.dart generated successfully with the following Firebase apps:
//
// Platform  Firebase App Id
// android   1:346758579783:android:cbbe85b0324c7a6ba45362
// ios       1:346758579783:ios:d1a15726b5fabe9ea45362

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:kohira/view/screen/credentials/otp.dart';
import 'package:kohira/view/utils/widget/bottomNavigation/bottomNavigation.dart';
import 'package:kohira/view/utils/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toastification/toastification.dart';
import 'firebase_options.dart';

Future<void> main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    print('Failed to load .env file: $e');
  }
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  pref = await SharedPreferences.getInstance();

  Fristname = pref!.getString('fristname') ?? '';
  Lastname = pref!.getString('lastname') ?? '';
  Mobile = pref!.getString('mobile') ?? '';
  Email = pref!.getString('email') ?? '';
  Countrycode = pref!.getString('countrycode') ?? '';
  Password = pref!.getString('password') ?? '';

  tokans = pref!.getString('tokan') ?? '';
  islogin = pref!.getBool('login') ?? false;

  if (tokans.isNotEmpty || Mobile.isNotEmpty) {
    islogin = true;
    pref!.setBool('login', true);
  }

  if (!islogin) {
    cartCount = pref!.getString('count') ?? '0';
    wishCount = pref!.getString('wishcount') ?? '0';
    print('Guestuser Cartcount :- $cartCount');
    print('Guestuser Wishcount :- $wishCount');
  }

  print('Fristname $Fristname');
  print('Lastname $Lastname');
  print('Mobile $Mobile');
  print('Email $Email');
  print('Countrycode $Countrycode');
  print('Password $Password');

  print('Is Login :- $islogin');

  print('tokans :- $tokans');
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ToastificationWrapper(
      child: GetMaterialApp(
        theme: ThemeData(fontFamily: 'Poppins'),
        debugShowCheckedModeBanner: false,
        title: 'Kohira',
        home: islogin ? Bottom() : Otp(),
      ),
    );
  }
}
