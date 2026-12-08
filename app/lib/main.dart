import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'controllers/auth_controller.dart';
import 'controllers/event_controller.dart';
import 'controllers/guest_book_controller.dart';
import 'controllers/guest_home_controller.dart';
import 'controllers/theme_controller.dart';
import 'constants/app_pages.dart';
import 'theme/app_theme.dart';

void main() {
  Get.put(ThemeController(), permanent: true);
  Get.put(AuthController(), permanent: true);
  Get.put(GuestBookController(), permanent: true);
  Get.put(EventController(), permanent: true);
  Get.put(GuestHomeController(), permanent: true);
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  MyApp({super.key});
  final themeController = Get.find<ThemeController>();
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Mehfil',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeController.themeMode,
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,
    );
  }
}
