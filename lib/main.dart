import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:newinspire/Homescreen.dart';
import 'package:newinspire/Meditation.dart';
import 'package:newinspire/SplashScreen.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  FirebaseApp app = await Firebase.initializeApp(
      options: FirebaseOptions(
        apiKey: "AIzaSyCMlGnW8XkSoa-k5guk5WQKyHjgtmCV6R4",
        appId: "1:760983646847:android:903880426d9e274ec9c54a",
        messagingSenderId: "760983646847",
        projectId: "inspire-me-now-f84c3",
      ));
  print(app.name + "Firebase connected");
  runApp( MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(412, 917),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          title: 'Flutter Demo',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          ),
          navigatorKey: navigatorKey,
          home: SplashScreen(),
        );
      },
    );
  }
}

