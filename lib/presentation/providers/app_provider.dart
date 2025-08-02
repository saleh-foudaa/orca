import 'package:flutter/material.dart';
import 'package:orca/data/models/user.dart'; // تأكد من استيراد موديل المستخدم

class AppProvider extends ChangeNotifier {
  String? _currentAccountType; // 'admin', 'editor', 'client'
  String? _selectedCity;
  String? _authToken; // إضافة التوكن كجزء من حالة الـ Provider

  String? get currentAccountType => _currentAccountType;
  String? get selectedCity => _selectedCity;
  String? get authToken => _authToken; // Getter للتوكن

  // دالة موحدة لتحديث كل بيانات المستخدم بعد تسجيل الدخول
  void setUserData(User user, String token) {
    _currentAccountType = user.accountType;
    _authToken = token;
    notifyListeners(); // إبلاغ المستمعين بالتغيير
  }

  void setAccountType(String? type) {
    _currentAccountType = type;
    notifyListeners();
  }

  void setSelectedCity(String? city) {
    _selectedCity = city;
    notifyListeners();
  }

  bool isAdmin() => _currentAccountType == 'مسؤول النظام'; // استخدام النص العربي الدقيق
  bool isEditor() => _currentAccountType == 'محرر'; // استخدام النص العربي الدقيق

  bool canAddProperty() => isAdmin() || isEditor();
  bool canViewSensitiveInfo() => isAdmin();
}


