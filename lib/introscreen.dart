import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:newinspire/Reset.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';


class IntroScreen extends StatefulWidget {
  final String moodImage;
  final String moodLabel;

  const IntroScreen({
    super.key,
    required this.moodImage,
    required this.moodLabel,
  });

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  bool _showButton = false;


  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.elasticOut,
      ),
    );
    _controller.forward();

    Future.delayed(const Duration(seconds: 2), () {
      setState(() {
        _showButton = true;
      });
    });


    _playBackgroundMusic();
  }

  Future<void> _playBackgroundMusic() async {
    try {
      await _audioPlayer.setSource(AssetSource('audio/chapa.mp3'));
      await _audioPlayer.setReleaseMode(ReleaseMode.loop);
      await _audioPlayer.setVolume(0.5);
      await _audioPlayer.resume();

    } catch (e) {
      debugPrint("Error playing audio: $e");
    }
  }

  Future<void> _stopMusic() async {
    await _audioPlayer.stop();
  }

  @override
  void dispose() {
    _controller.dispose();
    _stopMusic();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _onContinue() async {
    await _stopMusic();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isIntroShown', true);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => QuickReset(
          moodImage: widget.moodImage,
          moodLabel: widget.moodLabel,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(seconds: 1),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFFA33C), Color(0xFFFF9F33)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Center(
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Padding(
                  padding:  EdgeInsets.symmetric(horizontal: 30.0.w),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.8, end: 1),
                        duration: Duration(milliseconds: 1500),
                        curve: Curves.elasticOut,
                        builder: (context, value, child) => Transform.scale(
                          scale: value,
                          child: Image.asset(
                            widget.moodImage,
                            height: 150.h,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                       SizedBox(height: 40.h),

                      Text(
                        "Welcome to InspireMeNow!",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 30.sp,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                          shadows: [
                            Shadow(
                              blurRadius: 10.r,
                              color: Colors.black26,
                              offset: Offset(2, 2),
                            ),
                          ],
                        ),
                      ),
                       SizedBox(height: 15.h),

                      Text(
                        "Your daily dose of motivation starts here ",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          color: Colors.white70,
                          fontSize: 20.sp,
                          height: 1.4.h,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                       SizedBox(height: 60.h),

                      AnimatedOpacity(
                        opacity: _showButton ? 1.0 : 0.0,
                        duration:  Duration(milliseconds: 800),
                        curve: Curves.easeInOut,
                        child: ElevatedButton(
                          onPressed: _onContinue,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor:  Color(0xFFFFA33C),
                            elevation: 6,
                            shadowColor: Colors.black26,
                            padding:  EdgeInsets.symmetric(
                                horizontal: 60.w, vertical: 16.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(40.r),
                            ),
                          ),
                          child: Text(
                            "Get Started",
                            style: GoogleFonts.poppins(
                              fontSize: 17.sp,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),

                       SizedBox(height: 40.h),

                      AnimatedOpacity(
                        opacity: _showButton ? 1.0 : 0.0,
                        duration:  Duration(seconds: 1),
                        child: Text(
                          "✨ Let's spark your inspiration journey!",
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            color: Colors.white70,
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      )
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
