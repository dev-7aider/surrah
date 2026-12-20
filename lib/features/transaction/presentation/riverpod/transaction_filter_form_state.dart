import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:pockaw/core/extensions/date_time_extension.dart';
import 'package:pockaw/core/extensions/double_extension.dart';
import 'package:pockaw/core/extensions/string_extension.dart';
import 'package:pockaw/core/utils/logger.dart';
import 'package:pockaw/features/category/data/model/category_model.dart';
import 'package:pockaw/features/transaction/data/model/transaction_filter_model.dart';
import 'package:pockaw/features/transaction/data/model/transaction_model.dart';
import 'package:pockaw/features/transaction/presentation/riverpod/date_picker_provider.dart';
import 'package:pockaw/features/transaction/presentation/riverpod/transaction_providers.dart';
import 'package:pockaw/features/category/data/repositories/category_repo.dart'
    as category_repository;

class TransactionFilterFormState {
  final TextEditingController keywordController;
  final TextEditingController minAmountController;
  final TextEditingController maxAmountController;
  final TextEditingController notesController;
  final TextEditingController categoryController;
  final TextEditingController dateFieldController;
  final ValueNotifier<TransactionType> selectedTransactionType;
  final ValueNotifier<CategoryModel?> selectedCategory;

  TransactionFilterFormState({
    required this.keywordController,
    required this.minAmountController,
    required this.maxAmountController,
    required this.notesController,
    required this.categoryController,
    required this.dateFieldController,
    required this.selectedTransactionType,
    required this.selectedCategory,
  });

  static String formatCategoryText(BuildContext context, CategoryModel? cat) {
    if (cat == null) return '';

    if (cat.parentId != null) {
      // It's a subcategory, find its parent to display "Parent • Sub"
      final parent = category_repository.categories
          .where((parentCat) => parentCat.id == cat.parentId)
          .firstOrNull;
      if (parent != null) {
        return '${parent.getLocalizedTitle(context)} • ${cat.getLocalizedTitle(context)}';
      }
    }
    return cat.getLocalizedTitle(context);
  }

  String getCategoryText(BuildContext context) {
    return formatCategoryText(context, selectedCategory.value);
  }

  void onTypeSelected(TransactionType type) {
    selectedTransactionType.value = type;
  }

  void applyFilter(WidgetRef ref, BuildContext context) {
    // Use filterDatePickerProvider for date range
    final dateRange = ref.read(filterDatePickerProvider);
    final dateStart = dateRange[0];
    final dateEnd = dateRange[1];

    final filter = TransactionFilter(
      keyword: keywordController.text.isNotEmpty
          ? keywordController.text
          : null,
      minAmount: minAmountController.text.isNotEmpty
          ? minAmountController.text.takeNumericAsDouble()
          : null,
      maxAmount: maxAmountController.text.isNotEmpty
          ? maxAmountController.text.takeNumericAsDouble()
          : null,
      notes: notesController.text.isNotEmpty ? notesController.text : null,
      category: selectedCategory.value,
      transactionType: selectedTransactionType.value,
      dateStart: dateStart?.toMidnightStart,
      dateEnd: dateEnd?.toMidnightEnd,
    );

    ref.read(transactionFilterProvider.notifier).setFilter(filter);
    Log.d(filter.toJson(), label: 'applied filters');
    context.pop();
  }

  void reset(WidgetRef ref) {
    keywordController.clear();
    minAmountController.clear();
    maxAmountController.clear();
    notesController.clear();
    categoryController.clear();
    dateFieldController.clear();
    selectedTransactionType.value = TransactionType.expense;
    selectedCategory.value = null;
    // Reset date picker provider as well
    ref.read(filterDatePickerProvider.notifier).setRange([
      DateTime.now().subtract(const Duration(days: 5)),
      DateTime.now(),
    ]);
  }

  void dispose() {
    keywordController.dispose();
    minAmountController.dispose();
    notesController.dispose();
    categoryController.dispose();
    selectedTransactionType.dispose();
    selectedCategory.dispose();
  }
}

TransactionFilterFormState useTransactionFilterFormState({
  required BuildContext context,
  required WidgetRef ref,
  TransactionFilter? initialFilter,
}) {
  final keywordController = useTextEditingController(
    text: initialFilter?.keyword ?? '',
  );
  final minAmountController = useTextEditingController(
    text: initialFilter?.minAmount?.toPriceFormat() ?? '',
  );
  final maxAmountController = useTextEditingController(
    text: initialFilter?.maxAmount?.toPriceFormat() ?? '',
  );
  final notesController = useTextEditingController(
    text: initialFilter?.notes ?? '',
  );
  final categoryController = useTextEditingController(
    text: TransactionFilterFormState.formatCategoryText(
      context,
      initialFilter?.category,
    ),
  );
  final dateFieldController = useTextEditingController();

  final selectedTransactionType = useState<TransactionType>(
    initialFilter?.transactionType ?? TransactionType.expense,
  );
  final selectedCategory = useState<CategoryModel?>(initialFilter?.category);

  // Sync date picker provider when reopening an active filter with dates
  useEffect(() {
    if (initialFilter?.dateStart != null && initialFilter?.dateEnd != null) {
      Future.microtask(() {
        ref.read(filterDatePickerProvider.notifier).setRange([
          initialFilter!.dateStart,
          initialFilter.dateEnd,
        ]);
      });
    }
    return null;
  }, [initialFilter?.dateStart, initialFilter?.dateEnd]);

  return TransactionFilterFormState(
    keywordController: keywordController,
    minAmountController: minAmountController,
    maxAmountController: maxAmountController,
    notesController: notesController,
    categoryController: categoryController,
    dateFieldController: dateFieldController,
    selectedTransactionType: selectedTransactionType,
    selectedCategory: selectedCategory,
  );
}
