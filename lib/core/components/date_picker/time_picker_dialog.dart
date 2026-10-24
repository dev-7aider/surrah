import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pockaw/core/components/bottom_sheets/custom_bottom_sheet.dart';
import 'package:pockaw/core/components/buttons/primary_button.dart';
import 'package:pockaw/core/constants/app_colors.dart';
import 'package:pockaw/core/constants/app_spacing.dart';
import 'package:pockaw/core/constants/app_text_styles.dart';
import 'package:pockaw/core/extensions/text_style_extensions.dart';
import 'package:pockaw/l10n/app_localizations.dart';

class CustomTimePickerDialog extends StatefulWidget {
  final String title;
  final TimeOfDay? initialTime;
  final ValueChanged<TimeOfDay>? onTimeChanged;

  const CustomTimePickerDialog({
    super.key,
    this.title = '',
    this.initialTime,
    this.onTimeChanged,
  });

  @override
  State<CustomTimePickerDialog> createState() => _CustomTimePickerDialogState();
}

class _CustomTimePickerDialogState extends State<CustomTimePickerDialog> {
  late TimeOfDay _selectedTime;

  @override
  void initState() {
    super.initState();
    _selectedTime = widget.initialTime ?? TimeOfDay.now();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();
    final initialDateTime = DateTime(
      now.year,
      now.month,
      now.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    return CustomBottomSheet(
      title: widget.title.isEmpty ? l10n.time : widget.title,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.spacing24,
        children: [
          SizedBox(
            height: 200,
            child: CupertinoTheme(
              data: CupertinoThemeData(
                textTheme: CupertinoTextThemeData(
                  dateTimePickerTextStyle: AppTextStyles.body1.bold.copyWith(
                    color: context.colors.onSurface,
                  ),
                ),
              ),
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.time,
                initialDateTime: initialDateTime,
                use24hFormat: MediaQuery.alwaysUse24HourFormatOf(context),
                onDateTimeChanged: (DateTime newDateTime) {
                  final newTime = TimeOfDay.fromDateTime(newDateTime);
                  setState(() {
                    _selectedTime = newTime;
                  });
                  widget.onTimeChanged?.call(newTime);
                },
              ),
            ),
          ),
          PrimaryButton(
            label: l10n.confirm,
            onPressed: () {
              context.pop(_selectedTime);
            },
          ),
        ],
      ),
    );
  }
}
