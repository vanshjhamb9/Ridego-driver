// ignore_for_file: unused_import

import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ridego_driver/screen/auth_screen/login_screen.dart';
import 'package:ridego_driver/utils/colors.dart';
import 'package:ridego_driver/utils/font_family.dart';

import '../../bottom_navigation_bar.dart';

var lat;
var long;
var address;

var movingLat;
var movingLong;

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    getCurrentLatAndLong();
    super.initState();
  }

  getCurrentLatAndLong() async {
    print('PRATIK_1');

    // Skip location permission on web
    if (kIsWeb) {
      print('PRATIK_WEB: Running on web - using default location');
      setState(() {
        lat = 28.7041; // Default coordinates (Delhi)
        long = 77.1025;
        print('PRATIK_WEB: Location set');
        initialization();
      });
      return;
    }

    // Mobile-only location code
    LocationPermission permission;
    permission = await Geolocator.checkPermission();
    print('PRATIK_2');

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();

      if (permission == LocationPermission.denied) {
        print('PRATIK_3');
        if (Platform.isAndroid) {
          print('PRATIK_4');
          SystemNavigator.pop();
          print('PRATIK_5');
        } else if (Platform.isIOS) {
          print('PRATIK_6');
          exit(0);
        }
        return;
      }
    }

    print('PRATIK_7');

    var currentLocation = await locateUser();

    setState(() {
      print('PRATIK_8');
      lat = currentLocation.latitude;
      long = currentLocation.longitude;
      print('PRATIK_9');
      initialization();
      print('PRATIK_10');
    });
  }

  void initialization() async {
    bool isLogin = await loginSharedPreferencesGet();
    await Future.delayed(
      const Duration(seconds: 2),
      () {
        if (isLogin) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const LoginScreen(),
            ),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const BottomBarScreen(),
            ),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: whiteColor,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Center(child: Image.asset("assets/image/applogo.png")),
          const SizedBox(height: 20),
          Text(
            "RideGO",
            style: TextStyle(
              color: appColor,
              fontSize: 24,
              fontFamily: FontFamily.sofiaProBold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            "Be the Captain of Every Journey",
            style: TextStyle(
              color: appColor,
              fontSize: 13.5,
              fontFamily: FontFamily.sofiaProBold,
            ),
          ),
        ],
      ),
    );
  }
}

void loginSharedPreferencesSet(bool value) async {
  SharedPreferences preferences = await SharedPreferences.getInstance();
  preferences.setBool("UserLogin", value);
}

Future<bool> loginSharedPreferencesGet() async {
  SharedPreferences preferences = await SharedPreferences.getInstance();
  bool value = preferences.getBool("UserLogin") ?? true;
  return value;
}

Future<Position> locateUser() async {
  return Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
}
