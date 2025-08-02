import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_icons.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/app_utils.dart';
import '../../data/models/property.dart';
import '../providers/property_provider.dart';
import '../providers/app_provider.dart'; // استيراد الـ AppProvider
import '../widgets/custom_modal.dart';

class PropertyDetailScreen extends StatelessWidget {
  final Property property;

  const PropertyDetailScreen({super.key, required this.property});

  @override
  Widget build(BuildContext context) {
    final currencyFormatter =
    NumberFormat.currency(locale: 'ar-EG', symbol: 'ج.م', decimalDigits: 0);
    final appProvider = Provider.of<AppProvider>(context); // للوصول لنوع الحساب

    // Helper to get Arabic property type from its key
    String getPropertyTypeArabic(String type) {
      switch (type) {
        case 'apartment':
          return AppStrings.categoryApartment;
        case 'villa':
          return AppStrings.categoryVilla;
        case 'land':
          return AppStrings.categoryLand;
        case 'commercial':
          return AppStrings.categoryCommercial;
        case 'chalet':
          return AppStrings.categoryChalet;
        default:
          return type;
      }
    }

    // Helper to get Arabic city name from its key (assuming a similar structure to HomeScreen's _cities)
    String getCityArabic(String cityValue) {
      final List<Map<String, dynamic>> cities = const [
        {'name': AppStrings.allCities, 'value': 'all'},
        {'name': AppStrings.madinaty, 'value': 'madinaty'},
        {'name': AppStrings.noorCity, 'value': 'noor'},
        {'name': AppStrings.tagamo5, 'value': 'tagamo5'},
        {'name': AppStrings.capitalCity, 'value': 'capital'},
        {'name': AppStrings.rehab, 'value': 'rehab'},
        {'name': AppStrings.northCoast, 'value': 'north-coast'},
      ];
      final cityData = cities.firstWhere(
            (c) => c['value'] == cityValue,
        orElse: () => {'name': cityValue}, // Fallback if not found
      );
      return cityData['name'] as String;
    }

    return Scaffold(
      backgroundColor: AppColors.secondary,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.text),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          property.description,
          style: const TextStyle(color: AppColors.text, fontSize: 18),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        centerTitle: true,
        actions: [
          Consumer<PropertyProvider>(
            builder: (context, propertyProvider, child) {
              return IconButton(
                icon: Icon(
                  property.isFav ? AppIcons.heartSolid : AppIcons.heart,
                  color: property.isFav ? AppColors.admin : AppColors.text,
                ),
                onPressed: () {
                  propertyProvider.toggleFavorite(property.id);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        property.isFav
                            ? AppStrings.removedFromFavorites
                            : AppStrings.addedToFavorites,
                      ),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                },
              );
            },
          ),
          IconButton(
            icon: const Icon(AppIcons.shareNodes, color: AppColors.text),
            onPressed: () => _showShareModal(context, property),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: 'propertyImage_${property.id}',
              // Unique tag for hero animation
              child: Image.network(
                property.photos.isNotEmpty
                    ? property.photos.first
                    : 'https://via.placeholder.com/600x400?text=No+Image',
                // عرض أول صورة أو placeholder
                height: 250,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 250,
                  width: double.infinity,
                  color: AppColors.lightText.withOpacity(0.1),
                  child: const Center(
                    child: Icon(Icons.image_not_supported,
                        color: AppColors.lightText, size: 70),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          property.description,
                          style: const TextStyle(
                            color: AppColors.text,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: property.typeOfProcess == 'sale'
                              ? AppColors.admin
                              : AppColors.broker,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          property.typeOfProcess == 'sale'
                              ? AppStrings.typeSale
                              : AppStrings.typeRent,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // عرض العنوان للمسؤول فقط
                  if (appProvider.canViewSensitiveInfo())
                    Row(
                      children: [
                        const Icon(AppIcons.locationDot,
                            color: AppColors.accent, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            property.location,
                            style: const TextStyle(
                                color: AppColors.lightText, fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: 15),
                  Text(
                    currencyFormatter.format(property.price),
                    style: const TextStyle(
                      color: AppColors.accent,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    AppStrings.propertyDetails,
                    style: TextStyle(
                      color: AppColors.text,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Divider(
                      color: AppColors.border, thickness: 1, height: 25),
                  _buildDetailRow(AppStrings.propertyCategory,
                      getPropertyTypeArabic(property.category)),
                  _buildDetailRow(AppStrings.bedrooms,
                      '${property.numOfBedrooms} ${AppStrings.rooms}'),
                  _buildDetailRow(AppStrings.bathrooms,
                      '${property.numOfBathrooms} ${AppStrings.baths}'),
                  // عرض المساحة بناءً على نوع العقار
                  if (property.category == 'villa') ...[
                    _buildDetailRow(
                        'مساحة الأرض', // تم تصحيح هنا
                        '${property.landArea} ${AppStrings.metersSquared}'),
                    _buildDetailRow(
                        'مساحة المباني', // تم تصحيح هنا
                        '${property.buildingArea} ${AppStrings.metersSquared}'),
                  ] else
                    _buildDetailRow(AppStrings.area,
                        '${property.area} ${AppStrings.metersSquared}'),
                  _buildDetailRow(
                      AppStrings.selectCity, getCityArabic(property.city)),
                  _buildDetailRow('المنطقة', property.region),
                  // إضافة عرض المنطقة

                  // عرض الجروب والمبنى وكود العقار للمسؤول فقط
                  if (appProvider.canViewSensitiveInfo()) ...[
                    // if (property.region != null && property.group!.isNotEmpty)
                    //   _buildDetailRow('الجروب', property.group!),
                    if (property.ownerNumber != null &&
                        property.ownerNumber!.isNotEmpty)
                      _buildDetailRow('رقم المالك', property.ownerNumber!),
                    // if (property.codeOfProperty != null &&
                    //     property.codeOfProperty!.isNotEmpty)
                    //   _buildDetailRow('كود العقار', property.codeOfProperty!),
                  ],
                  const SizedBox(height: 20),
                  const Text(
                    AppStrings.contactInfo,
                    style: TextStyle(
                      color: AppColors.text,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Divider(
                      color: AppColors.border, thickness: 1, height: 25),
                  // عرض رقم المالك للمسؤول فقط
                  if (appProvider.canViewSensitiveInfo() &&
                      property.ownerNumber != null &&
                      property.ownerNumber!.isNotEmpty)
                    Row(
                      children: [
                        const Icon(Icons.person_pin,
                            color: AppColors.accent, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'رقم المالك: ${property.ownerNumber}',
                          style: const TextStyle(
                              color: AppColors.lightText, fontSize: 16),
                        ),
                      ],
                    ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(AppIcons.phone,
                          color: AppColors.accent, size: 20),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () =>
                            AppUtils.launchURL('tel:${property.mobileNumber}'),
                        child: Text(
                          property.mobileNumber,
                          style: const TextStyle(
                              color: AppColors.accent,
                              fontSize: 16,
                              decoration: TextDecoration.underline),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.email,
                          color: AppColors.accent, size: 20),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () =>
                            AppUtils.launchURL('mailto:info@orca.com'),
                        // هنا ممكن نستخدم ايميل ثابت أو من الـ API لو متاح
                        child: const Text(
                          'info@orca.com',
                          style: TextStyle(
                              color: AppColors.accent,
                              fontSize: 16,
                              decoration: TextDecoration.underline),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: ElevatedButton.icon(
                      onPressed: () => AppUtils.launchURL(
                          'https://wa.me/${property.mobileNumber}?text=مرحباً، أنا مهتم بعقار: ${property.description}'),///////////
                      icon: const Icon(AppIcons.whatsapp,
                          color: AppColors.primary),
                      label: const Text(
                        AppStrings.contactViaWhatsapp,
                        style:
                        TextStyle(color: AppColors.primary, fontSize: 16),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.whatsapp,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 30, vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppColors.radius),
                        ),
                        minimumSize: const Size(double.infinity, 50),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppColors.lightText, fontSize: 16),
          ),
          Text(
            value,
            style: const TextStyle(
                color: AppColors.text,
                fontSize: 16,
                fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  void _showShareModal(BuildContext context, Property property) {
    final currencyFormatter =
    NumberFormat.currency(locale: 'ar-EG', symbol: 'ج.م', decimalDigits: 0);

    String getPropertyTypeArabic(String type) {
      switch (type) {
        case 'apartment':
          return AppStrings.categoryApartment;
        case 'villa':
          return AppStrings.categoryVilla;
        case 'land':
          return AppStrings.categoryLand;
        case 'commercial':
          return AppStrings.categoryCommercial;
        case 'chalet':
          return AppStrings.categoryChalet;
        default:
          return type;
      }
    }

    String getCityArabic(String cityValue) {
      final List<Map<String, dynamic>> cities = const [
        {'name': AppStrings.allCities, 'value': 'all'},
        {'name': AppStrings.madinaty, 'value': 'madinaty'},
        {'name': AppStrings.noorCity, 'value': 'noor'},
        {'name': AppStrings.tagamo5, 'value': 'tagamo5'},
        {'name': AppStrings.capitalCity, 'value': 'capital'},
        {'name': AppStrings.rehab, 'value': 'rehab'},
        {'name': AppStrings.northCoast, 'value': 'north-coast'},
      ];
      final cityData = cities.firstWhere(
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
                  _buildShareOption(
                      AppIcons.whatsapp, 'واتساب', AppColors.whatsapp, () {
                    final shareText =
                        "🏡 عقار لل${property.typeOfProcess == 'sale' ? AppStrings.typeSale : AppStrings.typeRent}\n\n"
                        "📍 العنوان: ${property.location}\n"
                        "💰 السعر: ${currencyFormatter.format(property.price)}\n"
                        "🛏️ غرف نوم: ${property.numOfBedrooms}\n"
                        "🛁 حمامات: ${property.numOfBathrooms}\n"
                        "📐 المساحة: ${property.category == 'villa' ? '${property.landArea} (أرض) + ${property.buildingArea} (مباني)' : property.area} متر مربع\n"
                        "🏙️ المدينة: ${getCityArabic(property.city)}\n"
                        "🏠 النوع: ${getPropertyTypeArabic(property.category)}\n\n"
                        "🔗 رابط العقار: https://grand-orca.com/property/${property.id}\n\n"
                        "لمزيد من التفاصيل والصور، قم بزيارة الرابط أعلاه.";
                    Share.share(shareText);
                    Navigator.of(context).pop();
                  }),
                  _buildShareOption(
                      AppIcons.facebookF, 'فيسبوك', AppColors.facebook,
                          () async {
                        AppUtils.launchURL(
                            'https://www.facebook.com/sharer/sharer.php?u=${Uri.encodeComponent('https://grand-orca.com/property/${property.id}')}');
                        Navigator.of(context).pop();
                      }),
                  _buildShareOption(
                      AppIcons.twitter, 'تويتر', AppColors.twitter, () async {
                    AppUtils.launchURL(
                        'https://twitter.com/intent/tweet?text=${Uri.encodeComponent('${property.description} - ${currencyFormatter.format(property.price)} ج.م https://grand-orca.com/property/${property.id}')}');
                    Navigator.of(context).pop();
                  }),
                  _buildShareOption(
                      AppIcons.linkedinIn, 'لينكدإن', AppColors.linkedin,
                          () async {
                        AppUtils.launchURL(
                            'https://www.linkedin.com/shareArticle?mini=true&url=${Uri.encodeComponent('https://grand-orca.com/property/${property.id}')}&title=${Uri.encodeComponent(property.description)}&summary=${Uri.encodeComponent('${currencyFormatter.format(property.price)} ج.م - ${property.location}')}');
                        Navigator.of(context).pop();
                      }),
                  _buildShareOption(
                      AppIcons.link, AppStrings.copyLink, AppColors.copy, () {
                    AppUtils.copyToClipboard(
                        'https://grand-orca.com/property/${property.id}');
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text(AppStrings.copiedToClipboard)),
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

  Widget _buildShareOption(
      IconData icon, String label, Color color, VoidCallback onTap) {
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
          Text(label,
              style: const TextStyle(color: AppColors.lightText, fontSize: 12)),
        ],
      ),
    );
  }
}

