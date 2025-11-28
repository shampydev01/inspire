import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:newinspire/Model_class.dart';
import 'package:newinspire/Reset.dart';
import 'package:newinspire/introscreen.dart';
import 'package:shared_preferences/shared_preferences.dart';


class MoodSelection extends StatefulWidget {
  @override
  State<MoodSelection> createState() => _MoodSelectionState();
}

class _MoodSelectionState extends State<MoodSelection> {
  String? selectedMoodIcon;
  String? selectedMoodName;
  String? userUid;
  String? _deviceId;
  bool? active = true;

  @override
  void initState() {
    super.initState();
    _initializeUser();

  }


  Future<void> _initializeUser() async {
    await _anonymousLogin();
    await _loadDeviceId();
    await _checkUserStatus();
  }

  Future<void> _anonymousLogin() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        UserCredential credential =
        await FirebaseAuth.instance.signInAnonymously();
        userUid = credential.user?.uid;
        assert(userUid != null ,"New anonymous login successful: $userUid");
      } else {
        userUid = user.uid;
        print(" Existing user detected: $userUid");
      }
    } catch (e) {
      print(" Anonymous login failed: $e");
    }
  }

  Future<void> _loadDeviceId() async {
    try {
      DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
      String? id;

      if (defaultTargetPlatform == TargetPlatform.android) {
        AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
        id = androidInfo.id;
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
        id = iosInfo.identifierForVendor;
      }

      setState(() {
        _deviceId = id;
      });

      print("Device ID fetched: $_deviceId");
    } catch (e) {
      print("Failed to get device ID: $e");
    }
  }
  Future<void>_inactive()async{
    if(active==false){
      showDialog(
          barrierDismissible: false,
          context: context, builder: (BuildContext context) {
        return PopScope(
            canPop: false,
            child:AlertDialog(
              title: Text("Blocked", style: GoogleFonts.poppins(
                  fontSize: 14.sp, fontWeight: FontWeight.bold),),
              content: Text("You are blocked by the admin",
                style: GoogleFonts.poppins(fontSize: 14.sp),),
              actions: [
                TextButton(
                  onPressed: () {
                  },
                  child: Text("Retry", style: GoogleFonts.poppins(fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFFA33C)),),
                ),
              ],
            )
        );
      });
    }
  }
  Future<void> _saveUseractivity()async{
    final userStatus = await FirebaseFirestore.instance.collection('users').doc(_deviceId);
    final doc = await userStatus.get();


    if(doc.exists){
      await userStatus.update({
        'lastSeen': FieldValue.serverTimestamp(),
      });
    }

    else{
      await userStatus.set({
        'createdAt': FieldValue.serverTimestamp(),
        'lastSeen': FieldValue.serverTimestamp(),
        'Status': true,
      });
    }
  }
Future<void> introLogic(String imagePath, String label) async {
    setState(() {
      selectedMoodIcon = imagePath;
      selectedMoodName = label;
    });

    final prefs = await SharedPreferences.getInstance();
    bool isIntroShown = prefs.getBool('isIntroShown') ?? false;


    if (!isIntroShown) {
      await Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => IntroScreen(
            moodImage: imagePath,
            moodLabel: label,
          ),
        ),
      );
    }
    else {
      print('else is running');
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => QuickReset(
            moodImage: imagePath,
            moodLabel: label,
          ),
        ),
      );
    }
  }
  Future<void> _saveUserToFirestore() async {
    Users  user = Users(uid: _deviceId, mood: selectedMoodName);
    if (_deviceId == null || userUid == null) {
      print("Cannot save user data. Missing deviceId or userUid.");
      return;

    }
    try {
      await FirebaseFirestore.instance.collection('users').doc(_deviceId).collection('mood').add({
        ...user.toJson(),
        'createdAt': FieldValue.serverTimestamp(),
      },);

      print("User data saved in Firestore with deviceId: $_deviceId");
    } catch (e) {
      print("Failed to save user data to Firestore: $e");
    }
  }
  Future<void> _saveSessions()async{
    Users  user = Users(uid: _deviceId, mood: selectedMoodName);
    await FirebaseFirestore.instance.collection('sessions').doc(selectedMoodName).collection('userssession').add({
      ...user.toJson(),
      'sessionTime': FieldValue.serverTimestamp(),
    });
  }
  Future<void> _totalnumberofSessions()async{
    final totalSessions = await FirebaseFirestore.instance.collection('sessions').doc(selectedMoodName);
    final doc = await totalSessions.get();

    if(doc.exists){
      await totalSessions.update({
        'totalnumberofsession':FieldValue.increment(1)
      });
    }

    else{
      await totalSessions.set({
        'totalnumberofsession':1,
      });
    }
  }
  Future<void> _weeklyUsers()async{
    final userDoc = FirebaseFirestore.instance.collection('users').doc(_deviceId);
    final userSnapshot = await userDoc.get();
  
    if (!userSnapshot.exists) {
      await userDoc.set({
        'createdAt': FieldValue.serverTimestamp(),
        'Status': true,
      });
  
      final counterDoc = FirebaseFirestore.instance
          .collection('users')
          .doc('totalnumberofusers');
  
      await counterDoc.set({
        'weeklyusers': FieldValue.increment(1),
      }, SetOptions(merge: true));
  
    }
  }
  Future<void> _totalusers()async{
    if (_deviceId == null) return;
  
    final userDoc = FirebaseFirestore.instance.collection('users').doc(_deviceId);
    final userSnapshot = await userDoc.get();
  
    if (!userSnapshot.exists) {
      await userDoc.set({
        'createdAt': FieldValue.serverTimestamp(),
        'Status': true,
      });
  
      final counterDoc = FirebaseFirestore.instance
          .collection('users')
          .doc('totalnumberofusers');
  
      await counterDoc.set({
        'totalusers': FieldValue.increment(1),
      }, SetOptions(merge: true));
  
    }
  }
  Future<void> _checkUserStatus()async{
    final doc = await FirebaseFirestore.instance.collection('users').doc(_deviceId).get();
    if(doc.exists){
      setState(() {
        active = doc.data()?['Status'] ?? true;
      });
      if(active==false){
        _inactive();
      }
    }
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFA33C),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 100.h),
            Image.asset('assets/images/Group.png', height: 38.h, width: 49.w),
            SizedBox(height: 40.h),
            Text(
              'How are you feeling?',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 25.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Tap the one that fits best',
              style: GoogleFonts.poppins(color: Colors.white, fontSize: 17.sp),
            ),
            SizedBox(height: 90.h),


            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _buildMoodRow([
                    ["assets/images/chair.png", "Lonely", Color(0xFFF3D5DF)],
                    ["assets/images/heartbreak.png", "Heartbroken", Color(0xFFF9C4B4)],
                    ["assets/images/location.png", "Lost", Color(0xFFFFE390)],
                  ]),
                  SizedBox(height: 7.h),
                  _buildMoodRow([
                    ["assets/images/wave.png", "Anxious", Color(0xFFC9D1E6)],
                    ["assets/images/twave.png", "Overwhelmed", Color(0xFFE4D7C7)],
                    ["assets/images/battery.png", "Unmotivated", Color(0xFFF8C5B4)],
                  ]),
                  SizedBox(height: 7.h),
                  _buildMoodRow([
                    ["assets/images/hand.png", "Guilty", Color(0xFFFFE390)],
                    ["assets/images/sad.png", "Insecure", Color(0xFFC9D1E6)],
                    ["assets/images/circlecross.png", "Empty", Color(0xFFF8C5B4)],
                  ]),
                  SizedBox(height: 7.h),
                  _buildMoodRow([
                    ["assets/images/bolt.png", "Stresses", Color(0xFFFFE390)],
                    ["assets/images/cross.png", "Angry", Color(0xFFF7B59B)],
                    ["assets/images/drop.png", "Betrayed", Color(0xFFE3C0BE)],
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMoodRow(List<List<dynamic>> moods) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: moods.map((mood) {
        return _moodBox(mood[0] as String, mood[1] as String, mood[2] as Color);
      }).toList(),
    );
  }

  Widget _moodBox(String imagePath, String label, Color bgColor) {
    final bool isSelected = selectedMoodName == label;

    return GestureDetector(
      onTap: () {
           introLogic(imagePath, label);
        setState(() {
          selectedMoodIcon = imagePath;
          selectedMoodName = label;
        });
        _saveUserToFirestore();
        _saveSessions();
        _saveUseractivity();
        _totalnumberofSessions();
        // _totalusers();
        // _weeklyUsers();
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => QuickReset(
              moodImage: selectedMoodIcon!,
              moodLabel: selectedMoodName!,
            ),
          ),
        );
      },
      child: Container(
        height: 85.h,
        width: 120.w,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10.r),
          border: isSelected
              ? Border.all(color: Colors.black87, width: 2.w)
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(imagePath,
                height: 25.h, width: 25.w, fit: BoxFit.contain),
            SizedBox(height: 6.h),
            Text(
              label,
              style:GoogleFonts.poppins(
                color: Colors.black87,
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
