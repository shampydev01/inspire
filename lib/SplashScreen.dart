import 'dart:async';
import 'package:google_fonts/google_fonts.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:newinspire/Homescreen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
class SplashScreen extends StatefulWidget {


  const SplashScreen({super.key});


  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  var subscription;
  final connectionChecker = InternetConnectionChecker.instance;

  @override
  void initState() {
    super.initState();
    _initAnimations();
    InternetChecker();
    Future.delayed(Duration(seconds: 2), () {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (context) =>MoodSelection()));
    });
  }

  void InternetChecker() {
    bool isDialogVisible = false;
    bool isRetrying = false;

    subscription = connectionChecker.onStatusChange.listen((InternetConnectionStatus status) {
      if (status == InternetConnectionStatus.disconnected && !isDialogVisible) {
        isDialogVisible = true;
        showDialog(
          barrierDismissible: false,
          context: navigatorKey.currentContext!,
          builder: (BuildContext context) {
            return PopScope(
                canPop: false,

                child:AlertDialog(
                  title: Text(
                    "No Internet",
                    style: GoogleFonts.poppins(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  content: Text(
                    "Your device is not connected to the internet.",
                    style: GoogleFonts.poppins(fontSize: 14.sp),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        if (isRetrying) return;
                        isRetrying = true;
                        connectionChecker.hasConnection.then((hasInternet) {
                          if (hasInternet) {
                            if (Navigator.canPop(context)) {
                              Navigator.pop(context);
                              isDialogVisible = false;
                            }
                          } else {
                            isRetrying = false;
                          }
                        });
                      },
                      child: Text(
                        "Retry",
                        style: GoogleFonts.poppins(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFFFFA33C),
                        ),
                      ),
                    ),
                  ],
                )
            );

          },
        );
      }

      if (status == InternetConnectionStatus.connected && isDialogVisible) {
        isDialogVisible = false;
        if (navigatorKey.currentContext != null && Navigator.canPop(navigatorKey.currentContext!)) {
          Navigator.pop(navigatorKey.currentContext!);
        }
      }
    });
  }


  void _initAnimations() {
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _scaleAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _opacityAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    subscription.close();
    subscription.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    InternetChecker();
    return Scaffold(
      backgroundColor: const Color(0xFFFFA33C),
      body: Center(
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: FadeTransition(
            opacity: _opacityAnimation,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/images/Group.png',
                  height: 66.h,
                  width: 87.w,
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Inspire",
                      style: GoogleFonts.poppins(
                        fontSize: 45.sp,
                        fontWeight: FontWeight.bold,
                        height: 1.0.h,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Text(
                      " Me Now",
                      style: GoogleFonts.poppins(
                        fontSize: 45.sp,
                        fontWeight: FontWeight.bold,
                        height: 1.0.h,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
