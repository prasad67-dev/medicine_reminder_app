import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:medicine_app/controller/notifiction.dart';
import 'package:medicine_app/view/add-medicine.dart';
import 'package:medicine_app/view/homescreen.dart';
import 'package:medicine_app/view/test.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzData;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize timezone
  tzData.initializeTimeZones();
  tz.setLocalLocation(tz.getLocation('Asia/Kolkata')); // Set your timezone
  
  print("🌍 Timezone set to: ${tz.local.name}");
  print("⏰ Current time: ${tz.TZDateTime.now(tz.local)}");
  
  // Initialize notifications
  await NotificationService.init();
  
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      child: GetMaterialApp(
        debugShowCheckedModeBanner: false,
        home:HomeScreen(),
      ),
    );
  }
}