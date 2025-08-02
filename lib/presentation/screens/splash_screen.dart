import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import 'home_screen.dart'; // سيبها موجودة لو بتحتاجها في مكان تاني
import 'login_screen.dart'; // استيراد شاشة تسجيل الدخول

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToAuthScreen(); // تغيير اسم الدالة عشان تعبر عن الوظيفة الجديدة
  }

  _navigateToAuthScreen() async {
    await Future.delayed(const Duration(seconds: 3), () {}); // انتظار 3 ثوانٍ
    if (mounted) {
      // هنا سننتقل إلى شاشة تسجيل الدخول
      // تأكد أنك معرف '/login' في MaterialApp routes في ملف main.dart
      Navigator.pushReplacementNamed(
        context,
        '/login', // المسار المحدد لشاشة تسجيل الدخول
      );

      // لو كنت عايز تعمل منطق للتحقق إذا كان المستخدم مسجل دخول بالفعل
      // يمكنك إضافة كود هنا للتحقق من وجود توكن مثلاً
      // if (userIsLoggedIn) {
      //   Navigator.pushReplacementNamed(context, '/home');
      // } else {
      //   Navigator.pushReplacementNamed(context, '/login');
      // }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary, // خلفية شاشة البداية
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // يمكنك إضافة شعار شركتك هنا
            Image.asset(
              'assets/images/Rectangle 30.png', // تأكد من وجود شعار في هذا المسار
              width: 150,
              height: 150,
            ),
            const SizedBox(height: 20),
            const Text(
              'GRAND ORCA',
              style: TextStyle(
                color: AppColors.accent,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'المنصة العقارية الذكية',
              style: TextStyle(
                color: AppColors.lightText,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 50),
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.accent),
            ),
          ],
        ),
      ),
    );
  }
}




// import 'package:flutter/material.dart';
//
// import '../../core/constants/app_colors.dart';
// import 'home_screen.dart';
//
// class SplashScreen extends StatefulWidget {
//   const SplashScreen({super.key});
//
//   @override
//   State<SplashScreen> createState() => _SplashScreenState();
// }
//
// class _SplashScreenState extends State<SplashScreen> {
//   @override
//   void initState() {
//     super.initState();
//     _navigateToHome();
//   }
//
//   _navigateToHome() async {
//     await Future.delayed(const Duration(seconds: 3), () {}); // انتظار 3 ثوانٍ
//     if (mounted) {
//       Navigator.pushReplacement(
//         context,
//         MaterialPageRoute(builder: (context) => const HomeScreen()),
//       );
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.primary, // خلفية شاشة البداية
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             // يمكنك إضافة شعار شركتك هنا
//             Image.asset(
//               'assets/images/Rectangle 30.png', // تأكد من وجود شعار في هذا المسار
//               width: 150,
//               height: 150,
//             ),
//             const SizedBox(height: 20),
//             const Text(
//               'GRAND ORCA',
//               style: TextStyle(
//                 color: AppColors.accent,
//                 fontSize: 32,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             const SizedBox(height: 10),
//             const Text(
//               'المنصة العقارية الذكية',
//               style: TextStyle(
//                 color: AppColors.lightText,
//                 fontSize: 18,
//               ),
//             ),
//             const SizedBox(height: 50),
//             const CircularProgressIndicator(
//               valueColor: AlwaysStoppedAnimation<Color>(AppColors.accent),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
