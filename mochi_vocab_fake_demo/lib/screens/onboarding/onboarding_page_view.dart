// Class cha: Quản lý các page con. Di chuyển qua lại giữa các page con.

import 'package:flutter/material.dart';
import 'package:mochi_vocab_fake_demo/screens/main/main_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../ultils/enum/onboarding_page_position.dart';
import 'onboarding_child_page.dart';

class OnboardingPageView extends StatefulWidget {
  const OnboardingPageView({super.key});

  @override
  State<OnboardingPageView> createState() => _OnboardingPageViewState();
}

class _OnboardingPageViewState extends State<OnboardingPageView> {
  final _pageController = PageController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        physics: NeverScrollableScrollPhysics(), // Cấm vuốt để chuyển trang.
        controller: _pageController,
        // Truyền vào các Widget con muốn hển thị.
        children: [
          OnboardingChildPage(
            onboardingPagePosition: OnboardingPagePosition.page1,
            nextOnPress: () {
              _pageController.jumpToPage(1);
            },
            backOnPress: () {
              // Không thực hiện gì cả.
            },
            skipOnPress: () {
              _gotoMainScreen();
              _markOnboardingCompleted();
            },
          ),
          OnboardingChildPage(
            onboardingPagePosition: OnboardingPagePosition.page2,
            nextOnPress: () {
              _markOnboardingCompleted();
              _gotoMainScreen();
            },
            backOnPress: () {
              _pageController.jumpToPage(0);
            },
            skipOnPress: () {
              _markOnboardingCompleted();
              _gotoMainScreen();
            },
          ),
          // OnboardingChildPage(
          //   onboardingPagePosition: OnboardingPagePosition.page3,
          //   nextOnPress: () {
          //     _markOnboardingCompleted();
          //     _gotoMainScreen();
          //   },
          //   backOnPress: () {
          //     _pageController.jumpToPage(1);
          //   },
          //   skipOnPress: () {
          //     _markOnboardingCompleted();
          //     _gotoMainScreen();
          //   },
          // ),
        ],
      ),
    );
  }

  void _gotoMainScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => MainScreen()),
    );
  }

  Future<void> _markOnboardingCompleted() async {
    try {
      final SharedPreferences pref = await SharedPreferences.getInstance();
      pref.setBool('kOnboardingCompleted', true);
    } catch (e) {
      print(e);
      return;
    }
  }
}
