// File: lib/core/utils/app_utils.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class AppUtils {
  static Future<void> launchURL(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      // يمكنك عرض رسالة خطأ للمستخدم هنا
      debugPrint('Could not launch $urlString');
      // For example:
      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(content: Text('تعذر فتح الرابط.')),
      // );
    }
  }

  static void copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    // يمكنك إضافة SnackBar هنا إذا أردت إظهار رسالة للمستخدم
  }
}
