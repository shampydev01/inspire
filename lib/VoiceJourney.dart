import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:newinspire/DeeperAffiration.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:newinspire/Homescreen.dart';
import 'package:newinspire/Meditation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'PepTalk.dart';

class VoiceJourney extends StatefulWidget {
  final String moodImage;
  final String moodtext;

  const VoiceJourney({
    Key? key,
    required this.moodImage,
    required this.moodtext,
  }) : super(key: key);

  @override
  State<VoiceJourney> createState() => _VoiceJourneyState();
}

class _VoiceJourneyState extends State<VoiceJourney>
    with SingleTickerProviderStateMixin {
  late final AudioPlayer player;
  late UrlSource path;
  Duration _duration = const Duration();
  Duration _position = const Duration();
  bool isPlaying = false;
  bool isMuted = false;
  String textData = '';
  bool showControls = false;
  bool showtext = false;
  bool LoadingAudio = false;
  bool isAudioCompleted = false;
  bool LoadingText = true;
  List<String> versions = [];
  String voice = '';
  @override
  void initState() {
    super.initState();
    _loadCurrentVersion();
    initPlayer();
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
        voice = "No versions found";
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
        .doc('voicejourney')
        .get();

    if (snapshot.exists) {
      setState(() {
        textData = snapshot['text'];
        voice = snapshot['voice'];
        path = UrlSource(voice);
        bool LoadingText = true;
      });
    } else {
      setState(() {
        voice = 'No data found for $version';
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

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  String formatTime(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(d.inMinutes.remainder(60));
    final seconds = twoDigits(d.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFA33C),
      body: Column(
        children: [
          SizedBox(height: 50.h),
          Padding(
            padding: EdgeInsets.only(right: 8.0.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                IconButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DeeperAffirmatiom(
                          moodImage: widget.moodImage,
                          moodtext: widget.moodtext,
                        ),
                      ),
                    );
                  },
                  icon: Icon(
                    Icons.arrow_back_ios_new_outlined,
                    color: Colors.black,
                    size: 24.sp,
                  ),
                ),
                SizedBox(width: 30.w),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(widget.moodImage, height: 30.h, width: 25.w),
                    SizedBox(width: 8.w),
                    Text(
                      widget.moodtext,
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                SizedBox(width: 30.w),
                Container(
                  height: 41,
                  width: 41,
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
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 40.h),
          Text(
            'Voice Journey',
            style: GoogleFonts.poppins(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 24.sp,
            ),
          ),
          SizedBox(height: 60.h),
          Expanded(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 1.sw,
                  color: Color(0xFFffedbb),
                  child: Column(
                    children: [
                      SizedBox(height: 40.h),
                      Padding(
                        padding: EdgeInsets.only(bottom: 20.h, top: 30.w),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(width: 50.w),
                            Container(
                              height: 30.h,
                              width: 180.w,
                              decoration: BoxDecoration(
                                color: Color(0xFFFFA33C),
                                borderRadius: BorderRadius.circular(18.r),
                              ),

                              child: Center(
                                child: Text(
                                  '5-minutes session',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14.sp,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 10.w),
                            InkWell(
                              onTap: () => setState(() => showtext = !showtext),
                              child: Container(
                                height: 32.h,
                                width: 32.w,
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: Colors.black,
                                    width: 1.w,
                                  ),
                                  borderRadius: BorderRadius.circular(100.r),
                                ),
                                child: Icon(
                                  Icons.sticky_note_2,
                                  size: 16.sp,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 95.h),
                      Expanded(
                        child: Visibility(
                          visible: showtext,

                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 50.w),
                            child: Scrollbar(
                              radius: Radius.circular(10.r),
                              child: SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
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
                      ),
                      // Spacer(),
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

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => Meditation(
                                    moodImage: widget.moodImage,
                                    moodLabel: widget.moodtext,
                                  ),
                                ),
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
                              'Next',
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
                        color: Color(0xFFFFDB9D),
                        borderRadius: BorderRadius.circular(100.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.3),
                            spreadRadius: 5.r,
                            blurRadius: 7.r,
                            offset: Offset(0, 3),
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
                Positioned(
                  top: 100.h,
                  left: 30.w,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 30.0),
                    child: Container(
                      height: 115.h,
                      width: 310.w,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: SliderTheme(
                                  data: SliderTheme.of(context).copyWith(
                                    activeTrackColor: const Color(0xFFFFA33C),
                                    inactiveTrackColor: Colors.grey,
                                    trackHeight: 4.0,

                                    thumbColor: const Color(0xFFFFA33C),
                                  ),
                                  child: SizedBox(
                                    width: 0.75.sw,
                                    child: Slider(
                                      value: _position.inSeconds
                                          .toDouble()
                                          .clamp(
                                            0,
                                            _duration.inSeconds.toDouble(),
                                          ),
                                      onChanged: (value) async {
                                        await player.seek(
                                          Duration(seconds: value.toInt()),
                                        );
                                      },
                                      min: 0,
                                      max: _duration.inSeconds > 0
                                          ? _duration.inSeconds.toDouble()
                                          : 1,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                Text(
                                  'Introduction',
                                  style: GoogleFonts.poppins(
                                    color: Colors.black,
                                    fontSize: 12,
                                  ),
                                ),
                                SizedBox(width: 25.w),
                                Text(
                                  'Breathing',
                                  style: GoogleFonts.poppins(
                                    color: Colors.black,
                                    fontSize: 12,
                                  ),
                                ),
                                SizedBox(width: 25.w),
                                Text(
                                  'Reflection',
                                  style: GoogleFonts.poppins(
                                    color: Colors.black,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Text(
                                formatTime(_position),
                                style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(width: 40.w),
                              Text(
                                formatTime(_duration),
                                style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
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
