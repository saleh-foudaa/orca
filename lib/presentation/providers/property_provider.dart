import 'package:flutter/material.dart'; // تم تغيير Cupertino.dart إلى Material.dart لاستخدام BuildContext و ScaffoldMessenger
import 'package:flutter/foundation.dart'; // مهم جداً لـ ChangeNotifier
import 'package:orca/data/models/property.dart';
import 'package:orca/services/api_service.dart';
import 'package:orca/presentation/providers/app_provider.dart'; // استيراد AppProvider
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart'; // لاستخدام Provider.of في fetchProperties

class PropertyProvider with ChangeNotifier {
  List<Property> _properties = []; // القائمة الأصلية غير المفلترة
  List<Property> _filteredProperties = []; // القائمة المفلترة التي يتم عرضها
  String _searchQuery = '';
  String _currentCityFilter = 'all';
  String _currentTypeFilter = 'all';
  String _currentOperationFilter = 'all';
  bool _isLoadingProperties = false; // حالة التحميل

  List<Property> get properties => _filteredProperties;
  String get currentCityFilter => _currentCityFilter;
  String get currentTypeFilter => _currentTypeFilter;
  String get currentOperationFilter => _currentOperationFilter;
  String get searchQuery => _searchQuery;
  bool get isLoadingProperties => _isLoadingProperties;

  // دالة لتعيين حالة التحميل وإبلاغ المستمعين
  void setIsLoading(bool value) {
    _isLoadingProperties = value;
    notifyListeners();
  }

  Future<void> fetchProperties(BuildContext context) async {
    setIsLoading(true); // ابدأ التحميل

    // الوصول لـ AppProvider بعد التأكد من وجود BuildContext
    final appProvider = Provider.of<AppProvider>(context, listen: false);

    // يمكنك إضافة منطق هنا للتحقق من التوكن إذا كان ضرورياً لجلب العقارات
    // على سبيل المثال، إذا كانت getAllProperties تتطلب توكن
    // if (appProvider.authToken == null) {
    //   print('Auth token is null. Cannot fetch properties.');
    //   setIsLoading(false);
    //   return;
    // }

    try {
      final result = await ApiService.getAllProperties();

      if (result['success']) {
        _properties = (result['data'] as List)
            .map((json) => Property.fromJson(json))
            .toList();
        _applyFilters(); // تطبيق الفلاتر بعد جلب البيانات
        print('Properties fetched successfully: ${_properties.length}');
      } else {
        print('Failed to fetch properties: ${result['message']}');
        // تحقق من mounted قبل عرض SnackBar
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar( // عرض رسالة خطأ للمستخدم
            SnackBar(content: Text(result['message'] ?? 'فشل جلب العقارات.'), backgroundColor: Colors.red),
          );
        }
      }
    } catch (e) {
      print('Error fetching properties: $e');
      // تحقق من mounted قبل عرض SnackBar
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar( // عرض رسالة خطأ للشبكة
          SnackBar(content: Text('خطأ في الشبكة أثناء جلب العقارات: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      setIsLoading(false); // إنهاء التحميل سواء نجح أو فشل
    }
  }

  void toggleFavorite(String propertyId) { // تم التأكد من أن propertyId من نوع String
    final index = _properties.indexWhere((p) => p.id == propertyId);
    if (index != -1) {
      _properties[index].isFav = !_properties[index].isFav;
      final filteredIndex = _filteredProperties.indexWhere((p) => p.id == propertyId);
      if (filteredIndex != -1) {
        _filteredProperties[filteredIndex].isFav = _properties[index].isFav;
      }
      notifyListeners(); // تحديث الـ UI
    }
  }

  //
  // void toggleFavorite(String propertyId) { // تم التأكد من أن propertyId من نوع String
  //
  // }


  Future<Map<String, dynamic>> addProperty({
    required BuildContext context,
    required Map<String, dynamic> propertyData,
    required List<XFile> photos,
  }) async {
    setIsLoading(true); // ابدأ التحميل
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    Map<String, dynamic> result;

    try {
      if (appProvider.isAdmin()) {
        result = await ApiService.addPropertyAdmin(propertyData: propertyData, photos: photos);
      } else if (appProvider.isEditor()) {
        result = await ApiService.addPropertyEditor(propertyData: propertyData, photos: photos);
      } else {
        return {'success': false, 'message': 'ليس لديك صلاحية لإضافة عقار.'};
      }

      if (result['success']) {
        await fetchProperties(context); // أعد جلب العقارات لتحديث القائمة
        return {'success': true, 'message': 'تم إضافة العقار بنجاح!'};
      } else {
        return {'success': false, 'message': result['message'] ?? 'فشل إضافة العقار.'};
      }
    } catch (e) {
      print('Error adding property: $e');
      return {'success': false, 'message': 'خطأ في الشبكة أثناء إضافة العقار: $e'};
    } finally {
      setIsLoading(false); // إنهاء التحميل
    }
  }

  // Future<Map<String, dynamic>> updateProperty(BuildContext context, String propertyId, Map<String, dynamic> data) async {
  Future<Map<String, dynamic>> updateProperty(BuildContext context, String propertyId, Map<String, dynamic> data) async {
    setIsLoading(true); // ابدأ التحميل
    try {
      // final result = await ApiService.updateProperty(propertyId, data);
      final result = await ApiService.updateProperty(data);
      if (result['success']) {
        await fetchProperties(context); // أعد جلب العقارات لتحديث القائمة
        return {'success': true, 'message': 'تم تحديث العقار بنجاح!'};
      } else {
        return {'success': false, 'message': result['message'] ?? 'فشل تحديث العقار.'};
      }
    } catch (e) {
      print('Error updating property: $e');
      return {'success': false, 'message': 'خطأ في الشبكة أثناء تحديث العقار: $e'};
    } finally {
      setIsLoading(false); // إنهاء التحميل
    }
  }
  Future<Map<String, dynamic>> deleteProperty(BuildContext context, String propertyId) async {
    setIsLoading(true);
    try {
      final result = await ApiService.deleteProperty(propertyId);

      if (result['success']) {
        // إزالة العقار من القوائم مباشرة بدون إعادة جلب كل البيانات
        _properties.removeWhere((property) => property.id == propertyId);
        _filteredProperties.removeWhere((property) => property.id == propertyId);
        notifyListeners(); // إشعار المستمعين بالتغيير

        return {'success': true, 'message': 'تم حذف العقار بنجاح!'};
      } else {
        return {'success': false, 'message': result['message'] ?? 'فشل حذف العقار.'};
      }
    } catch (e) {
      return {'success': false, 'message': 'خطأ في الشبكة أثناء حذف العقار: $e'};
    } finally {
      setIsLoading(false);
    }
  }
  //
  // Future<Map<String, dynamic>> deleteProperty(BuildContext context, String propertyId) async {
  //   setIsLoading(true); // ابدأ التحميل
  //   try {
  //     final result = await ApiService.deleteProperty(propertyId);
  //     if (result['success']) {
  //       await fetchProperties(context); // أعد جلب العقارات لتحديث القائمة
  //       return {'success': true, 'message': 'تم حذف العقار بنجاح!'};
  //     } else {
  //       return {'success': false, 'message': result['message'] ?? 'فشل حذف العقار.'};
  //     }
  //   } catch (e) {
  //     print('Error deleting property: $e');
  //     return {'success': false, 'message': 'خطأ في الشبكة أثناء حذف العقار: $e'};
  //   } finally {
  //     setIsLoading(false); // إنهاء التحميل
  //   }
  // }

  void updateSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
  }

  void updateFilters({String? city, String? type, String? operation}) {
    if (city != null) _currentCityFilter = city;
    if (type != null) _currentTypeFilter = type;
    if (operation != null) _currentOperationFilter = operation;
    _applyFilters();
  }

  void _applyFilters() {
    List<Property> tempFiltered = List.from(_properties); // نبدأ من القائمة الأصلية

    if (_currentCityFilter != 'all') {
      tempFiltered = tempFiltered.where((p) => p.city == _currentCityFilter).toList();
    }

    if (_currentTypeFilter != 'all') {
      tempFiltered = tempFiltered.where((p) => p.typeOfProcess == _currentTypeFilter).toList();
    }

    if (_currentOperationFilter != 'all') {
      tempFiltered = tempFiltered.where((p) => p.region == _currentOperationFilter).toList();
    }

    if (_searchQuery.isNotEmpty) {
      tempFiltered = tempFiltered.where((p) =>
      p.description.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.location.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.category.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.region.toLowerCase().contains(_searchQuery.toLowerCase()) // إضافة حقل region للبحث
      ).toList();
    }

    _filteredProperties = tempFiltered;
    notifyListeners(); // تحديث الـ UI
  }
}
