import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:newinspire/PepTalk.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'EndSession.dart';

class Affirmation extends StatefulWidget {
  final String moodImage;
  final String moodtext;

  const Affirmation({Key? key, required this.moodImage, required this.moodtext})
    : super(key: key);

  @override
  State<Affirmation> createState() => _AffirmationState();
}

class _AffirmationState extends State<Affirmation>
    with SingleTickerProviderStateMixin {
  String textData = '';
  String heading = '';
  bool LoadingText = true;
  List<String> versions = [];
  int i = 0;
  final snapshot = '';
  int currentIndex = 1;
  bool noMoreShown = false;
  bool showNextButton = true;
  var affirmationData;
  List<String> affirmations = [];
  @override
  void initState() {
    super.initState();
    _loadCurrentVersion();
  }

  Future<void> _loadCurrentVersion() async {
    final prefs = await SharedPreferences.getInstance();

    final snapshot = await FirebaseFirestore.instance
        .collection('moods')
        .doc(widget.moodtext)
        .collection('versions')
        .get();

    versions = snapshot.docs.map((doc) => doc.id).toList();

    if (versions.isEmpty) {
      setState(() {
        affirmations = ["No versions found"];
      });
    }
    final currentVersion = prefs.getString('currentVersion');

    if (currentVersion != null) {
      _getData(currentVersion);
      return;
    }
  }

  Future<void> _getData(String version) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('moods')
        .doc(widget.moodtext)
        .collection('versions')
        .doc(version)
        .collection('categories')
        .doc('affirmation')
        .get();

    if (snapshot.exists) {
      setState(() {
        affirmationData = snapshot.data();
        textData = affirmationData['text1'];
        heading = affirmationData['heading'];
        affirmations = [];
        currentIndex = 1;
        LoadingText = false;
        //showNextButton = false;
      });
    } else {
      setState(() {
        affirmations = ['No data found for $version'];
      });
    }
  }

  void _NextAffirmation() {
    currentIndex++;
    final increment = 'text$currentIndex';

    if (affirmationData.containsKey(increment)) {
      setState(() {
        affirmations.add(affirmationData[increment]);
      });
    } else if (!noMoreShown) {
      setState(() {
        affirmations.add("No more affirmations available.");
        noMoreShown = true;
        showNextButton = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFA33C),
      body: Column(
        children: [
          SizedBox(height: 50.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PepTalk(
                          moodImage: widget.moodImage,
                          moodtext: widget.moodtext,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.arrow_back_ios_new_outlined,
                    color: Colors.black,
                  ),
                ),
                Row(
                  children: [
                    Image.asset(widget.moodImage, height: 30.h, width: 25.w),
                    SizedBox(width: 8.w),
                    Text(
                      widget.moodtext,
                      style: GoogleFonts.poppins(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Container(
                  height: 41.w,
                  width: 41.w,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(90.r),
                  ),
                  child: IconButton(
                    onPressed: () {},
                    icon: Icon(
                      Icons.volume_up_rounded,
                      color: Colors.white,
                      size: 20.w,
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 40.h),
          Text(
            'Your Affirmation',
            style: GoogleFonts.poppins(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 24.sp,
            ),
          ),

          SizedBox(height: 40.h),
          Expanded(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 1.sw,
                  decoration: const BoxDecoration(color: Color(0xFFffedbb)),
                  child: Column(
                    children: [
                      SizedBox(height: 50.h),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 50.w),
                          child: Scrollbar(
                            thumbVisibility: true,
                            radius: Radius.circular(10.r),
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    heading,
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16.sp,
                                    ),
                                  ),
                                  SizedBox(height: 40.h),
                                  Text(
                                    textData,

                                    style: GoogleFonts.poppins(
                                      color: Colors.black,
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  SizedBox(height: 20.h),
                                  ...affirmations.map(
                                    (affirmation) => Padding(
                                      padding: EdgeInsets.only(bottom: 20.h),
                                      child: Text(
                                        affirmation,
                                        style: GoogleFonts.poppins(
                                          color: Colors.black,
                                          fontSize: 16.sp,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 500),
                        transitionBuilder:
                            (Widget child, Animation<double> animation) {
                              // You can try different transitions: fade, slide, scale
                              return FadeTransition(
                                opacity: animation,
                                child: SlideTransition(
                                  position:
                                      Tween<Offset>(
                                        begin: const Offset(
                                          0.0,
                                          0.3,
                                        ), // Slide up slightly
                                        end: Offset.zero,
                                      ).animate(
                                        CurvedAnimation(
                                          parent: animation,
                                          curve: Curves.easeOut,
                                        ),
                                      ),
                                  child: child,
                                ),
                              );
                            },
                        child: showNextButton
                            ? Padding(
                                key: const ValueKey('nextAffirmationButton'),
                                padding: const EdgeInsets.all(10),
                                child: Container(
                                  height: 45.h,
                                  width: 0.85.sw,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: const Color(0xFFFFA33C),
                                      width: 0.5,
                                    ),
                                    borderRadius: BorderRadius.circular(30.r),
                                  ),
                                  child: ElevatedButton(
                                    onPressed: _NextAffirmation,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.transparent,
                                      shadowColor: Colors.transparent,
                                      minimumSize: Size(double.infinity, 50.sp),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          30.r,
                                        ),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        SizedBox(width: 70.w),
                                        const Icon(
                                          Icons.replay,
                                          color: Colors.black,
                                        ),
                                        SizedBox(width: 7.w),
                                        Text(
                                          'Next Affirmations',
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 14.sp,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              )
                            : Padding(
                                key: const ValueKey('navigationButton'),
                                padding: EdgeInsets.only(bottom: 32.h),
                                child: SizedBox(
                                  height: 45.h,
                                  width: 0.85.sw,
                                  child: ElevatedButton(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => EndSession(
                                            moodImage: widget.moodImage,
                                            moodtext: widget.moodtext,
                                          ),
                                        ),
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFFFA33C),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          18.r,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      'Next',
                                      style: GoogleFonts.poppins(
                                        color: Colors.white,
                                        fontSize: 14.sp,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
