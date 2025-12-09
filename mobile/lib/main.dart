import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app/routes/app_pages.dart';
import 'app/data/services/auth_service.dart';

void main() {
  setupDependencies();
  runApp(const MyApp());
}

void setupDependencies() {
  if (!Get.isRegistered<AuthService>()) {
    Get.put(AuthService());
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: "MakeMyLeague",
      initialRoute: AppPages.INITIAL,
      getPages: AppPages.routes,
      debugShowCheckedModeBanner: false,
    );
  }
}
