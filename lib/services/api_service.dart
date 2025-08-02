import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart'; // لإرسال الصور كـ MultipartFile
import 'package:image_picker/image_picker.dart'; // لاستخدام XFile
import 'package:orca/data/models/user.dart'; // استيراد موديل المستخدم

class ApiService {
  static const String _baseUrl = 'https://orca-psi.vercel.app/api/v1'; // تعديل الـ Base URL
  static String? _authToken; // متغير لتخزين التوكن

  // ✅ Getter علني للتوكن
  static String? get authToken => _authToken;

  // دالة لتعيين التوكن
  static void setAuthToken(String? token) {
    _authToken = token;
  }

  // دالة للحصول على الـ headers مع التوكن
  static Map<String, String> _getHeaders({bool isMultipart = false}) {
    final Map<String, String> headers = {};
    if (!isMultipart) {
      headers['Content-Type'] = 'application/json';
    }
    if (_authToken != null) {
      headers['Authorization'] = 'Bearer $_authToken';
    }
    return headers;
  }

  // ---------------------------------------------------------------------------
  // APIs الخاصة بالمستخدمين (User APIs)
  // ---------------------------------------------------------------------------

  static Future<Map<String, dynamic>> login(String email, String password) async {
    final url = Uri.parse('$_baseUrl/users/login'); // المسار الصحيح للـ API
    try {
      final response = await http.post(
        url,
        headers: _getHeaders(), // استخدام دالة _getHeaders
        body: json.encode({
          'email': email,
          'password': password,
        }),
      );

      print('Login API Status Code: ${response.statusCode}');
      print('Login API Response Body: ${response.body}');

      if (response.statusCode == 200) {
        if (response.body.isNotEmpty) {
          final responseData = json.decode(response.body);
          if (responseData['status'] == 'success') {
            return {'success': true, 'data': responseData};
          } else {
            return {'success': false, 'message': responseData['message'] ?? 'فشل تسجيل الدخول'};
          }
        } else {
          return {'success': false, 'message': 'استجابة فارغة من الخادم.'};
        }
      } else if (response.statusCode == 429) {
        return {'success': false, 'message': 'عدد كبير جداً من الطلبات. الرجاء المحاولة لاحقاً.'};
      } else {
        if (response.body.isNotEmpty) {
          try {
            final responseData = json.decode(response.body);
            return {'success': false, 'message': responseData['message'] ?? 'فشل تسجيل الدخول مع رمز الحالة: ${response.statusCode}'};
          } catch (e) {
            return {'success': false, 'message': 'فشل تسجيل الدخول. خطأ في الخادم أو استجابة غير متوقعة.'};
          }
        } else {
          return {'success': false, 'message': 'فشل تسجيل الدخول: خطأ في الخادم ${response.statusCode}'};
        }
      }
    } catch (e) {
      return {'success': false, 'message': 'خطأ في الشبكة: $e'};
    }
  }

  static Future<Map<String, dynamic>> signup({
    required String fullName,
    required String email,
    required String mobileNumber,
    required String password,
    required String passwordConfirm,
    required String accountType,
  }) async {
    final url = Uri.parse('$_baseUrl/users/signup'); // المسار الصحيح للـ API
    try {
      final response = await http.post(
        url,
        headers: _getHeaders(), // استخدام دالة _getHeaders
        body: json.encode({
          'fullName': fullName,
          'email': email,
          'mobileNumber': mobileNumber,
          'password': password,
          'passwordConfirm': passwordConfirm,
          'accountType': accountType,
        }),
      );

      print('Signup API Status Code: ${response.statusCode}');
      print('Signup API Response Body: ${response.body}');

      if (response.body.isNotEmpty) {
        final responseData = json.decode(response.body);
        if (responseData['status'] == 'success') {
          return {'success': true, 'data': responseData};
        } else {
          return {'success': false, 'message': responseData['message'] ?? 'فشل إنشاء الحساب'};
        }
      } else {
        return {'success': false, 'message': 'استجابة فارغة من الخادم عند التسجيل.'};
      }
    } catch (e) {
      return {'success': false, 'message': 'خطأ في الشبكة: $e'};
    }
  }

  static Future<Map<String, dynamic>> getAllClients() async {
    final url = Uri.parse('$_baseUrl/users/getAllClients'); // تم التعديل ليتوافق مع وثائق Postman
    try {
      final response = await http.get(url, headers: _getHeaders());
      if (response.statusCode == 200 && response.body.isNotEmpty) {
        final responseData = json.decode(response.body);
        if (responseData['status'] == 'success') {
          return {'success': true, 'data': responseData['clients']}; // تم التعديل لاستخراج من 'clients'
        } else {
          return {'success': false, 'message': responseData['message'] ?? 'فشل جلب العملاء'};
        }
      } else {
        return {'success': false, 'message': 'فشل جلب العملاء: استجابة فارغة أو خطأ في الخادم ${response.statusCode}'};
      }
    } catch (e) {
      return {'success': false, 'message': 'خطأ في الشبكة: $e'};
    }
  }

  static Future<Map<String, dynamic>> getAllEditors() async {
    final url = Uri.parse('$_baseUrl/users/getAllEditors'); // تم التعديل ليتوافق مع وثائق Postman
    try {
      final response = await http.get(url, headers: _getHeaders());
      if (response.statusCode == 200 && response.body.isNotEmpty) {
        final responseData = json.decode(response.body);
        if (responseData['status'] == 'success') {
          return {'success': true, 'data': responseData['editors']}; // تم التعديل لاستخراج من 'editors'
        } else {
          return {'success': false, 'message': responseData['message'] ?? 'فشل جلب المحررين'};
        }
      } else {
        return {'success': false, 'message': 'فشل جلب المحررين: استجابة فارغة أو خطأ في الخادم ${response.statusCode}'};
      }
    } catch (e) {
      return {'success': false, 'message': 'خطأ في الشبكة: $e'};
    }
  }

  static Future<Map<String, dynamic>> getAllSuspendedAdmins() async {
    final url = Uri.parse('$_baseUrl/users/getAllSuspendedAdmins'); // تم التعديل ليتوافق مع وثائق Postman
    try {
      final response = await http.get(url, headers: _getHeaders());
      if (response.statusCode == 200 && response.body.isNotEmpty) {
        final responseData = json.decode(response.body);
        if (responseData['status'] == 'success') {
          return {'success': true, 'data': responseData['admins']}; // تم التعديل لاستخراج من 'admins'
        } else {
          return {'success': false, 'message': responseData['message'] ?? 'فشل جلب المسؤولين المعلقين'};
        }
      } else {
        return {'success': false, 'message': 'فشل جلب المسؤولين المعلقين: استجابة فارغة أو خطأ في الخادم ${response.statusCode}'};
      }
    } catch (e) {
      return {'success': false, 'message': 'خطأ في الشبكة: $e'};
    }
  }

  static Future<Map<String, dynamic>> respondOfRequests(String userId, String status) async {
    final url = Uri.parse('$_baseUrl/users/respondOfRequests/$userId');
    try {
      final response = await http.patch(
        url,
        headers: _getHeaders(),
        body: json.encode({'status': status}),
      );
      if (response.body.isNotEmpty) {
        final responseData = json.decode(response.body);
        if (response.statusCode == 200 && responseData['status'] == 'success') {
          return {'success': true, 'message': responseData['message'] ?? 'تم تحديث الطلب بنجاح'};
        } else {
          return {'success': false, 'message': responseData['message'] ?? 'فشل تحديث الطلب'};
        }
      } else {
        return {'success': false, 'message': 'استجابة فارغة من الخادم عند تحديث الطلب.'};
      }
    } catch (e) {
      return {'success': false, 'message': 'خطأ في الشبكة: $e'};
    }
  }

  static Future<Map<String, dynamic>> getTotalNumbers() async {
    final url = Uri.parse('$_baseUrl/users/totalNum');
    try {
      final response = await http.get(url, headers: _getHeaders());
      if (response.statusCode == 200 && response.body.isNotEmpty) {
        final responseData = json.decode(response.body);
        if (responseData['status'] == 'success') {
          // Attempt to get data from 'data' field first, then directly from responseData
          if (responseData['data'] is Map<String, dynamic>) {
            return {'success': true, 'data': responseData['data']};
          } else if (responseData is Map<String, dynamic>) {
            // If 'data' field is not a map, check if responseData itself contains the numbers
            // This assumes totalUsers and totalProperties might be directly in the root of the response.
            // Adjust these keys based on your actual API response if different.
            final Map<String, dynamic> totalNumbers = {
              'totalUsers': responseData['totalUsers'],
              'totalProperties': responseData['totalProperties'],
            };
            // Filter out null values if keys don't exist
            totalNumbers.removeWhere((key, value) => value == null);
            if (totalNumbers.isNotEmpty) {
              return {'success': true, 'data': totalNumbers};
            }
          }
          return {'success': false, 'message': 'استجابة بيانات الأرقام الإجمالية غير صالحة: لا يمكن تحليل البيانات المتوقعة.'};
        } else {
          return {'success': false, 'message': responseData['message'] ?? 'فشل جلب الأرقام الإجمالية'};
        }
      } else {
        return {'success': false, 'message': 'فشل جلب الأرقام الإجمالية: استجابة فارغة أو خطأ في الخادم ${response.statusCode}'};
      }
    } catch (e) {
      return {'success': false, 'message': 'خطأ في الشبكة: $e'};
    }
  }

  // ---------------------------------------------------------------------------
  // APIs الخاصة بالعقارات (Property APIs)
  // ---------------------------------------------------------------------------

  static Future<Map<String, dynamic>> getAllProperties() async {
    final url = Uri.parse('$_baseUrl/properties/getAllProperties'); // تم التعديل ليتوافق مع وثائق Postman
    try {
      final response = await http.get(url, headers: _getHeaders());
      print('Get All Properties API Status Code: ${response.statusCode}');
      print('Get All Properties API Response Body: ${response.body}');

      if (response.statusCode == 200) {
        if (response.body.isNotEmpty) {
          final responseData = json.decode(response.body);
          if (responseData['status'] == 'success') {
            return {'success': true, 'data': responseData['data']};
          } else {
            return {'success': false, 'message': responseData['message'] ?? 'فشل جلب العقارات'};
          }
        } else {
          return {'success': false, 'message': 'استجابة فارغة من الخادم عند جلب العقارات.'};
        }
      } else {
        return {'success': false, 'message': 'فشل جلب العقارات: خطأ في الخادم ${response.statusCode}'};
      }
    } catch (e) {
      return {'success': false, 'message': 'خطأ في الشبكة: $e'};
    }
  }

  static Future<Map<String, dynamic>> addPropertyAdmin({
    required Map<String, dynamic> propertyData,
    required List<XFile> photos,
  }) async {
    // final url = Uri.parse('$_baseUrl/properties/addPropertyFromAdmin');
    final url = Uri.parse('$_baseUrl/properties/AddProperty');
    // تم التعديل ليتوافق مع وثائق Postman
    return _sendPropertyData(url, propertyData, photos);
  }

  static Future<Map<String, dynamic>> addPropertyEditor({
    required Map<String, dynamic> propertyData,
    required List<XFile> photos,
  }) async {
    // final url = Uri.parse('$_baseUrl/properties/addPropertyFromEditor'); // تم التعديل ليتوافق مع وثائق Postman
    final url = Uri.parse('$_baseUrl/properties/AddProperty'); // تم التعديل ليتوافق مع وثائق Postman
    return _sendPropertyData(url, propertyData, photos);
  }

  static Future<Map<String, dynamic>> _sendPropertyData(
      Uri url, Map<String, dynamic> propertyData, List<XFile> photos) async {
    try {
      final request = http.MultipartRequest('POST', url);
      request.headers.addAll(_getHeaders(isMultipart: true));

      // إضافة الحقول النصية
      propertyData.forEach((key, value) {
        request.fields[key] = value.toString();
      });

      // إضافة الصور
      for (var photo in photos) {
        request.files.add(await http.MultipartFile.fromPath(
          'photos', // اسم الحقل الذي يتوقعه الـ API للصور
          photo.path,
          contentType: MediaType('image', 'jpeg'), // أو 'png' حسب نوع الصورة
        ));
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print('Add/Update Property API Status Code: ${response.statusCode}');
      print('Add/Update Property API Response Body: ${response.body}');

      if (response.statusCode == 201) { // 201 Created هو الرمز الشائع للإضافة الناجحة
        if (response.body.isNotEmpty) {
          final responseData = json.decode(response.body);
          if (responseData['status'] == 'success') {
            return {'success': true, 'message': responseData['message'] ?? 'تم إضافة/تحديث العقار بنجاح'};
          } else {
            return {'success': false, 'message': responseData['message'] ?? 'فشل إضافة/تحديث العقار'};
          }
        } else {
          return {'success': false, 'message': 'استجابة فارغة من الخادم عند إضافة/تحديث العقار.'};
        }
      } else {
        if (response.body.isNotEmpty) {
          try {
            final responseData = json.decode(response.body);
            return {'success': false, 'message': responseData['message'] ?? 'فشل إضافة/تحديث العقار مع رمز الحالة: ${response.statusCode}'};
          } catch (e) {
            return {'success': false, 'message': 'فشل إضافة/تحديث العقار. خطأ في الخادم أو استجابة غير متوقعة.'};
          }
        } else {
          return {'success': false, 'message': 'فشل إضافة/تحديث العقار: خطأ في الخادم ${response.statusCode}'};
        }
      }
    } catch (e) {
      return {'success': false, 'message': 'خطأ في الشبكة: $e'};
    }
  }

  static Future<Map<String, dynamic>> updateProperty( Map<String, dynamic> data) async {
    // static Future<Map<String, dynamic>> updateProperty(String propertyId, Map<String, dynamic> data) async {
    final url = Uri.parse('$_baseUrl/properties/updateProperty/');
    // final url = Uri.parse('$_baseUrl/properties/updateProperty/$propertyId');
    try {
      final response = await http.patch(
        url,
        headers: _getHeaders(),
        body: json.encode(data),
      );
      print('Update Property API Status Code: ${response.statusCode}');
      print('Update Property API Response Body: ${response.body}');

      if (response.statusCode == 200) {
        if (response.body.isNotEmpty) {
          final responseData = json.decode(response.body);
          if (responseData['status'] == 'success') {
            return {'success': true, 'message': responseData['message'] ?? 'تم تحديث العقار بنجاح'};
          } else {
            return {'success': false, 'message': responseData['message'] ?? 'فشل تحديث العقار'};
          }
        } else {
          return {'success': false, 'message': 'استجابة فارغة من الخادم عند تحديث العقار.'};
        }
      } else {
        if (response.body.isNotEmpty) {
          try {
            final responseData = json.decode(response.body);
            return {'success': false, 'message': responseData['message'] ?? 'فشل تحديث العقار مع رمز الحالة: ${response.statusCode}'};
          } catch (e) {
            return {'success': false, 'message': 'فشل تحديث العقار. خطأ في الخادم أو استجابة غير متوقعة.'};
          }
        } else {
          return {'success': false, 'message': 'فشل تحديث العقار: خطأ في الخادم ${response.statusCode}'};
        }
      }
    } catch (e) {
      return {'success': false, 'message': 'خطأ في الشبكة: $e'};
    }
  }
  static Future<Map<String, dynamic>> deleteProperty(String propertyId) async {
    final url = Uri.parse('$_baseUrl/properties/deleteProperty/$propertyId');
    try {
      final response = await http.delete(url, headers: _getHeaders());

      print('Delete API Response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 204) {
        return {'success': true, 'message': 'تم الحذف بنجاح'};
      } else if (response.body.isNotEmpty) {
        final responseData = json.decode(response.body);
        return {
          'success': responseData['status'] == 'success',
          'message': responseData['message'] ?? 'فشل الحذف'
        };
      }
      return {'success': false, 'message': 'فشل الحذف: ${response.statusCode}'};
    } catch (e) {
      print('Delete Property Error: $e');
      return {'success': false, 'message': 'خطأ في الشبكة: $e'};
    }
  }

//   static Future<Map<String, dynamic>> deleteProperty(String propertyId) async {
//     // تم تغيير المسار بناءً على الخطأ 404 السابق، والآن يتم إعادته إلى النمط الافتراضي
//     final url = Uri.parse('$_baseUrl/properties/deleteProperty/$propertyId'); // تم التغيير إلى هذا المسار
//     try {
//       final response = await http.delete(url, headers: _getHeaders());
//       print('Delete Property API Status Code: ${response.statusCode}');
//       print('Delete Property API Response Body: ${response.body}');
//
//       if (response.statusCode == 204 || (response.statusCode == 200 && response.body.isNotEmpty && json.decode(response.body)['status'] == 'success')) {
//         return {'success': true, 'message': 'تم حذف العقار بنجاح'};
//       } else if (response.body.isNotEmpty) {
//         final responseData = json.decode(response.body);
//         return {'success': false, 'message': responseData['message'] ?? 'فشل حذف العقار'};
//       } else {
//         return {'success': false, 'message': 'استجابة فارغة من الخادم عند حذف العقار أو خطأ في الخادم ${response.statusCode}.'};
//       }
//     } catch (e) {
//       return {'success': false, 'message': 'خطأ في الشبكة: $e'};
//     }
//   }
}
