// File: lib/presentation/widgets/custom_modal.dart
import 'package:flutter/material.dart';
import 'package:orca/core/constants/app_colors.dart'; // تأكد من المسار

class CustomModal extends StatelessWidget {
  final String title;
  final Widget content;
  final VoidCallback? onClose;
  final Color backgroundColor;
  final bool isDismissible;
  final double? maxWidth; // جديد: لإدارة أقصى عرض للنافذة

  const CustomModal({
    super.key,
    required this.title,
    required this.content,
    this.onClose,
    this.backgroundColor = AppColors.primary, // استخدم AppColors
    this.isDismissible = true,
    this.maxWidth = 450, // قيمة افتراضية
  });

  @override
  Widget build(BuildContext context) {
    return Material( // استخدم Material لجعلها تتوافق مع تصميم Flutter
      type: MaterialType.transparency, // لكي تكون الخلفية شفافة
      child: InkWell( // للسماح بالإغلاق بالنقر خارج النافذة
        onTap: isDismissible ? onClose : null,
        child: Container(
          color: Colors.black54, // طبقة شفافة فوق المحتوى
          child: Center(
            child: ConstrainedBox( // جديد: للتحكم في أقصى عرض
              constraints: BoxConstraints(maxWidth: maxWidth!),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.all(20.0), // استخدم const
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(AppColors.radius), // افترض وجود radius في AppColors
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: AppColors.accent,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (onClose != null)
                          IconButton(
                            icon: const Icon(Icons.close, color: AppColors.text),
                            onPressed: onClose,
                          ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    Flexible( // استخدم Flexible لمنع تجاوز المحتوى
                        child: content
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}