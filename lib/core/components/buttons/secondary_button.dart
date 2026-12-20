import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:pockaw/core/components/loading_indicators/loading_indicator.dart';
import 'package:pockaw/core/constants/app_colors.dart';
import 'package:pockaw/core/constants/app_radius.dart';
import 'package:pockaw/core/constants/app_spacing.dart';
import 'package:pockaw/core/constants/app_text_styles.dart';
import 'package:pockaw/core/extensions/text_style_extensions.dart';

class SecondaryButton extends OutlinedButton {
  SecondaryButton({
    super.key,
    required BuildContext context,
    required super.onPressed,
    String? label,
    List<List<dynamic>>? icon,
    bool isLoading = false,
  }) : super(
         style: OutlinedButton.styleFrom(
           backgroundColor: context.purpleBackground,
           side: BorderSide(color: context.purpleBorderLighter),
           shape: RoundedRectangleBorder(
             borderRadius: BorderRadius.circular(AppRadius.radius12),
           ),
           padding: const EdgeInsets.symmetric(
             vertical: 10,
             horizontal: AppSpacing.spacing16,
           ),
           minimumSize: const Size(0, 44),
           tapTargetSize: MaterialTapTargetSize.shrinkWrap,
         ),
         child: isLoading
             ? const SizedBox.square(dimension: 18, child: LoadingIndicator())
             : Row(
                 mainAxisAlignment: MainAxisAlignment.center,
                 children: [
                   if (icon != null)
                     HugeIcon(
                       icon: icon,
                       size: 19,
                       color: context.purpleIcon,
                     ),
                   if (label != null) const Gap(AppSpacing.spacing8),
                   if (label != null)
                     Flexible(
                       child: FittedBox(
                         fit: BoxFit.scaleDown,
                         child: Padding(
                           padding: const EdgeInsets.only(top: 1),
                           child: Text(
                             label,
                             style: AppTextStyles.body3.semibold.copyWith(
                               color: context.secondaryText,
                             ),
                             maxLines: 1,
                           ),
                         ),
                       ),
                     ),
                 ],
               ),
       );
}
