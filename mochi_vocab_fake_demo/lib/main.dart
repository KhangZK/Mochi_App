import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mochi_vocab_fake_demo/screens/intro/intro_screen.dart';
import 'package:mochi_vocab_fake_demo/screens/main/main_screen.dart';
import 'package:mochi_vocab_fake_demo/screens/setting/setting_screen.dart';
import 'package:mochi_vocab_fake_demo/services/service_notification.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {

  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  // Yêu cầu quyền thông báo khi khởi động
  if (await Permission.notification.isDenied) {
    await Permission.notification.request();
  }

  // Khởi tạo NotificationService
  final notificationService = NotificationService();
  await notificationService.initialize();

  runApp(EasyLocalization(supportedLocales: [Locale('en'), Locale('vi')],
  path: 'assets/translations',
  fallbackLocale: const Locale('vi'),
  child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mochi App',
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: IntroScreen(),
    );
  }
}

