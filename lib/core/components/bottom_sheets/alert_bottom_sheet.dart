import 'package:flutter/widgets.dart';
import 'package:pockaw/core/components/bottom_sheets/custom_bottom_sheet.dart';
import 'package:pockaw/core/components/buttons/button_state.dart';
import 'package:pockaw/core/components/buttons/primary_button.dart';
import 'package:pockaw/core/constants/app_spacing.dart';

class AlertBottomSheet extends StatelessWidget {
  final BuildContext? context;
  final String title;
  final Widget content;
  final bool showCancelButton;
  final String? confirmText;
  final String? cancelText;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;

  const AlertBottomSheet({
    super.key,
    required this.title,
    required this.content,
    this.context,
    this.showCancelButton = true,
    this.confirmText,
    this.cancelText,
    this.onConfirm,
    this.onCancel,
  });

  @override
  Widget build(BuildContext sheetContext) {
    final isArabic =
        Localizations.maybeLocaleOf(sheetContext)?.languageCode == 'ar';
    final effectiveCancelText =
        cancelText ?? (isArabic ? 'إلغاء' : 'Cancel');
    final effectiveConfirmText =
        confirmText ?? (isArabic ? 'نعم' : 'Yes');

    return CustomBottomSheet(
      title: title,
      child: Column(
        spacing: AppSpacing.spacing32,
        children: [
          content,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: AppSpacing.spacing12,
            children: [
              if (showCancelButton)
                Expanded(
                  child: PrimaryButton(
                    label: effectiveCancelText,
                    isOutlined: true,
                    state: ButtonState.outlinedActive,
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      onCancel?.call();
                    },
                  ),
                ),
              Expanded(
                child: PrimaryButton(
                  label: effectiveConfirmText,
                  onPressed: onConfirm,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
