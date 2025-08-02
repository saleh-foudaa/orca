import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart'; // لاستخدام ImagePicker

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_icons.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/app_utils.dart';
import '../../data/models/property.dart';
import '../../data/models/user.dart'; // استيراد موديل المستخدم
import '../../services/api_service.dart'; // استيراد الـ ApiService
import '../providers/app_provider.dart';
import '../providers/property_provider.dart';
import '../widgets/custom_modal.dart';
import '../widgets/property_card.dart';
import '../widgets/city_selection_modal.dart'; // استيراد CitySelectionModal
import 'property_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {

  // Timer? _refreshTimer;


  late ScaffoldMessengerState scaffoldMessenger;


  String _selectedCategory = 'all';
  String _selectedCity = AppStrings.allCities; // القيمة الافتراضية "كل المدن"
  String _selectedOperation = 'all'; // 'sale', 'rent', 'all'
  int _selectedIndex = 0; // لـ BottomNavBar

  // Controllers for search and property details
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _addTitleController = TextEditingController(); // هذا الحقل الآن يمثل الوصف/العنوان الرئيسي للعقار
  final TextEditingController _addLocationController = TextEditingController();
  final TextEditingController _addUnitController = TextEditingController();
  final TextEditingController _addGroupController = TextEditingController();
  final TextEditingController _addBuildingController = TextEditingController();
  final TextEditingController _addPriceController = TextEditingController();
  final TextEditingController _addBedroomsController = TextEditingController();
  final TextEditingController _addBathroomsController = TextEditingController();
  final TextEditingController _addLandAreaController = TextEditingController();
  final TextEditingController _addBuildingAreaController = TextEditingController();
  final TextEditingController _addAreaController = TextEditingController();
  final TextEditingController _addPhoneController = TextEditingController();
  final TextEditingController _addWhatsappController = TextEditingController();
  final TextEditingController _addOwnerNumberController = TextEditingController(); // رقم المالك
  final TextEditingController _addCodeOfPropertyController = TextEditingController(); // كود العقار
  final TextEditingController _addRegionController = TextEditingController(); // المنطقة

  String _addPropertyType = 'sale'; // sale or rent
  String _addPriceType = 'total'; // total, paid, over, monthly, yearly
  String _addPropertyCategory = 'apartment'; // apartment, villa, etc.
  String _addPropertyCity = 'capital'; // default city for new property
  List<XFile> _addPropertyImages = []; // لملفات الصور المختارة
  DateTime _selectedDate = DateTime.now();

  // Admin Dashboard Data
  List<User> _allClients = [];
  List<User> _allEditors = [];
  List<User> _allSuspendedAdmins = [];
  Map<String, dynamic> _totalNumbers = {};
  bool _isAdminDashboardLoading = false;

  late TabController _tabController; // لـ Admin Dashboard

  final List<Map<String, dynamic>> _cities = const [
    {'name': AppStrings.allCities, 'value': 'all', 'icon': AppIcons.globe},
    {'name': AppStrings.madinaty, 'value': 'madinaty', 'icon': AppIcons.building},
    {'name': AppStrings.noorCity, 'value': 'noor', 'icon': AppIcons.lightbulb},
    {'name': AppStrings.tagamo5, 'value': 'tagamo5', 'icon': AppIcons.city},
    {'name': AppStrings.capitalCity, 'value': 'capital', 'icon': AppIcons.landmark},
    {'name': AppStrings.rehab, 'value': 'rehab', 'icon': AppIcons.tree},
    {'name': AppStrings.northCoast, 'value': 'north-coast', 'icon': AppIcons.umbrellaBeach},
  ];

  static const List<String> _propertyCategories = ['apartment', 'villa', 'land', 'commercial', 'chalet'];
  static const List<String> _salePriceTypes = ['total', 'paid', 'over'];
  static const List<String> _rentPriceTypes = ['monthly', 'yearly'];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      Provider.of<PropertyProvider>(context, listen: false).updateSearchQuery(_searchController.text);

    });

    // تهيئة TabController للمسؤول فقط
    _tabController = TabController(length: 2, vsync: this); // Properties + Admin Dashboard

    WidgetsBinding.instance.addPostFrameCallback((_) {
      // جلب العقارات عند بدء الشاشة
      Provider.of<PropertyProvider>(context, listen: false).fetchProperties(context);
      // جلب بيانات الداش بورد للمسؤول إذا كان admin
      _fetchAdminDashboardData();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _addTitleController.dispose();
    _addLocationController.dispose();
    _addUnitController.dispose();
    _addGroupController.dispose();
    _addBuildingController.dispose();
    _addPriceController.dispose();
    _addBedroomsController.dispose();
    _addBathroomsController.dispose();
    _addLandAreaController.dispose();
    _addBuildingAreaController.dispose();
    _addAreaController.dispose();
    _addPhoneController.dispose();
    _addWhatsappController.dispose();
    _addOwnerNumberController.dispose();
    _addCodeOfPropertyController.dispose();
    _addRegionController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchAdminDashboardData() async {
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    if (appProvider.isAdmin()) {
      setState(() {
        _isAdminDashboardLoading = true;
      });
      try {
        final clientsResult = await ApiService.getAllClients();
        final editorsResult = await ApiService.getAllEditors();
        final suspendedAdminsResult = await ApiService.getAllSuspendedAdmins();
        final totalNumResult = await ApiService.getTotalNumbers();

        // التأكد من أن authToken ليس null قبل استخدامه في User.fromJson
        final String? authToken = ApiService.authToken; // استخدام ApiService.authToken
        if (authToken == null) {
          print('Auth token is null, cannot fetch admin dashboard data.');
          if (mounted) { // تحقق من mounted قبل عرض SnackBar
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('خطأ: لا يوجد توكن مصادقة لبيانات لوحة التحكم.'), backgroundColor: Colors.red),
            );
          }
          return; // الخروج من الدالة إذا كان التوكن null
        }

        if (clientsResult['success']) _allClients = (clientsResult['data'] as List).map((json) => User.fromJson(json, authToken)).toList();
        if (editorsResult['success']) _allEditors = (editorsResult['data'] as List).map((json) => User.fromJson(json, authToken)).toList();
        if (suspendedAdminsResult['success']) _allSuspendedAdmins = (suspendedAdminsResult['data'] as List).map((json) => User.fromJson(json, authToken)).toList();

        // تحقق إضافي لـ _totalNumbers
        if (totalNumResult['success'] && totalNumResult['data'] != null) {
          _totalNumbers = totalNumResult['data'];
        } else {
          print('Failed to fetch total numbers: ${totalNumResult['message']}');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(totalNumResult['message'] ?? 'فشل جلب الأرقام الإجمالية.'), backgroundColor: Colors.red),
            );
          }
        }
      } catch (e) {
        print('Error fetching admin dashboard data: $e');
        if (mounted) { // تحقق من mounted قبل عرض SnackBar
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('فشل جلب بيانات لوحة التحكم: $e'), backgroundColor: Colors.red),
          );
        }
      } finally {
        setState(() {
          _isAdminDashboardLoading = false;
        });
      }
    }
  }

  Future<void> _respondToAdminRequest(String userId, String status) async {
    final result = await ApiService.respondOfRequests(userId, status);
    if (result['success']) {
      if (mounted) { // تحقق من mounted قبل عرض SnackBar
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'])),
        );
      }
      _fetchAdminDashboardData(); // تحديث بيانات الداش بورد
    } else {
      if (mounted) { // تحقق من mounted قبل عرض SnackBar
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message']), backgroundColor: Colors.red),
        );
      }
    }
  }

  // دالة لاختيار التاريخ
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith( // يمكنك تخصيص الثيم هنا ليتناسب مع تصميمك
            colorScheme: const ColorScheme.dark(
              primary: AppColors.accent, // لون التحديد
              onPrimary: AppColors.primary, // لون النص على التحديد
              surface: AppColors.primary, // لون الخلفية للـ DatePicker
              onSurface: AppColors.text, // لون النص على الخلفية
            ),
            dialogBackgroundColor: AppColors.primary, // لون خلفية الـ dialog
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context); // للوصول لنوع الحساب

    return Scaffold(
      backgroundColor: AppColors.secondary,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            _buildSearchBar(context),
            _buildCategories(context),
            if (appProvider.isAdmin()) // لو مسؤول، نعرض الـ TabBar
              _buildAdminTabs(context),
            Expanded(
              child: Consumer<PropertyProvider>(
                builder: (context, propertyProvider, child) {
                  if (propertyProvider.isLoadingProperties) {
                    return const Center(child: CircularProgressIndicator(color: AppColors.accent));
                  }
                  // بناء قائمة العقارات أو لوحة التحكم بناءً على الـ selectedIndex
                  if (appProvider.isAdmin() && _selectedIndex == 1) { // لو admin وعلى تبويب لوحة التحكم
                    return _buildAdminDashboard();
                  } else { // أي مستخدم آخر أو admin على تبويب العقارات الافتراضي
                    if (propertyProvider.properties.isEmpty) {
                      return const Center(
                        child: Text(
                          AppStrings.noMatchingProperties,
                          style: TextStyle(color: AppColors.lightText),
                        ),
                      );
                    }
                    return _buildPropertiesList();
                  }
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _buildFab(context),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: _buildBottomNavBar(context),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    final String accountTypeName = appProvider.currentAccountType ?? 'عميل'; // افتراضي

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      color: AppColors.primary,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => _showCitiesModal(context),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.accent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Icon(AppIcons.city, color: AppColors.accent, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    _selectedCity,
                    style: const TextStyle(color: AppColors.text, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Text(
              AppStrings.appName,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.accent,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          // عرض نوع الحساب الحالي
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.accent.withOpacity(0.1), // يمكن تغيير اللون حسب نوع الحساب
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.accent),
            ),
            child: Text(
              accountTypeName,
              style: const TextStyle(
                color: AppColors.accent,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(15.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(AppColors.radius),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(AppIcons.search, color: AppColors.accent, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _searchController,
                style: const TextStyle(color: AppColors.text, fontSize: 14),
                decoration: const InputDecoration(
                  hintText: AppStrings.searchHint,
                  hintStyle: TextStyle(color: AppColors.lightText),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
                cursorColor: AppColors.accent,
              ),
            ),
            IconButton(
              icon: const Icon(AppIcons.filter, color: AppColors.text, size: 20),
              onPressed: () {
                // TODO: Show filter modal (currently only category/city are filtered)
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategories(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 10.0),
      child: SizedBox(
        height: 40,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            _buildCategoryButton(context, AppStrings.allCategories, 'all'),
            _buildCategoryButton(context, AppStrings.apartments, 'apartment'),
            _buildCategoryButton(context, AppStrings.villas, 'villa'),
            _buildCategoryButton(context, AppStrings.lands, 'land'),
            _buildCategoryButton(context, AppStrings.commercial, 'commercial'),
            _buildCategoryButton(context, AppStrings.chalets, 'chalet'), // تم تعديل الاسم
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryButton(BuildContext context, String text, String type) {
    final bool isActive = _selectedCategory == type;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCategory = type;
        });
        Provider.of<PropertyProvider>(context, listen: false)
            .updateFilters(
          city: _cities.firstWhere((element) => element['name'] == _selectedCity)['value'] as String,
          type: type,
          operation: _selectedOperation,
        );
      },
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? AppColors.accent : AppColors.border,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isActive ? AppColors.accent : AppColors.border),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isActive ? AppColors.primary : AppColors.text,
            fontSize: 14,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildAdminTabs(BuildContext context) {
    return Column(
      children: [
        TabBar(
          controller: _tabController,
          labelColor: AppColors.accent,
          unselectedLabelColor: AppColors.lightText,
          indicatorColor: AppColors.accent,
          tabs: const [
            Tab(text: 'العقارات'),
            Tab(text: 'لوحة التحكم'),
          ],
          onTap: (index) {
            setState(() {
              _selectedIndex = index; // تحديث الـ selectedIndex عند تغيير التبويب
            });
            if (index == 1) { // Admin Dashboard tab
              _fetchAdminDashboardData();
            }
          },
        ),
        // تم إزالة SizedBox و TabBarView من هنا لأنهم سيتم إدارتهم في الـ Expanded الرئيسي
      ],
    );
  }

  Widget _buildPropertiesList() {
    return Consumer<PropertyProvider>(
      builder: (context, propertyProvider, child) {
        if (propertyProvider.isLoadingProperties) {
          return const Center(child: CircularProgressIndicator(color: AppColors.accent));
        }
        if (propertyProvider.properties.isEmpty) {
          return const Center(
            child: Text(
              AppStrings.noMatchingProperties,
              style: TextStyle(color: AppColors.lightText),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(15.0),
          itemCount: propertyProvider.properties.length,
          itemBuilder: (context, index) {
            final property = propertyProvider.properties[index];
            final appProvider = Provider.of<AppProvider>(context);
            return PropertyCard(
              property: property,
              onFavoriteToggle: (id) => propertyProvider.toggleFavorite(id),
              onShare: (property) => _showShareModal(context, property), // <--- هذا السطر يمرر 'property' object
              onTap: (property) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PropertyDetailScreen(property: property),
                  ),
                );
              },
              canEdit: appProvider.isAdmin() || appProvider.isEditor(),
              canDelete: appProvider.isAdmin(),
              onEdit: (property) => _showEditPropertyModal(context, property as Property), // تمرير Property object
              onDelete: (id) => _confirmDeleteProperty(context, id), // تمرير ID كـ String
            );
          },
        );
      },
    );
  }

  Widget _buildAdminDashboard() {
    if (_isAdminDashboardLoading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.accent));
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(15.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDashboardCard('إجمالي المستخدمين', _totalNumbers['totalUsers']?.toString() ?? 'N/A', Icons.people_alt),
          _buildDashboardCard('إجمالي العقارات', _totalNumbers['totalProperties']?.toString() ?? 'N/A', Icons.home_work),
          const SizedBox(height: 20),
          Text('جميع العملاء (${_allClients.length})', style: const TextStyle(color: AppColors.text, fontSize: 18, fontWeight: FontWeight.bold)),
          _buildUserList(_allClients),
          const SizedBox(height: 20),
          Text('جميع المحررين (${_allEditors.length})', style: const TextStyle(color: AppColors.text, fontSize: 18, fontWeight: FontWeight.bold)),
          _buildUserList(_allEditors),
          const SizedBox(height: 20),
          Text('طلبات المسؤولين المعلقة (${_allSuspendedAdmins.length})', style: const TextStyle(color: AppColors.text, fontSize: 18, fontWeight: FontWeight.bold)),
          _buildSuspendedAdminsList(_allSuspendedAdmins),
        ],
      ),
    );
  }

  Widget _buildDashboardCard(String title, String value, IconData icon) {
    return Card(
      color: AppColors.primary,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppColors.radius)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(icon, color: AppColors.accent, size: 30),
            const SizedBox(width: 15),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: AppColors.lightText, fontSize: 16)),
                Text(value, style: const TextStyle(color: AppColors.text, fontSize: 24, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserList(List<User> users) {
    if (users.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 10.0),
        child: Text('لا يوجد مستخدمون.', style: TextStyle(color: AppColors.lightText)),
      );
    }
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: users.length,
      itemBuilder: (context, index) {
        final user = users[index];
        return Card(
          color: AppColors.primary,
          margin: const EdgeInsets.symmetric(vertical: 4),
          child: ListTile(
            title: Text(user.fullName, style: const TextStyle(color: AppColors.text)),
            subtitle: Text(user.email, style: const TextStyle(color: AppColors.lightText)),
            trailing: Text(user.accountType, style: const TextStyle(color: AppColors.accent)),
          ),
        );
      },
    );
  }

  Widget _buildSuspendedAdminsList(List<User> users) {
    if (users.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 10.0),
        child: Text('لا توجد طلبات معلقة.', style: TextStyle(color: AppColors.lightText)),
      );
    }
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: users.length,
      itemBuilder: (context, index) {
        final user = users[index];
        return Card(
          color: AppColors.primary,
          margin: const EdgeInsets.symmetric(vertical: 4),
          child: ListTile(
            title: Text(user.fullName, style: const TextStyle(color: AppColors.text)),
            subtitle: Text(user.email, style: const TextStyle(color: AppColors.lightText)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.check_circle, color: Colors.green),
                  onPressed: () => _respondToAdminRequest(user.id, 'accept'),
                ),
                IconButton(
                  icon: const Icon(Icons.cancel, color: Colors.red),
                  onPressed: () => _respondToAdminRequest(user.id, 'reject'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFab(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    bool canAddProperty = appProvider.canAddProperty();

    if (!canAddProperty) {
      return const SizedBox.shrink();
    }

    return FloatingActionButton(
      onPressed: () => _showAddPropertyModal(context),
      backgroundColor: AppColors.accent,
      shape: const CircleBorder(),
      child: const Icon(AppIcons.plus, color: AppColors.primary, size: 24),
    );
  }

  Widget _buildBottomNavBar(BuildContext context) {
    return BottomAppBar(
      color: AppColors.primary,
      shape: const CircularNotchedRectangle(),
      notchMargin: 6.0,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavBarItem(context, AppIcons.home, AppStrings.home, 0),
          _buildNavBarItem(context, AppIcons.mapMarkedAlt, 'الخريطة', 1),
          const SizedBox(width: 48), // مساحة للـ FAB
          _buildNavBarItem(context, AppIcons.heartSolid, 'المؤجلات', 2),
          _buildNavBarItem(context, AppIcons.user, 'حسابي', 3),
        ],
      ),
    );
  }

  Widget _buildNavBarItem(BuildContext context, IconData icon, String label, int index) {
    final bool isActive = _selectedIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () {
          // تحديث الـ selectedIndex عند النقر على أيقونات الـ BottomNavBar
          setState(() {
            _selectedIndex = index;
          });

          if (label == 'حسابي') {
            // لا نحتاج لـ _showAccountTypesModal هنا، لأن نوع الحساب ثابت بعد تسجيل الدخول
            // يمكن هنا الانتقال لصفحة ملف المستخدم أو إعدادات الحساب
            // حالياً، لا نفعل شيئاً سوى تحديث الـ index
          } else if (label == AppStrings.home && index == 0) {
            Provider.of<PropertyProvider>(context, listen: false).updateFilters(city: 'all', type: 'all', operation: 'all');
            _searchController.clear();
            setState(() {
              _selectedCategory = 'all';
              _selectedCity = AppStrings.allCities;
              _selectedOperation = 'all';
            });
          }
          // إذا كان المستخدم admin، وتغير الـ selectedIndex إلى 1 (لوحة التحكم)، نقوم بتحميل البيانات
          if (Provider.of<AppProvider>(context, listen: false).isAdmin() && index == 1) {
            _fetchAdminDashboardData();
          }
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: isActive ? AppColors.accent : AppColors.lightText,
                size: 20,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: isActive ? AppColors.accent : AppColors.lightText,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String labelText, String hintText, IconData icon, {
    TextEditingController? controller,
    bool isPassword = false,
    TextInputType keyboardType = TextInputType.text,
    bool enabled = true, // جديد: للتحكم في تفعيل/تعطيل الحقل
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      keyboardType: keyboardType,
      style: const TextStyle(color: AppColors.text),
      enabled: enabled, // تطبيق خاصية enabled
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText,
        prefixIcon: Icon(icon, color: AppColors.accent),
        labelStyle: const TextStyle(color: AppColors.lightText),
        hintStyle: const TextStyle(color: AppColors.lightText),
        fillColor: AppColors.border.withOpacity(0.5),
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppColors.radius),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppColors.radius),
          borderSide: BorderSide(color: AppColors.border.withOpacity(0.5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppColors.radius),
          borderSide: const BorderSide(color: AppColors.accent),
        ),
      ),
      cursorColor: AppColors.accent,
    );
  }

  void _showCitiesModal(BuildContext context) {
    showModalBottomSheet( // استخدام showModalBottomSheet بدلاً من showDialog لـ CitySelectionModal
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return CitySelectionModal(
          onCitySelected: (name, value) {
            setState(() {
              _selectedCity = name;
            });
            Provider.of<PropertyProvider>(context, listen: false)
                .updateFilters(city: value, type: _selectedCategory, operation: _selectedOperation);
          },
        );
      },
    );
  }

  void _showShareModal(BuildContext context, Property property) {
    final currencyFormatter = NumberFormat.currency(locale: 'ar-EG', symbol: 'ج.م', decimalDigits: 0);

    String getPropertyTypeArabic(String type) {
      switch (type) {
        case 'apartment': return AppStrings.categoryApartment;
        case 'villa': return AppStrings.categoryVilla;
        case 'land': return AppStrings.categoryLand;
        case 'commercial': return AppStrings.categoryCommercial;
        case 'chalet': return AppStrings.categoryChalet;
        default: return type;
      }
    }

    String getCityArabic(String cityValue) {
      final cityData = _cities.firstWhere(
            (c) => c['value'] == cityValue,
        orElse: () => {'name': cityValue},
      );
      return cityData['name'] as String;
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return CustomModal(
          title: AppStrings.shareProperty,
          onClose: () => Navigator.of(context).pop(),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                spacing: 15,
                runSpacing: 15,
                alignment: WrapAlignment.center,
                children: [
                  _buildShareOption(AppIcons.whatsapp, 'واتساب', AppColors.whatsapp, () {
                    final String shareText = "🏡 عقار لل${property.typeOfProcess == 'sale' ? AppStrings.typeSale : AppStrings.typeRent}\n\n"
                        "📍 العنوان: ${property.location}\n"
                        "💰 السعر: ${currencyFormatter.format(property.price)}\n"
                        "🛏️ غرف نوم: ${property.numOfBedrooms}\n"
                        "🛁 حمامات: ${property.numOfBathrooms}\n"
                        "📐 المساحة: ${property.category == 'villa' ? '${property.landArea} (أرض) + ${property.buildingArea} (مباني)' : property.area} متر مربع\n"
                        "🏙️ المدينة: ${getCityArabic(property.city)}\n"
                        "🏠 النوع: ${getPropertyTypeArabic(property.typeOfProcess)}\n\n"
                        "🔗 رابط العقار: https://grand-orca.com/property/${property.id}\n\n"
                        "لمزيد من التفاصيل والصور، قم بزيارة الرابط أعلاه.";
                    Share.share(shareText);
                    Navigator.of(context).pop();
                  }),
                  _buildShareOption(AppIcons.facebookF, 'فيسبوك', AppColors.facebook, () async {
                    AppUtils.launchURL('https://www.facebook.com/sharer/sharer.php?u=${Uri.encodeComponent('https://grand-orca.com/property/${property.id}')}');
                    Navigator.of(context).pop();
                  }),
                  _buildShareOption(AppIcons.twitter, 'تويتر', AppColors.twitter, () async {
                    AppUtils.launchURL('https://twitter.com/intent/tweet?text=${Uri.encodeComponent('${property.description} - ${currencyFormatter.format(property.price)} ج.م https://grand-orca.com/property/${property.id}')}');
                    Navigator.of(context).pop();
                  }),
                  _buildShareOption(AppIcons.linkedinIn, 'لينكدإن', AppColors.linkedin, () async {
                    AppUtils.launchURL('https://www.linkedin.com/shareArticle?mini=true&url=${Uri.encodeComponent('https://grand-orca.com/property/${property.id}')}&title=${Uri.encodeComponent(property.description)}&summary=${Uri.encodeComponent('${currencyFormatter.format(property.price)} ج.م - ${property.location}')}');
                    Navigator.of(context).pop();
                  }),
                  _buildShareOption(AppIcons.link, AppStrings.copyLink, AppColors.copy, () {
                    AppUtils.copyToClipboard('https://grand-orca.com/property/${property.id}');
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text(AppStrings.copiedToClipboard)),
                    );
                    Navigator.of(context).pop();
                  }),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildShareOption(IconData icon, String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(height: 5),
          Text(label, style: const TextStyle(color: AppColors.lightText, fontSize: 12)),
        ],
      ),
    );
  }

  void _showAddPropertyModal(BuildContext context, {Property? propertyToEdit}) {
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    bool isEditing = propertyToEdit != null;

    // تهيئة الـ controllers بالبيانات الحالية للعقار لو بنعمل تعديل
    if (isEditing) {
      _addTitleController.text = propertyToEdit.description; // يمثل 'description' في الـ API
      _addLocationController.text = propertyToEdit.location;
      // _addGroupController.text = propertyToEdit.group ?? '';
      // _addBuildingController.text = propertyToEdit.building ?? '';
      _addPriceController.text = propertyToEdit.price.toString();
      _addPriceController.text = propertyToEdit.totalPrice.toString();
      _addPriceController.text = propertyToEdit.paidPrice.toString();
      _addPriceController.text = propertyToEdit.overPrice.toString();
      _addBedroomsController.text = propertyToEdit.numOfBedrooms.toString();
      _addBathroomsController.text = propertyToEdit.numOfBathrooms.toString();
      _addLandAreaController.text = propertyToEdit.landArea.toString();
      _addBuildingAreaController.text = propertyToEdit.buildingArea.toString();
      _addAreaController.text = propertyToEdit.area.toString();
      _addPhoneController.text = propertyToEdit.mobileNumber;
      // _addWhatsappController.text = propertyToEdit.whatsapp;
      _addOwnerNumberController.text = propertyToEdit.ownerNumber ?? '';
      // _addCodeOfPropertyController.text = propertyToEdit.codeOfProperty ?? '';
      _addRegionController.text = propertyToEdit.region; // تم تعديل هنا
      _addPropertyType = propertyToEdit.category;
      // _addPriceType = propertyToEdit.priceType;
      _addPropertyCategory = propertyToEdit.typeOfProcess;
      _addPropertyCity = propertyToEdit.city;
      // _selectedDate = propertyToEdit.date;
      _addPropertyImages = []; // لا يتم تحميل الصور الموجودة، يجب إعادة اختيارها
    } else {
      // مسح البيانات لو بنضيف عقار جديد
      _addTitleController.clear();
      _addLocationController.clear();
      _addUnitController.clear();
      _addGroupController.clear();
      _addBuildingController.clear();
      _addPriceController.clear();
      _addBedroomsController.clear();
      _addBathroomsController.clear();
      _addLandAreaController.clear();
      _addBuildingAreaController.clear();
      _addAreaController.clear();
      _addPhoneController.clear();
      _addWhatsappController.clear();
      _addOwnerNumberController.clear();
      _addCodeOfPropertyController.clear();
      _addRegionController.clear(); // تم تعديل هنا
      _addPropertyType = 'sale';
      _addPriceType = 'total';
      _addPropertyCategory = 'apartment';
      _addPropertyCity = 'capital';
      _addPropertyImages = [];
      _selectedDate = DateTime.now();
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return CustomModal(
              title: isEditing ? AppStrings.editProperty : AppStrings.addProperty,
              onClose: () => Navigator.of(context).pop(),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // عرض الصور المختارة
                    if (_addPropertyImages.isNotEmpty)
                      SizedBox(
                        height: 100,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: _addPropertyImages.length,
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: const EdgeInsets.all(4.0),
                              child: Image.file( // استخدام Image.file لعرض XFile
                                File(_addPropertyImages[index].path),
                                width: 100,
                                height: 100,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => Container(
                                  width: 100,
                                  height: 100,
                                  color: AppColors.lightText.withOpacity(0.1),
                                  child: const Center(child: Icon(Icons.image_not_supported, color: AppColors.lightText)),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ElevatedButton.icon(
                      onPressed: () async {
                        final ImagePicker picker = ImagePicker();
                        final List<XFile> images = await picker.pickMultiImage();
                        if (images.isNotEmpty) {
                          setState(() {
                            _addPropertyImages = images;
                          });
                        }
                      },
                      icon: const Icon(Icons.add_a_photo, color: AppColors.primary),
                      label: Text(
                        _addPropertyImages.isEmpty ? AppStrings.addImage : AppStrings.changeImage,
                        style: const TextStyle(color: AppColors.primary),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppColors.radius),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      ),
                    ),
                    const SizedBox(height: 15),
                    _buildTextField('الوصف', 'أدخل وصف العقار', Icons.description, controller: _addTitleController), // تم استخدام _addTitleController
                    const SizedBox(height: 15),
                    _buildTextField(AppStrings.location, AppStrings.locationHint, Icons.location_on, controller: _addLocationController, enabled: appProvider.isAdmin()), // العنوان للمسؤول فقط
                    const SizedBox(height: 15),
                    _buildTextField('المنطقة', 'أدخل المنطقة (مثل التجمع الأول)', Icons.map, controller: _addRegionController),

                    // Fields for admin only
                    if (appProvider.isAdmin()) ...[
                      // const SizedBox(height: 15),
                      // _buildTextField('الجروب', 'أدخل الجروب', Icons.group, controller: _addGroupController),
                      // const SizedBox(height: 15),
                      // _buildTextField('المبنى', 'أدخل رقم/اسم المبنى', Icons.business, controller: _addBuildingController),
                      // const SizedBox(height: 15),
                      _buildTextField('رقم المالك', 'أدخل رقم المالك', Icons.person_pin, controller: _addOwnerNumberController, keyboardType: TextInputType.phone),
                      const SizedBox(height: 15),
                      _buildTextField('كود العقار', 'أدخل كود العقار', Icons.qr_code, controller: _addCodeOfPropertyController),
                    ],

                    const SizedBox(height: 15),
                    _buildTextField('الوحدة', 'أدخل رقم/اسم الوحدة', Icons.home, controller: _addUnitController),
                    const SizedBox(height: 15),

                    // Property Type Dropdown
                    DropdownButtonFormField<String>(
                      value: _addPropertyCategory,
                      decoration: InputDecoration(
                        labelText: AppStrings.propertyCategory,
                        prefixIcon: const Icon(Icons.category, color: AppColors.accent),
                        labelStyle: const TextStyle(color: AppColors.lightText),
                        fillColor: AppColors.border.withOpacity(0.5),
                        filled: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppColors.radius),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppColors.radius),
                          borderSide: const BorderSide(color: AppColors.accent),
                        ),
                      ),
                      items: _propertyCategories.map((type) {
                        return DropdownMenuItem<String>(
                          value: type,
                          child: Text(type),
                        );
                      }).toList(),
                      onChanged: (value) => setState(() => _addPropertyCategory = value!),
                    ),
                    const SizedBox(height: 15),

                    // Operation Type Dropdown
                    DropdownButtonFormField<String>(
                      value: _addPropertyType,
                      decoration: InputDecoration(
                        labelText: AppStrings.operationType,
                        prefixIcon: const Icon(Icons.swap_horiz, color: AppColors.accent),
                        labelStyle: const TextStyle(color: AppColors.lightText),
                        fillColor: AppColors.border.withOpacity(0.5),
                        filled: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppColors.radius),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppColors.radius),
                          borderSide: const BorderSide(color: AppColors.accent),
                        ),
                      ),
                      items: [
                        DropdownMenuItem(value: 'sale', child: Text(AppStrings.typeSale)),
                        DropdownMenuItem(value: 'rent', child: Text(AppStrings.typeRent)),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _addPropertyType = value!;
                          if (value == 'sale') {
                            if (!_salePriceTypes.contains(_addPriceType)) {
                              _addPriceType = _salePriceTypes.first;
                            }
                          }
                          else if (value == 'rent') {
                            if (!_rentPriceTypes.contains(_addPriceType)) {
                              _addPriceType = _rentPriceTypes.first;
                            }
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 15),

                    // Price Type Dropdown (changes based on operation type)
                    DropdownButtonFormField<String>(
                      value: _addPriceType,
                      decoration: InputDecoration(
                        labelText: 'نوع السعر',
                        prefixIcon: const Icon(Icons.attach_money, color: AppColors.accent),
                        labelStyle: const TextStyle(color: AppColors.lightText),
                        fillColor: AppColors.border.withOpacity(0.5),
                        filled: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppColors.radius),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppColors.radius),
                          borderSide: const BorderSide(color: AppColors.accent),
                        ),
                      ),
                      items: (_addPropertyType == 'sale' ? _salePriceTypes : _rentPriceTypes).map((type) {
                        return DropdownMenuItem(value: type, child: Text(type));
                      }).toList(),
                      onChanged: (value) => setState(() => _addPriceType = value!),
                    ),
                    const SizedBox(height: 15),

                    // Price Field
                    _buildTextField(AppStrings.price, AppStrings.priceHint, Icons.attach_money,
                      controller: _addPriceController,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 15),

                    // Area Fields (different for villa)
                    if (_addPropertyCategory == 'villa') ...[
                      _buildTextField('مساحة الأرض', 'أدخل مساحة الأرض', Icons.square_foot,
                        controller: _addLandAreaController,
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 15),
                      _buildTextField('مساحة المباني', 'أدخل مساحة المباني', Icons.square_foot,
                        controller: _addBuildingAreaController,
                        keyboardType: TextInputType.number,
                      ),
                    ] else
                      _buildTextField(AppStrings.area, AppStrings.areaHint, Icons.square_foot,
                        controller: _addAreaController,
                        keyboardType: TextInputType.number,
                      ),

                    const SizedBox(height: 15),
                    _buildTextField('عدد غرف النوم', AppStrings.bedroomsHint, Icons.bed,
                      controller: _addBedroomsController,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 15),
                    _buildTextField('عدد الحمامات', AppStrings.bathroomsHint, Icons.bathtub,
                      controller: _addBathroomsController,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 15),

                    // City Dropdown
                    DropdownButtonFormField<String>(
                      value: _addPropertyCity,
                      decoration: InputDecoration(
                        labelText: AppStrings.selectCity,
                        prefixIcon: const Icon(Icons.location_city, color: AppColors.accent),
                        labelStyle: const TextStyle(color: AppColors.lightText),
                        fillColor: AppColors.border.withOpacity(0.5),
                        filled: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppColors.radius),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppColors.radius),
                          borderSide: const BorderSide(color: AppColors.accent),
                        ),
                      ),
                      items: _cities.where((city) => city['value'] != 'all').map((city) {
                        return DropdownMenuItem<String>(
                          value: city['value'] as String,
                          child: Text(city['name'] as String),
                        );
                      }).toList(),
                      onChanged: (value) => setState(() => _addPropertyCity = value!),
                    ),
                    const SizedBox(height: 15),

                    // Date Picker

                    const SizedBox(height: 15),

                    // Contact Information
                    _buildTextField('رقم الهاتف', 'أدخل رقم الهاتف', Icons.phone,
                      controller: _addPhoneController,
                      keyboardType: TextInputType.phone,
                    ),
                    // const SizedBox(height: 15),
                    // _buildTextField('رابط الواتساب', 'أدخل رابط الواتساب', Icons.call,
                    //   controller: _addWhatsappController,
                    // ),
                    const SizedBox(height: 20),

                    // Submit Button
                    ElevatedButton(
                      onPressed: () async {
                        if (_addTitleController.text.isEmpty || // الآن هذا هو الوصف/العنوان
                            _addLocationController.text.isEmpty ||
                            _addPriceController.text.isEmpty ||
                            _addPropertyImages.isEmpty) { // يجب اختيار صورة واحدة على الأقل
                          if (mounted) { // تحقق من mounted قبل عرض SnackBar
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('الرجاء ملء جميع الحقول المطلوبة واختيار صورة واحدة على الأقل.')),
                            );
                          }
                          return;
                        }

                        final Map<String, dynamic> propertyData = {
                          'description': _addTitleController.text, // إرسال ما أدخله المستخدم في حقل العنوان/الوصف كـ 'description' للـ API
                          'location': _addLocationController.text,
                          'unit': _addUnitController.text,
                          'group': _addGroupController.text.isNotEmpty ? _addGroupController.text : null,
                          'building': _addBuildingController.text.isNotEmpty ? _addBuildingController.text : null,
                          'price': double.parse(_addPriceController.text),
                          'priceType': _addPriceType,
                          'typeOfProcess': _addPropertyType,
                          'category': _addPropertyCategory,
                          'numOfBedrooms': int.tryParse(_addBedroomsController.text) ?? 0,
                          'numOfBathrooms': int.tryParse(_addBathroomsController.text) ?? 0,
                          'landArea': _addPropertyCategory == 'villa' ? (double.tryParse(_addLandAreaController.text) ?? 0.0) : 0.0,
                          'buildingArea': _addPropertyCategory == 'villa' ? (double.tryParse(_addBuildingAreaController.text) ?? 0.0) : 0.0,
                          'area': _addPropertyCategory != 'villa' ? (double.tryParse(_addAreaController.text) ?? 0.0) : 0.0,
                          'city': _addPropertyCity,
                          'mobileNumber': _addPhoneController.text,
                          'whatsapp': _addWhatsappController.text, // إضافة حقل الواتساب
                          'ownerNumber': appProvider.isAdmin() && _addOwnerNumberController.text.isNotEmpty ? _addOwnerNumberController.text : null,
                          'codeOfProperty': appProvider.isAdmin() && _addCodeOfPropertyController.text.isNotEmpty ? _addCodeOfPropertyController.text : null,
                          'region': _addRegionController.text,
                          // 'createdAt' and '_id' are generated by the backend
                        };

                        Map<String, dynamic> result;
                        if (isEditing) {
                          result = await Provider.of<PropertyProvider>(context, listen: false)
                              .updateProperty(context, propertyToEdit!.id, propertyData);
                        } else {
                          result = await Provider.of<PropertyProvider>(context, listen: false)
                              .addProperty(context: context, propertyData: propertyData, photos: _addPropertyImages);
                        }

                        if (mounted) { // تحقق من mounted قبل عرض SnackBar وإغلاق الـ modal
                          if (result['success']) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(result['message'])),
                            );
                            Navigator.of(context).pop(); // إغلاق الـ modal
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(result['message']), backgroundColor: Colors.red),
                            );
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppColors.radius),
                        ),
                      ),
                      child: Text(
                        isEditing ? AppStrings.saveChanges : AppStrings.addProperty,
                        style: const TextStyle(color: AppColors.primary, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showEditPropertyModal(BuildContext context, Property property) {
    _showAddPropertyModal(context, propertyToEdit: property);
  }
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    scaffoldMessenger = ScaffoldMessenger.of(context); // حفظ المرجع
  }

  // void _confirmDeleteProperty(BuildContext context, String propertyId) {
  //   showDialog(
  //     context: context,
  //     builder: (BuildContext context) {
  //       return AlertDialog(
  //         title: const Text('تأكيد الحذف', style: TextStyle(color: AppColors.text)),
  //         content: const Text('هل أنت متأكد أنك تريد حذف هذا العقار؟', style: TextStyle(color: AppColors.lightText)),
  //         backgroundColor: AppColors.primary,
  //         actions: [
  //           TextButton(
  //             onPressed: () => Navigator.of(context).pop(),
  //             child: const Text('إلغاء', style: TextStyle(color: AppColors.accent)),
  //           ),
  //           ElevatedButton(
  //             onPressed: () async {
  //               Navigator.of(context).pop(); // إغلاق الـ AlertDialog
  //               final result = await Provider.of<PropertyProvider>(context, listen: false).deleteProperty(context, propertyId);
  //               if (mounted) { // تحقق من mounted قبل عرض SnackBar
  //                 ScaffoldMessenger.of(context).showSnackBar(
  //                   SnackBar(content: Text(result['message']), backgroundColor: result['success'] ? Colors.green : Colors.red),
  //                 );
  //               }
  //             },
  //             style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
  //             child: const Text('حذف', style: TextStyle(color: Colors.white)),
  //           ),
  //         ],
  //       );
  //     },
  //   );
  // }
  void _confirmDeleteProperty(BuildContext context, String propertyId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('تأكيد الحذف'),
          content: const Text('هل أنت متأكد أنك تريد حذف هذا العقار؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop();
                final propertyProvider = Provider.of<PropertyProvider>(context, listen: false);

                final result = await propertyProvider.deleteProperty(context, propertyId);

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(result['message']),
                      backgroundColor: result['success'] ? Colors.green : Colors.red,
                    ),
                  );
                }
              },
              child: const Text('حذف'),
            ),
          ],
        );
      },
    );
  }
}
