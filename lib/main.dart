import 'package:flutter/material.dart';
import 'package:orca/presentation/providers/app_provider.dart';
import 'package:orca/presentation/providers/property_provider.dart';
import 'package:orca/presentation/screens/home_screen.dart';
import 'package:orca/presentation/screens/splash_screen.dart';
import 'package:orca/presentation/screens/login_screen.dart'; // استيراد شاشة تسجيل الدخول
import 'package:orca/presentation/screens/signup_screen.dart'; // استيراد شاشة إنشاء الحساب
import 'package:provider/provider.dart';

import 'core/constants/app_colors.dart'; // لتحديد الألوان

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppProvider()),
        ChangeNotifierProvider(create: (_) => PropertyProvider()), // تأكد من تهيئة PropertyProvider هنا
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GO - GRAND ORCA',
      debugShowCheckedModeBanner: false, // لإزالة لافتة "Debug"
      theme: ThemeData(
        primaryColor: AppColors.primary,
        // تحديد الخط الافتراضي للتطبيق (Tajawal)
        fontFamily: 'Tajawal',
        scaffoldBackgroundColor: AppColors.secondary, // خلفية عامة للتطبيق
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.text,
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: AppColors.text),
          bodyMedium: TextStyle(color: AppColors.text),
          // يمكنك تحديد المزيد من أنماط النصوص هنا
        ),
        // يمكنك تخصيص الألوان الأخرى هنا
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          secondary: AppColors.secondary,
          tertiary: AppColors.accent,
          background: AppColors.secondary,
          onBackground: AppColors.text,
        ).copyWith(background: AppColors.secondary),
      ),
      // للتأكد من أن التطبيق يدعم اللغة العربية بشكل كامل (RTL)
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl, // تحديد اتجاه النص من اليمين لليسار
          child: child!,
        );
      },
      // تحديد المسارات (Routes) للتطبيق
      initialRoute: '/', // الشاشة الأولية ستكون SplashScreen
      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(),
        '/home': (context) => const HomeScreen(), // مسار الشاشة الرئيسية بعد تسجيل الدخول
      },
    );
  }

}


