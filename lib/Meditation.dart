import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:newinspire/Homescreen.dart';
import 'PepTalk.dart';

class Meditation extends StatefulWidget {
  final String moodImage;
  final String moodLabel;

  const Meditation({Key? key, required this.moodImage, required this.moodLabel})
    : super(key: key);

  @override
  State<Meditation> createState() => _MeditationState();
}

class _MeditationState extends State<Meditation> {
  List<String> versions = [];
  late final AudioPlayer player;
  late UrlSource path;

  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  bool isPlaying = false;
  bool isMuted = false;
  bool showControls = false;
  bool isAudioCompleted = false;
  String textData = '';
  String heading = '';
  String voice = '';
  bool LoadingText = true;
  bool LoadingAudio = false;

  final List<double> waveform = [
    0.4,
    0.3,
    0.6,
    0.5,
    0.4,
    0.2,
    0.4,
    0.6,
    0.5,
    0.1,
    0.2,
    0.4,
    0.3,
    0.6,
    0.5,
    0.4,
    0.2,
    0.3,
    0.3,
    0.5,
    0.4,
    0.6,
    0.2,
    0.4,
    0.4,
    0.3,
    0.4,
    0.2,
    0.3,
    0.6,
    0.3,
    0.5,
  ];

  @override
  void initState() {
    super.initState();
    initPlayer();
    _getData();
  }

  Future<void> _getData() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('meditations')
        .doc('meditation-id')
        .get();

    if (snapshot.exists) {
      setState(() {
        heading = snapshot['heading'];
        textData = snapshot['text'];
        voice = snapshot['audioUrl'];
        LoadingText = false;
        path = UrlSource(voice);
      });
    } else {
      setState(() {
        voice = 'No data found for Meditation';
      });
    }
  }

  Future<void> initPlayer() async {
    player = AudioPlayer();

    player.onDurationChanged.listen((d) {
      setState(() => _duration = d);
    });

    player.onPositionChanged.listen((p) {
      setState(() {
        _position = p;
        if (_duration.inSeconds > 0 &&
            _position.inSeconds >= _duration.inSeconds) {
          isAudioCompleted = true;
        }
      });
    });

    player.onPlayerComplete.listen((event) {
      setState(() {
        isPlaying = false;
        _position = _duration;
        isAudioCompleted = true;
        showControls = true;
      });
    });
  }

  void playPause() async {
    if (isPlaying) {
      await player.pause();
    } else {
      setState(() => LoadingAudio = true);
      await player.play(path);
      setState(() {
        showControls = true;
        LoadingAudio = false;
      });
    }
    if (_position >= _duration) {
      await player.seek(Duration.zero);
    }
    setState(() => isPlaying = !isPlaying);
  }

  String formatTime(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(d.inMinutes.remainder(60));
    final seconds = twoDigits(d.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

  Widget buildWaveform() {
    int totalBars = waveform.length;
    int currentBar = _duration.inSeconds > 0
        ? (_position.inSeconds / _duration.inSeconds * totalBars).floor()
        : 0;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(totalBars, (index) {
        bool isPlayed = index <= currentBar;
        return Container(
          margin: EdgeInsets.symmetric(horizontal: 2.w),
          width: 4.w,
          height: (waveform[index] * 50).clamp(10, 50).toDouble(),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4.r),
            color: isPlayed ? const Color(0xFFFFA33C) : Colors.grey.shade400,
          ),
        );
      }),
    );
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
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
                    Navigator.pop(context);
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
                      widget.moodLabel,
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
                    onPressed: () async {
                      if (isMuted) {
                        await player.setVolume(1);
                      } else {
                        await player.setVolume(0);
                      }
                      setState(() => isMuted = !isMuted);
                    },
                    icon: Icon(
                      isMuted
                          ? Icons.volume_off_rounded
                          : Icons.volume_up_rounded,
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
            'Meditation',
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
                      SizedBox(height: 70.h),
                      if (showControls) ...[
                        SizedBox(
                          height: 28.h,
                          width: 0.8.sw,
                          child: buildWaveform(),
                        ),
                        SizedBox(height: 10.h),
                        SizedBox(
                          width: 0.75.sw,
                          child: Slider(
                            value: _position.inSeconds
                                .clamp(0, _duration.inSeconds)
                                .toDouble(),
                            onChanged: (value) async {
                              await player.seek(
                                Duration(seconds: value.toInt()),
                              );
                            },
                            min: 0,
                            max: _duration.inSeconds.toDouble(),
                            inactiveColor: Colors.grey.shade400,
                            activeColor: const Color(0xFFFFA33C),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 30.w),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Text(
                                formatTime(_position),
                                style: GoogleFonts.poppins(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(width: 90.w),
                              Text(
                                formatTime(_duration),
                                style: GoogleFonts.poppins(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      SizedBox(height: 20.h),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 50.w),
                          child: Scrollbar(
                            thumbVisibility: false,
                            radius: Radius.circular(10.r),
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(height: 20.h),
                                  if (LoadingText)
                                    Center(
                                      child: SizedBox(
                                        height: 35.h,
                                        width: 35.w,
                                        child: CircularProgressIndicator(
                                          color: Color(0xFFFFA33C),
                                          strokeWidth: 3,
                                        ),
                                      ),
                                    )
                                  else ...[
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
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: 20.h),
                      Padding(
                        padding: EdgeInsets.only(bottom: 32.h),
                        child: SizedBox(
                          height: 45.h,
                          width: 0.85.sw,
                          child: ElevatedButton(
                            onPressed: () async {
                              if (!isAudioCompleted) {
                                FToast fToast = FToast();
                                fToast.init(context);
                                Widget toast = Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 24.w,
                                    vertical: 14.h,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(25.r),
                                    color: Colors.black,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.2),
                                        blurRadius: 6,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.info_outline,
                                        color: Colors.white,
                                      ),
                                      SizedBox(width: 8.w),
                                      Text(
                                        "Complete the audio first",
                                        style: GoogleFonts.poppins(
                                          color: Colors.white,
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                );

                                fToast.showToast(
                                  child: toast,
                                  gravity: ToastGravity.TOP,
                                  toastDuration: const Duration(seconds: 2),
                                );
                                return;
                              }

                              if (isPlaying) {
                                await player.pause();
                                setState(() => isPlaying = false);
                              }

                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => MoodSelection(),
                                ),
                                ModalRoute.withName('/'),
                              );
                            },

                            style: ElevatedButton.styleFrom(
                              backgroundColor: isAudioCompleted
                                  ? const Color(0xFFFFA33C)
                                  : Colors.grey,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18.r),
                              ),
                              elevation: 3,
                            ),
                            child: Text(
                              'Finish',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: -27.h,
                  left: (1.sw - 75.w) / 2,
                  child: GestureDetector(
                    onTap: playPause,
                    child: Container(
                      height: 75.w,
                      width: 75.w,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFDB9D),
                        borderRadius: BorderRadius.circular(100.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.3),
                            spreadRadius: 5.r,
                            blurRadius: 7.r,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Center(
                        child: LoadingAudio
                            ? SizedBox(
                                height: 25.h,
                                width: 25.w,

                                child: const CircularProgressIndicator(
                                  color: Color(0xFFFFA33C),
                                  strokeWidth: 3,
                                ),
                              )
                            : Icon(
                                isPlaying ? Icons.pause : Icons.play_arrow,
                                color: isPlaying
                                    ? Colors.black
                                    : const Color(0xFFFFA33C),
                                size: 48.w,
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
    );
  }
}
