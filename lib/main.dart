import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:zakkiyah_admin_app/Routes/routes.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, __) {
        return GetMaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Zakkiyah Admin',
          initialRoute: AppRoutes.login,
          getPages: AppRoutes.pages,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF66D5FD),
              primary: const Color(0xFF66D5FD),
            ),
            scaffoldBackgroundColor: Colors.white,
            useMaterial3: true,
          ),
        );
      },
    );
  }
}
