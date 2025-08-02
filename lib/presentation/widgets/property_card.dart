// File: lib/presentation/widgets/property_card.dart
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart'; // Import for NumberFormat

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_icons.dart';
import '../../data/models/property.dart';
import '../providers/property_provider.dart';
import '../providers/app_provider.dart'; // استيراد الـ AppProvider

class PropertyCard extends StatelessWidget {
  final Property property;
  final Function(String propertyId) onFavoriteToggle; // تم تغيير النوع إلى String
  final Function(Property property) onShare; // تم تغيير نوع الـ parameter
  final Function(Property property) onTap;
  final bool canEdit; // جديد: صلاحية التعديل
  final bool canDelete; // جديد: صلاحية الحذف
  final Function(String propertyId)? onEdit; // جديد: دالة التعديل
  final Function(String propertyId)? onDelete; // جديد: دالة الحذف

  const PropertyCard({
    super.key,
    required this.property,
    required this.onFavoriteToggle,
    required this.onShare,
    required this.onTap,
    this.canEdit = false, // القيمة الافتراضية
    this.canDelete = false, // القيمة الافتراضية
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(locale: 'ar-EG', symbol: 'ج.م', decimalDigits: 0);
    final appProvider = Provider.of<AppProvider>(context); // للوصول لنوع الحساب

    return GestureDetector(
      onTap: () => onTap(property),
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 0),
        color: AppColors.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppColors.radius),
          side: const BorderSide(color: AppColors.border),
        ),
        elevation: 5,
        shadowColor: Colors.black.withOpacity(0.2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(AppColors.radius)),
              child: Image.network(
                property.photos.isNotEmpty ? property.photos.first : 'https://via.placeholder.com/600x400?text=No+Image', // عرض أول صورة أو placeholder
                height: 200,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 200,
                  color: AppColors.lightText.withOpacity(0.1),
                  child: const Center(
                    child: Icon(Icons.image_not_supported, color: AppColors.lightText, size: 50),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(15.0),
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
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: property.typeOfProcess == 'sale' ? AppColors.admin : AppColors.broker,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          property.typeOfProcess == 'sale' ? 'للبيع' : 'للإيجار',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // عرض العنوان ورقم المالك والجروب والمبنى للمسؤول فقط
                  // في دالة build في PropertyCard
                  if (appProvider.canViewSensitiveInfo()) ...[
                    Row(
                      children: [
                        const Icon(AppIcons.locationDot, color: AppColors.accent, size: 16),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            property.location,
                            style: const TextStyle(color: AppColors.lightText, fontSize: 14),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    if (property.ownerNumber != null && property.ownerNumber!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Row(
                          children: [
                            const Icon(Icons.person_pin, color: AppColors.lightText, size: 16),
                            const SizedBox(width: 5),
                            Text('رقم المالك: ${property.ownerNumber}',
                                style: const TextStyle(color: AppColors.lightText, fontSize: 14)),
                          ],
                        ),
                      ),
                    if (property.ownerNumber != null && property.ownerNumber!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Row(
                          children: [
                            const Icon(Icons.group, color: AppColors.lightText, size: 16),
                            const SizedBox(width: 5),
                            Text('رقم المالك: ${property.ownerNumber}',
                                style: const TextStyle(color: AppColors.lightText, fontSize: 14)),
                          ],
                        ),
                      ),
                    // if (property.building != null && property.building!.isNotEmpty)
                    //   Padding(
                    //     padding: const EdgeInsets.only(top: 4.0),
                    //     child: Row(
                    //       children: [
                    //         const Icon(Icons.business, color: AppColors.lightText, size: 16),
                    //         const SizedBox(width: 5),
                    //         Text('المبنى: ${property.building}',
                    //             style: const TextStyle(color: AppColors.lightText, fontSize: 14)),
                    //       ],
                    //     ),
                    //   ),
                    const SizedBox(height: 10),
                  ],
                  Text(
                    currencyFormatter.format(property.price),
                    style: const TextStyle(
                      color: AppColors.accent,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildFeature(AppIcons.bed, property.numOfBedrooms),
                      _buildFeature(AppIcons.bath, property.numOfBathrooms),
                      _buildFeature(Icons.square_foot_rounded, property.area.toInt()),
                    ],
                  ),
                  const Divider(color: AppColors.border, height: 25),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      IconButton(
                        icon: Icon(
                          property.isFav ? AppIcons.heartSolid : AppIcons.heart,
                          color: property.isFav ? AppColors.admin : AppColors.lightText,
                        ),
                        onPressed: () => onFavoriteToggle(property.id),
                      ),
                      IconButton(
                        icon: const Icon(AppIcons.shareNodes, color: AppColors.lightText),
                        onPressed: () => onShare(property), // تمرير الـ property object
                      ),
                      // أزرار التعديل والحذف للمسؤول والمحرر
                      if (canEdit && onEdit != null)
                        IconButton(
                          icon: const Icon(Icons.edit, color: AppColors.lightText),
                          onPressed: () => onEdit!(property.id),
                        ),
                      if (canDelete && onDelete != null)
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => onDelete!(property.id),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeature(IconData icon, int value) {
    return Row(
      children: [
        Icon(icon, color: AppColors.lightText, size: 16),
        const SizedBox(width: 5),
        Text(
          value == 0 ? '-' : '$value',
          style: const TextStyle(color: AppColors.lightText, fontSize: 14),
        ),
        const SizedBox(width: 10),
      ],
    );
  }
}

