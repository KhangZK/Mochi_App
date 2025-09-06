import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../services/service_notification.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  bool _enableNotifications = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 9, minute: 0);
  String _selectedLanguage = 'vi';
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  @override
  void initState() {
    super.initState();

    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _enableNotifications = prefs.getBool('enableNotifications') ?? false;
      _selectedLanguage = prefs.getString('language') ?? 'en';
      final savedHour = prefs.getInt('reminderHour') ?? 9;
      final savedMinute = prefs.getInt('reminderMinute') ?? 0;
      _reminderTime = TimeOfDay(hour: savedHour, minute: savedMinute);
    });

    if (_selectedLanguage == 'en') {
      await context.setLocale(const Locale('en'));
    } else {
      await context.setLocale(const Locale('vi'));
    }
  }

  Future<void> _saveSettings() async {

    // Kiểm tra quyền thông báo
    if (_enableNotifications && await Permission.notification.isDenied) {
      final status = await Permission.notification.request();
      if (status.isDenied) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('notification_permission_denied'.tr())),
        );
        setState(() {
          _enableNotifications = false;
        });
        return;
      }
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('enableNotifications', _enableNotifications);
    await prefs.setString('language', _selectedLanguage);
    await prefs.setInt('reminderHour', _reminderTime.hour);
    await prefs.setInt('reminderMinute', _reminderTime.minute);

    if (_enableNotifications) {
      await NotificationService().scheduleNotification(_reminderTime);
    } else {
      await NotificationService().cancelAllNotifications();
    }

    context.setLocale(Locale(_selectedLanguage));


    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('settings_saved'.tr())));
    print('Saved settings: notifications=$_enableNotifications, time=${_reminderTime.format(context)}');

    setState(() {

    });
  }


  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _reminderTime) {
      setState(() {
        _reminderTime = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('title_setting_screen').tr(),
        backgroundColor: Colors.green[600],
        centerTitle: true,
      ),
      body: SafeArea(child: buildBody()),
    );
  }

  Widget buildBody() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 10).copyWith(top: 20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildNotification(),
          const SizedBox(height: 20),
          _buildChangeLanguage(),
          const SizedBox(height: 20),
          _buildButtonSave(),
        ],
      ),
    );
  }

  Widget _buildNotification() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Thông báo học từ vựng.",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        SwitchListTile(
          title: Text('enable_notifications'.tr()),
          value: _enableNotifications,
          onChanged: (value) {
            setState(() {
              _enableNotifications = !_enableNotifications;
            });
          },
        ),
        if (_enableNotifications == true)
          ListTile(
            title: Text('reminder_time'.tr()),
            subtitle: Text(
              _reminderTime.format(context),
              style: const TextStyle(fontSize: 16),
            ),
            trailing: const Icon(Icons.access_time),
            onTap: _selectTime,
          ),
      ],
    );
  }

  Widget _buildChangeLanguage() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'language'.tr(),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        ListTile(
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

                setState(() {
                  _selectedLanguage = value;
                });
                // context.setLocale(Locale(value));
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildButtonSave() {
    return Center(
      child: ElevatedButton(
        onPressed: _saveSettings,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green[600],
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
        child: Text(
          'save_button'.tr(),
          style: TextStyle(fontSize: 16, color: Colors.black),
        ),
      ),
    );
  }
}
