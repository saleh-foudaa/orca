import 'package:flutter/material.dart';
import 'package:orca/services/api_service.dart'; // تأكد من المسار الصحيح
// لا نحتاج لاستيراد LoginScreen هنا بشكل مباشر إذا كنا نستخدم المسارات (routes)

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _mobileNumberController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _passwordConfirmController = TextEditingController();
  String? _selectedAccountType;
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  final List<String> _accountTypes = [
    'مسؤول النظام',
    'محرر',
    'عميل',
  ];

  Future<void> _signup() async {
    // إخفاء أي رسائل سابقة
    setState(() {
      _errorMessage = null;
      _successMessage = null;
    });

    if (_passwordController.text != _passwordConfirmController.text) {
      setState(() {
        _errorMessage = 'كلمة المرور وتأكيد كلمة المرور غير متطابقين.';
      });
      return;
    }
    if (_selectedAccountType == null || _selectedAccountType!.isEmpty) {
      setState(() {
        _errorMessage = 'يرجى اختيار نوع الحساب.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final result = await ApiService.signup(
      fullName: _fullNameController.text,
      email: _emailController.text,
      mobileNumber: _mobileNumberController.text,
      password: _passwordController.text,
      passwordConfirm: _passwordConfirmController.text,
      accountType: _selectedAccountType!,
    );

    setState(() {
      _isLoading = false;
    });

    // هنا التعديل الأساسي: فحص استجابة الـ API بشكل أدق
    // الـ API بتاعك بيرجع 'success': true حتى لو الـ statusCode مش 200/201
    // وده اللي بيخلينا نعتمد على الـ 'success' field في الـ result
    if (result['success']) {
      // تخصيص رسالة النجاح لتشمل نوع الحساب
      setState(() {
        _successMessage = 'تم إنشاء الحساب بنجاح كـ ${_selectedAccountType!}! سيتم نقلك لصفحة تسجيل الدخول.';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_successMessage!), backgroundColor: Colors.green),
      );
      print('Signup Success: ${result['data']}');

      // الانتظار قليلاً ثم الانتقال إلى شاشة تسجيل الدخول
      Future.delayed(const Duration(seconds: 3), () { // زيادة مدة الانتظار لـ 3 ثواني
        if (mounted) {
          // استخدام pushReplacementNamed للانتقال بشكل نظيف إلى شاشة تسجيل الدخول
          Navigator.of(context).pushReplacementNamed('/login');
        }
      });
    } else {
      // عرض رسالة الخطأ من الـ API أو رسالة افتراضية
      String apiMessage = result['message'] ?? 'حدث خطأ غير متوقع أثناء إنشاء الحساب.';

      if (apiMessage.contains('Something went wrong!!')) {
        apiMessage = 'حدث خطأ أثناء إنشاء الحساب. يرجى التأكد من البيانات والمحاولة مرة أخرى.';
      } else if (apiMessage.contains('E11000 duplicate key error') || apiMessage.contains('المستخدم موجود بالفعل')) {
        // تم إضافة شرط جديد للتعامل مع رسالة "المستخدم موجود بالفعل"
        apiMessage = 'هذا البريد الإلكتروني أو رقم الهاتف مسجل بالفعل. يرجى تسجيل الدخول أو استخدام بيانات أخرى.';
      }
      // يمكنك إضافة المزيد من الـ conditions هنا للتعامل مع رسائل خطأ محددة من الـ API

      setState(() {
        _errorMessage = apiMessage;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_errorMessage!), backgroundColor: Colors.red),
      );
      print('Signup Failed: $_errorMessage');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A202C), // Dark blue background
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Container(
            padding: const EdgeInsets.all(40.0),
            decoration: BoxDecoration(
              color: const Color(0xFF1A202C),
              borderRadius: BorderRadius.circular(24.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 25,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            constraints: const BoxConstraints(maxWidth: 450),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.grey),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'إنشاء حساب',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 40),
                _buildInputField(
                  controller: _fullNameController,
                  labelText: 'الاسم الكامل',
                  hintText: 'أدخل اسمك الكامل',
                  icon: Icons.person,
                ),
                const SizedBox(height: 20),
                _buildInputField(
                  controller: _emailController,
                  labelText: 'البريد الإلكتروني',
                  hintText: 'أدخل بريدك الإلكتروني',
                  icon: Icons.email,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 20),
                _buildInputField(
                  controller: _mobileNumberController,
                  labelText: 'رقم الهاتف',
                  hintText: 'أدخل رقم هاتفك',
                  icon: Icons.phone,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 20),
                _buildInputField(
                  controller: _passwordController,
                  labelText: 'كلمة المرور',
                  hintText: 'إنشاء كلمة مرور',
                  icon: Icons.lock,
                  obscureText: true,
                ),
                const SizedBox(height: 20),
                _buildInputField(
                  controller: _passwordConfirmController,
                  labelText: 'تأكيد كلمة المرور',
                  hintText: 'تأكيد كلمة المرور',
                  icon: Icons.lock_reset,
                  obscureText: true,
                ),
                const SizedBox(height: 20),
                _buildAccountTypeDropdown(),
                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: _isLoading ? null : _signup,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF38B2AC), // Teal
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    shadowColor: const Color(0xFF38B2AC).withOpacity(0.4),
                    elevation: 10,
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                    'إنشاء حساب',
                    style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
                if (_errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 16.0),
                    child: Text(
                      _errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red, fontSize: 14),
                    ),
                  ),
                // رسالة النجاح ستظهر الآن فقط في SnackBar، وليست كنص ثابت هنا
                const SizedBox(height: 40),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(); // Go back to login screen
                  },
                  child: const Text(
                    'لديك حساب بالفعل؟ تسجيل الدخول',
                    style: TextStyle(color: Color(0xFF4FD1C5)), // Teal color
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String labelText,
    required String hintText,
    required IconData icon,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          labelText,
          style: const TextStyle(color: Colors.grey, fontSize: 14, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: const TextStyle(color: Color(0xFFA0AEC0)), // Lighter placeholder
            fillColor: const Color(0xFF2D3748), // Darker input background
            filled: true,
            prefixIcon: Icon(icon, color: Colors.grey),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.0),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.0),
              borderSide: const BorderSide(color: Color(0xFF4A5568), width: 1.0), // Slightly lighter border
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.0),
              borderSide: const BorderSide(color: Color(0xFF38B2AC), width: 2.0), // Teal border on focus
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
          ),
        ),
      ],
    );
  }

  Widget _buildAccountTypeDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'نوع الحساب',
          style: TextStyle(color: Colors.grey, fontSize: 14, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          decoration: BoxDecoration(
            color: const Color(0xFF2D3748), // Darker input background
            borderRadius: BorderRadius.circular(12.0),
            border: Border.all(color: const Color(0xFF4A5568), width: 1.0),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedAccountType,
              hint: const Text(
                'اختر نوع الحساب',
                style: TextStyle(color: Color(0xFFA0AEC0)),
              ),
              icon: const Icon(Icons.arrow_drop_down, color: Colors.grey),
              isExpanded: true,
              dropdownColor: const Color(0xFF2D3748), // Dropdown menu background
              style: const TextStyle(color: Colors.white, fontSize: 16),
              onChanged: (String? newValue) {
                setState(() {
                  _selectedAccountType = newValue;
                });
              },
              items: _accountTypes.map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }
}
