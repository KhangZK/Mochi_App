// Đóng vai trò là giao diện màn hình.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../ultils/enum/onboarding_page_position.dart';

class OnboardingChildPage extends StatefulWidget {
  final OnboardingPagePosition onboardingPagePosition;
  final VoidCallback nextOnPress;
  final VoidCallback backOnPress;
  final VoidCallback skipOnPress;

  const OnboardingChildPage({
    super.key,
    required this.onboardingPagePosition,
    required this.nextOnPress,
    required this.backOnPress,
    required this.skipOnPress,
  });

  @override
  State<OnboardingChildPage> createState() => _OnboardingChildPageState();
}

class _OnboardingChildPageState extends State<OnboardingChildPage> {
  String _selectedLanguage = 'vi';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildSkipButton(),
              _buildOnboardingImage(),
              _buildOnboardingPageControl(),
              _buildOnboardingTitleAndContent(),
              SizedBox(height: 10,),
              if (widget.onboardingPagePosition == OnboardingPagePosition.page2)
                _buildOnboardingChooseLanguage(),
              _buildOnboardingButtonPreAndNext(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSkipButton() {
    return Container(
      margin: EdgeInsets.only(top: 14),
      alignment: AlignmentDirectional.centerStart,
      child: TextButton(
        onPressed: widget.skipOnPress,
        child: Text(
          "skip_button".tr(),
          style: TextStyle(fontSize: 16, color: Colors.black.withOpacity(0.44)),
        ),
      ),
    );
  }

  Widget _buildOnboardingImage() {
    return Image.asset(
      widget.onboardingPagePosition.onboardingPageImage(),
      height: 296,
      width: 271,
      fit: BoxFit.contain,
    );
  }

  Widget _buildOnboardingPageControl() {
    /**
     * Ở page 1 thí sáng ở vị trí 1 và xám ở 2 vị trí còn lại.
     * Tương tự cho page 2, 3.
     * */
    return Container(
      margin: EdgeInsets.only(top: 51.22),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Vị trí 1
          Container(
            width: 26.24,
            height: 4,
            decoration: BoxDecoration(
              color:
                  widget.onboardingPagePosition == OnboardingPagePosition.page1
                      ? Colors.black
                      : Colors.black.withOpacity(0.5),
              borderRadius: BorderRadius.circular(56),
            ),
          ),
          // Vị trí 2
          Container(
            width: 26.24,
            height: 4,
            margin: EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color:
                  widget.onboardingPagePosition == OnboardingPagePosition.page2
                      ? Colors.black
                      : Colors.black.withOpacity(0.5),
              borderRadius: BorderRadius.circular(56),
            ),
          ),
          // Vị trí 3
          // Container(
          //   width: 26.24,
          //   height: 4,
          //   decoration: BoxDecoration(
          //     color:
          //         onboardingPagePosition == OnboardingPagePosition.page3
          //             ? Colors.black
          //             : Colors.black.withOpacity(0.5),
          //     borderRadius: BorderRadius.circular(56),
          //   ),
          // ),
        ],
      ),
    );
  }

  Widget _buildOnboardingTitleAndContent() {
    return Container(
      margin: EdgeInsets.only(top: 50, left: 38, right: 20),

      child: Column(
        children: [
          Text(
            textAlign: TextAlign.center,
            widget.onboardingPagePosition.onboardingPageTitle(),
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.black.withOpacity(0.87),
            ),
          ),
          SizedBox(height: 42),
          Text(
            textAlign: TextAlign.center,
            widget.onboardingPagePosition.onboardingPageContent(),
            style: TextStyle(
              fontSize: 16,
              color: Colors.black.withOpacity(0.87),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', _selectedLanguage);
  }

  Widget _buildOnboardingChooseLanguage() {
    return ListTile(
      title: Text('select_language'.tr()),
      subtitle: Text(
        _selectedLanguage == 'en' ? 'english'.tr() : 'vietnamese'.tr(),
      ),
      trailing: DropdownButton<String>(
        value: _selectedLanguage,
        items: [
          DropdownMenuItem(value: 'en', child: Text('english'.tr())),
          DropdownMenuItem(value: 'vi', child: Text('vietnamese'.tr())),
        ],
        onChanged: (value) {
          if (value != null) {
            setState(() async {
              _selectedLanguage = value;
              if (_selectedLanguage == 'en') {
                await context.setLocale(const Locale('en'));
              } else {
                await context.setLocale(const Locale('vi'));
              }
            });
            // context.setLocale(Locale(value));
          }
        },
      ),
    );
  }

  Widget _buildOnboardingButtonPreAndNext() {
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: 24,
      ).copyWith(top: 107, bottom: 62),
      child: Row(
        children: [
          if(widget.onboardingPagePosition ==
              OnboardingPagePosition.page2) _buildBackButton(),
          const Spacer(),
          ElevatedButton(
            onPressed: () {
              if (widget.onboardingPagePosition ==
                  OnboardingPagePosition.page2) {
                _saveLanguage();
              }
              widget.nextOnPress.call();

              // Cách 2: nextOnPressed();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green[600],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            child: Text(
              widget.onboardingPagePosition == OnboardingPagePosition.page2
                  ? "get_started_button".tr()
                  : "next_button".tr(),
              style: TextStyle(fontSize: 16, color: Colors.black),
            ),
          ),
        ],
      ),
    );
  }

  TextButton _buildBackButton() {
    return TextButton(
          onPressed: () {
            widget.backOnPress.call();
          },
          child: Text(
            "back_button".tr(),
            style: TextStyle(
              fontSize: 16,
              color: Colors.black.withOpacity(0.44),
            ),
          ),
        );
  }
}
