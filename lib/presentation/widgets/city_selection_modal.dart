// File: lib/presentation/widgets/city_selection_modal.dart
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart'; // تأكد من المسار الصحيح
import '../../core/constants/app_icons.dart'; // استيراد الأيقونات
import '../../core/constants/app_strings.dart'; // New: Import AppStrings

class CitySelectionModal extends StatelessWidget {
  final Function(String, String) onCitySelected;

  const CitySelectionModal({Key? key, required this.onCitySelected}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> cities = const [ // استخدم const هنا لأن القائمة ثابتة
      {'name': AppStrings.allCities, 'value': 'all', 'icon': AppIcons.globe},
      {'name': AppStrings.madinaty, 'value': 'madinaty', 'icon': AppIcons.building},
      {'name': AppStrings.noorCity, 'value': 'noor', 'icon': AppIcons.lightbulb},
      {'name': AppStrings.tagamo5, 'value': 'tagamo5', 'icon': AppIcons.city},
      {'name': AppStrings.capitalCity, 'value': 'capital', 'icon': AppIcons.landmark},
      {'name': AppStrings.rehab, 'value': 'rehab', 'icon': AppIcons.tree},
      {'name': AppStrings.northCoast, 'value': 'north-coast', 'icon': AppIcons.umbrellaBeach}, // Changed icon to umbrellaBeach
    ];

    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppColors.radius)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              icon: const Icon(Icons.close, color: AppColors.text),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          Text(
            AppStrings.selectCity,
            style: const TextStyle(
              color: AppColors.accent,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(), // لمنع التمرير المزدوج
            itemCount: cities.length,
            itemBuilder: (context, index) {
              final city = cities[index];
              return InkWell(
                onTap: () {
                  onCitySelected(city['name'] as String, city['value'] as String);
                  Navigator.pop(context);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10.0),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.accent.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(city['icon'] as IconData, color: AppColors.accent, size: 20),
                      ),
                      const SizedBox(width: 15),
                      Text(
                        city['name'] as String,
                        style: const TextStyle(
                          color: AppColors.text,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}