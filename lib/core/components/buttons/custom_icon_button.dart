import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:pockaw/core/components/loading_indicators/loading_indicator.dart';
import 'package:pockaw/core/constants/app_colors.dart';
import 'package:pockaw/core/constants/app_radius.dart';

enum IconSize { large, medium, small, tiny }

class CustomIconButton extends IconButton {
  CustomIconButton(
    BuildContext context, {
    super.key,
    required GestureTapCallback super.onPressed,
    required List<List<dynamic>> icon,
    ThemeMode themeMode = ThemeMode.system,
    Color? backgroundColor,
    Color? borderColor,
    Color? color,
    String? tooltip,
    bool active = false,
    bool showBadge = false,
    bool isLoading = false,
    double padding = 6,
    IconSize iconSize = IconSize.small,
    VisualDensity visualDensity = VisualDensity.compact,
  }) : super(
         tooltip: tooltip ?? _inferSemanticLabel(context, icon),
         visualDensity: iconSize == IconSize.tiny
             ? visualDensity
             : VisualDensity.standard,
         constraints: iconSize == IconSize.tiny
             ? const BoxConstraints(minWidth: 28, minHeight: 28)
             : const BoxConstraints(minWidth: 48, minHeight: 48),
         padding: EdgeInsets.zero,
         style: IconButton.styleFrom(
           minimumSize: iconSize == IconSize.tiny
               ? const Size(28, 28)
               : const Size(48, 48),
           padding: EdgeInsets.zero,
           tapTargetSize: iconSize == IconSize.tiny
               ? MaterialTapTargetSize.shrinkWrap
               : MaterialTapTargetSize.padded,
         ),
         icon: Center(
           widthFactor: 1,
           heightFactor: 1,
           child: Container(
             padding: EdgeInsets.all(padding),
             decoration: BoxDecoration(
               color:
                   backgroundColor ??
                   (active
                       ? context.purpleBackgroundActive
                       : context.purpleBackground),
               borderRadius: BorderRadius.circular(AppRadius.radius8),
               border: Border.all(
                 color: borderColor ?? context.purpleBorderLighter,
               ),
             ),
             child: isLoading
                 ? const SizedBox.square(
                     dimension: 18,
                     child: LoadingIndicator(),
                   )
                 : Stack(
                     children: [
                       HugeIcon(
                         icon: icon,
                         color:
                             color ??
                             (active
                                 ? context.purpleIconActive
                                 : context.purpleIcon),
                         size: _getIconSize(iconSize),
                       ),
                       !showBadge
                           ? const SizedBox()
                           : Positioned(top: 2, right: 2, child: _badge()),
                     ],
                   ),
           ),
         ),
       );

  static String _inferSemanticLabel(
    BuildContext context,
    List<List<dynamic>> icon,
  ) {
    final isAr = Localizations.maybeLocaleOf(context)?.languageCode == 'ar';
    String t(String ar, String en) => isAr ? ar : en;

    if (identical(icon, HugeIcons.strokeRoundedPlusSign) ||
        identical(icon, HugeIcons.strokeRoundedAdd01)) {
      return t('إضافة', 'Add');
    }
    if (identical(icon, HugeIcons.strokeRoundedEdit02)) {
      return t('تعديل', 'Edit');
    }
    if (identical(icon, HugeIcons.strokeRoundedDelete02)) {
      return t('حذف', 'Delete');
    }
    if (identical(icon, HugeIcons.strokeRoundedFilter)) {
      return t('تصفية', 'Filter');
    }
    if (identical(icon, HugeIcons.strokeRoundedCancel01)) {
      return t('إغلاق', 'Close');
    }
    if (identical(icon, HugeIcons.strokeRoundedArrowLeft01) ||
        identical(icon, HugeIcons.strokeRoundedArrowRight01)) {
      return t('رجوع', 'Back');
    }
    if (identical(icon, HugeIcons.strokeRoundedArrowLeft02)) {
      return t('السابق', 'Previous');
    }
    if (identical(icon, HugeIcons.strokeRoundedArrowRight02)) {
      return t('التالي', 'Next');
    }
    if (identical(icon, HugeIcons.strokeRoundedNotification01)) {
      return t('الإشعارات', 'Notifications');
    }
    if (identical(icon, HugeIcons.strokeRoundedSettings01)) {
      return t('الإعدادات', 'Settings');
    }
    if (identical(icon, HugeIcons.strokeRoundedClock01)) {
      return t('السجل', 'History');
    }
    if (identical(icon, HugeIcons.strokeRoundedPin) ||
        identical(icon, HugeIcons.strokeRoundedPinOff)) {
      return t('تثبيت', 'Pin');
    }
    if (identical(icon, HugeIcons.strokeRoundedMoon02) ||
        identical(icon, HugeIcons.strokeRoundedSun01)) {
      return t('تبديل المظهر', 'Toggle theme');
    }
    if (identical(icon, HugeIcons.strokeRoundedDatabaseImport)) {
      return t('استعادة البيانات', 'Restore backup');
    }
    if (identical(icon, HugeIcons.strokeRoundedAlertDiamond)) {
      return t('سجل التشخيص', 'Diagnostic logs');
    }
    return t('زر إجراء', 'Action button');
  }

  static double _getIconSize(IconSize size) => switch (size) {
    IconSize.large => 26,
    IconSize.medium => 22,
    IconSize.small => 18,
    IconSize.tiny => 12,
  };

  static Widget _badge() => Container(
    width: 6,
    height: 6,
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      color: AppColors.red,
    ),
  );
}
