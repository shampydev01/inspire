import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:newinspire/Homescreen.dart';
import 'package:pay/pay.dart';
import 'Affirmation.dart';
import 'MiniExercise.dart';
import 'payment_config.dart';

class EndSession extends StatefulWidget {
  final String moodImage;
  final String moodtext;

  const EndSession({
    Key? key,
    required this.moodImage,
    required this.moodtext,
  }) : super(key: key);

  @override
  State<EndSession> createState() => _EndSessionState();
}

class _EndSessionState extends State<EndSession> with SingleTickerProviderStateMixin {


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFA33C),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 70.h),
            Padding(
              padding:  EdgeInsets.only(right: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  IconButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => Affirmation(
                          moodImage: widget.moodImage,
                          moodtext: widget.moodtext,
                        )),
                      );
                    },
                    icon:  Icon(Icons.arrow_back_ios_new_outlined,
                        color: Colors.black),
                  ),
                  SizedBox(width: 30.w),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(widget.moodImage, height: 30.h, width: 25.w),
                      SizedBox(width: 8.w),
                      Text(
                        widget.moodtext,
                        style:  GoogleFonts.poppins(
                            fontSize: 18.sp, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  SizedBox(width: 20.w),
                  Container(
                    height: 41.h,
                    width: 41.w,
                    decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(90.r)),
                    child:  Icon(Icons.volume_up_rounded,
                        color: Colors.white, size: 20.sp),
                  ),
                ],
              ),
            ),
            SizedBox(height: 15.h,),
            Row(mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Icon(Icons.air,color: Colors.black,size: 20.sp,),
                SizedBox(width: 50.w,),
                Column(
                  children: [
                    Icon(Icons.air,color: Colors.black,size: 10.sp,),
                    SizedBox(height: 3.h,),
                    Icon(Icons.air,color: Colors.black,),
                    SizedBox(height: 5.h,),
                    Icon(Icons.air,color: Colors.black,size: 10.sp,),
                  ],
                ),
              ],
            ),
            SizedBox(height: 5.h,),
            Column(
              children: [
                Text(
                  'Well Done',
                  style: GoogleFonts.poppins(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 35.sp),
                ),
                Text('No seriously- Well done',style: GoogleFonts.poppins(
                    color: Colors.black,
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold
                ),),
              ],
            ),

            SizedBox(height: 30.h,),
            Container(
              height: 330.h,
              width: 324.w,
              decoration: BoxDecoration(color: Color(0xFFffedbb),
                  borderRadius: BorderRadius.circular(18.r)
              ),
              child: Column(mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('  Most people dont even get this \n'
                      'far. You did. That says something\n'
                      '                   about you.',style: GoogleFonts.poppins(color: Colors.black,
                      fontWeight: FontWeight.w400,fontSize: 14.sp),),
                  SizedBox(height: 10.h,),
                  Text('We hope this has made a \n'
                      '             difference.',style: GoogleFonts.poppins(color: Colors.black,
                      fontWeight: FontWeight.w400,fontSize: 14.sp),),
                  SizedBox(height: 15.h,),
                  Text('Even a little one. \n',style: GoogleFonts.poppins(color: Colors.black,
                      fontWeight: FontWeight.w400,fontSize: 14.sp),),
                  Text('  Now... if youre ready to go a step \n'
                      '           further, the doors open.',style: GoogleFonts.poppins(color: Colors.black,
                      fontWeight: FontWeight.w400,fontSize: 14.sp),),
                ],
              ),
            ),
            SizedBox(height: 10.h,),
            Row(mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    Icon(Icons.air,color: Colors.black,size: 10.sp,),
                    SizedBox(height: 3.h,),
                    Icon(Icons.air,color: Colors.black,),
                    SizedBox(height: 5.h,),
                    Icon(Icons.air,color: Colors.black,size: 10.sp,),
                  ],
                ),
                SizedBox(width: 50.w,),
                Icon(Icons.air,color: Colors.black,size: 20.sp,),


              ],
            ),
            Padding(
              padding: const EdgeInsets.all( 10),
              child: Container(
                height: 45.h,
                width: 327.w,
                decoration: BoxDecoration(border: Border.all(color:  Colors.black,width: 1.w),
                  borderRadius: BorderRadius.circular(30.r),
                ),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (context) => MoodSelection()
                      ),
                      ModalRoute.withName('/'),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    minimumSize: Size(double.infinity, 50.sp),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30.r)),
                  ),
                  child: Row(
                    children: [
                      SizedBox(width: 90.w,),
                      Icon(Icons.replay,color: Colors.black,),
                      SizedBox(width: 7.w,),

                      Text(
                        'Start Over',
                        style: GoogleFonts.poppins(color: Colors.black,fontSize: 14.sp),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding:  EdgeInsets.only(bottom: 30,),
              child: Container(
                height: 45.h,
                width: 327.w,
                decoration: BoxDecoration(
                  color:  Colors.black,
                  borderRadius: BorderRadius.circular(25.r),
                ),
                child: ElevatedButton(
                  onPressed: () {
                    _showPremiumDialog(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                  ),
                  child:  Row(
                    children: [
                      SizedBox(width: 70.w,),
                      Icon(Icons.diamond_outlined,color: Colors.yellow,),
                      SizedBox(width: 8.w,),
                      Text(
                        'Explore Premium',
                        style: GoogleFonts.poppins(color: Colors.white,fontSize: 14.sp),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  void _showPremiumDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return Dialog(
          backgroundColor:  Color(0xFFffedbb),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
          child:  Padding(
            padding: const EdgeInsets.all(18),
            child: Column(mainAxisSize: MainAxisSize.min,
              children: [  Row(mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.auto_awesome, color: Color(0xFFFFA33C), size: 46.sp),
                ],
              ),
                Column(mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Unlock premium content",
                      style: GoogleFonts.poppins(fontSize: 15.sp, fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                    SizedBox(height: 5.h,),
                    Text(
                      "Continue your journey with exclusive premium features:",
                      style: GoogleFonts.poppins(fontSize: 14.sp, color: Colors.black,fontWeight: FontWeight.w500),
                      textAlign: TextAlign.center,

                    ),
                  ],
                ),

                SizedBox(height: 16.h),
                Row(
                  children: [
                    Icon(Icons.hexagon, size: 18.sp, color: Colors.black),
                    SizedBox(width: 8.w),
                    Expanded(child: Text("Mini exercise for practical relief", style: GoogleFonts.poppins(color: Colors.black, fontSize: 14.sp))),
                  ],
                ),
                Row(
                  children: [
                    Icon(Icons.hexagon, size: 18.sp, color: Colors.black),
                    SizedBox(width: 8.w),
                    Expanded(child: Text("Deeper reflection prompts for insight", style:  GoogleFonts.poppins(color: Colors.black, fontSize: 14.sp))),
                  ],
                ),
                Row(
                  children: [
                    Icon(Icons.hexagon, size: 18.sp, color: Colors.black),
                    SizedBox(width: 8.w),
                    Expanded(child: Text("Voice journey for guided meditation", style:  GoogleFonts.poppins(color: Colors.black, fontSize: 14.sp))),
                  ],
                ),
                SizedBox(height: 24.h),
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30.r),
                      color:  Color(0xFFFFA33C)
                  ),
                  child: TextButton(
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context)=>MiniExercise(moodImage: widget.moodImage, moodtext: widget.moodtext)));
                    },
                    child: Text(
                      "Upgrade to Premium",
                      style:  GoogleFonts.poppins(color: Colors.black, fontSize: 16.sp ),
                    ),
                  ),
                ),
                SizedBox(height: 8.h),

                TextButton(
                  onPressed: (){
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (context) => MoodSelection()
                      ),
                          (Route<dynamic> route) => false,
                    );
                  },
                  child: Text(
                    "Continue With Free Version",
                    style:  GoogleFonts.poppins(color: Colors.black,fontSize: 16.sp),
                  ),
                ),
              ],
            ),
          ),

        );
      },
    );
  }
}
