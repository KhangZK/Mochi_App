import 'package:flutter/material.dart';
import 'package:mochi_vocab_fake_demo/screens/main/main_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../onboarding/onboarding_page_view.dart';

class IntroScreen extends StatelessWidget {
  const IntroScreen({super.key});

  Future<void> _checkAppState(BuildContext context) async {
    // Kiểm tra xem cờ kOnboardingCompleted.
    Future.delayed(Duration(seconds: 2));
    final isCompleted = await _isOnboardingCompleted();
    if (isCompleted) {
      // Di chuyển đến màn hình Welcome.
      if (!context.mounted) {
        return;
      }
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => MainScreen()),
      );
    } else {
      // Di chuyển đến màn hình Onboarding.
      if (!context.mounted) {
        return;
      }
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => OnboardingPageView()),
      );
    }
  }

  Future<bool> _isOnboardingCompleted() async {
    try {
      final SharedPreferences pref = await SharedPreferences.getInstance();
      final result = pref.getBool('kOnboardingCompleted');
      return result ?? false;
    } catch (e) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {

    _checkAppState(context);
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(child: _buildBodyPage()),
    );
  }

  Center _buildBodyPage() {
    return Center(
      child: Container(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [_buildIconSplash(), _buildTextSplash()],
        ),
      ),
    );
  }

  Container _buildTextSplash() {
    return Container(
      margin: EdgeInsets.only(top: 20),
      child: Text(
        'Mochi App',
        style: TextStyle(
          color: Colors.black,
          fontSize: 40,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Image _buildIconSplash() {

    return Image.asset(
      "assets/icons/books_logo.png",
      width: 95.03,
      height: 80.46,
      fit: BoxFit.contain,
    );
  }
}