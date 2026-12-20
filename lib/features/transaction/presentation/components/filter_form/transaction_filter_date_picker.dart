import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:pockaw/core/components/date_picker/custom_date_picker.dart';
import 'package:pockaw/core/components/form_fields/custom_select_field.dart';
import 'package:pockaw/core/extensions/date_time_extension.dart';
import 'package:pockaw/core/utils/logger.dart';
import 'package:pockaw/features/transaction/presentation/riverpod/date_picker_provider.dart';

class TransactionFilterDatePicker extends HookConsumerWidget {
  final TextEditingController controller;
  const TransactionFilterDatePicker({super.key, required this.controller});

  @override
  Widget build(BuildContext context, ref) {
    final selectedDateRange = ref.watch(filterDatePickerProvider);
    final selectedDateNotifier = ref.read(filterDatePickerProvider.notifier);
    final localeCode = Localizations.localeOf(context).languageCode;
    final isAr = localeCode == 'ar';

    String formatRange(List<DateTime?> range) {
      if (range.isEmpty) return '';
      final start = range.first?.toRelativeDayFormatted(context: context);
      final end = range.last?.toRelativeDayFormatted(context: context);
      if (start == null && end == null) return '';
      if (start != null && end != null && start != end) {
        return '$start - $end';
      }
      return start ?? end ?? '';
    }

    final formattedRange = formatRange(selectedDateRange);

    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted && controller.text != formattedRange) {
          controller.text = formattedRange;
        }
      });
      return null;
    }, [formattedRange]);

    return CustomSelectField(
      context: context,
      controller: controller,
      label: isAr ? 'تحديد نطاق التاريخ' : 'Set a date range',
      hint: isAr ? 'اختر نطاق التاريخ' : 'Select date range',
      onTap: () async {
        var range = await CustomDatePicker.selectDateRange(
          context,
          selectedDateRange,
        );

        if (range != null && context.mounted) {
          selectedDateNotifier.setRange(range);
          Log.d(range, label: 'selected date');
          controller.text = formatRange(range);
        }
      },
    );
  }
}
