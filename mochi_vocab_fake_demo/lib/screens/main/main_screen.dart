import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mochi_vocab_fake_demo/screens/search/search_screen.dart';

import '../history/history_screen.dart';
import '../learn/topic_screen.dart';
import '../preview/preview_screen.dart';
import '../setting/setting_screen.dart';

class MainScreen extends StatefulWidget {
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  // các màn hình giả lập
  final List<Widget> _screens = [
    SearchScreen(),
    LearnScreen(),
    ReviewScreen(),
    HistoryScreen(),
    SettingScreen(),
  ];

  void _onItemTapped(int index) {
    // if (index == 2) return;

    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey,
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: "bottom_navigator_bar_label_search".tr(),
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.school),
            label: "bottom_navigator_bar_label_learn".tr(),
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: "bottom_navigator_bar_label_review".tr(),
            // icon: Container(),
            // label: '',
            // backgroundColor: Colors.transparent,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: "bottom_navigator_bar_label_history".tr(),
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: "bottom_navigator_bar_label_settings".tr(),
          ),
        ],
      ),
      // floatingActionButton: Container(
      //   width: 64,
      //   height: 64,
      //
      //   decoration: BoxDecoration(
      //     color: Color(0xFF8687E7),
      //     borderRadius: BorderRadius.circular(32),
      //   ),
      //   child: IconButton(
      //     onPressed: () {
      //       Navigator.push(
      //         context,
      //         MaterialPageRoute(builder: (context) => ReviewScreen()),
      //       );
      //     },
      //     icon: Icon(Icons.bar_chart, size: 32, color: Colors.white),
      //   ),
      // ),
      // floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }
}
