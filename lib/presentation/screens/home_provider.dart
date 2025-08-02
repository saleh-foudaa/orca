import 'package:flutter/foundation.dart'; // for ChangeNotifier

import 'package:orca/data/models/property.dart'; // تأكد من المسار الصحيح لملف Property



class PropertyProvider with ChangeNotifier {
  // بيانات العقارات الوهمية (يمكن استبدالها ببيانات حقيقية من API لاحقًا)


  List<Property> _filteredProperties = [];
  String _currentCityFilter = 'all'; // 'all' or specific city name
  String _currentTypeFilter = 'all'; // 'all' or 'apartment', 'villa', etc.
  String _searchQuery = '';

  PropertyProvider() {
    _filteredProperties = List.from(properties); // تهيئة القائمة المفلترة بالجميع
  }

  List<Property> get properties => _filteredProperties;
  String get currentCityFilter => _currentCityFilter;
  String get currentTypeFilter => _currentTypeFilter;
  String get searchQuery => _searchQuery;

  // void toggleFavorite(int propertyId) {
  //   final index = properties.indexWhere((p) => p.id == propertyId);
  //   if (index != -1) {
  //     properties[index].isFav = !properties[index].isFav;
  //     // لا تنس تحديث العقار في القائمة المفلترة أيضًا إذا كان موجودًا
  //     final filteredIndex = _filteredProperties.indexWhere((p) => p.id == propertyId);
  //     if (filteredIndex != -1) {
  //       _filteredProperties[filteredIndex].isFav = properties[index].isFav;
  //     }
  //     notifyListeners(); // إعلام المستمعين بالتغيير
  //   }
  // }

  void addProperty(Property newProperty) {
    properties.add(newProperty);
    _applyFilters(); // أعد تطبيق الفلاتر لعرض العقار الجديد إذا كان يطابق
    notifyListeners();
  }

  void updateSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
  }

  void updateFilters({String? city, String? type}) {
    if (city != null) {
      _currentCityFilter = city;
    }
    if (type != null) {
      _currentTypeFilter = type;
    }
    _applyFilters();
  }

  void _applyFilters() {
    List<Property> tempFiltered = List.from(properties);

    if (_currentCityFilter != 'all') {
      tempFiltered = tempFiltered.where((p) => p.city == _currentCityFilter).toList();
    }

    if (_currentTypeFilter != 'all') {
      tempFiltered = tempFiltered.where((p) => p.typeOfProcess == _currentTypeFilter).toList();
    }

    if (_searchQuery.isNotEmpty) {
      tempFiltered = tempFiltered.where((p) =>
      p.description.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.location.toLowerCase().contains(_searchQuery.toLowerCase())
      ).toList();
    }

    _filteredProperties = tempFiltered;
    notifyListeners();
  }

// يمكن إضافة المزيد من الوظائف هنا (مثال: جلب البيانات من API)
}