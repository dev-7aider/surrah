import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:pockaw/core/components/bottom_sheets/alert_bottom_sheet.dart';
import 'package:pockaw/core/components/buttons/custom_icon_button.dart';
import 'package:pockaw/core/components/buttons/primary_button.dart';
import 'package:pockaw/core/components/date_picker/custom_date_picker.dart';
import 'package:pockaw/core/components/dialogs/toast.dart';
import 'package:pockaw/core/components/form_fields/custom_numeric_field.dart';
import 'package:pockaw/core/components/form_fields/custom_select_field.dart';
import 'package:pockaw/core/components/form_fields/custom_text_field.dart';
import 'package:pockaw/core/components/scaffolds/custom_scaffold.dart';
import 'package:pockaw/core/constants/app_colors.dart';
import 'package:pockaw/core/constants/app_radius.dart';
import 'package:pockaw/core/constants/app_spacing.dart';
import 'package:pockaw/core/constants/app_text_styles.dart';
import 'package:pockaw/core/database/database_provider.dart';
import 'package:pockaw/core/database/pockaw_database.dart';
import 'package:pockaw/core/database/tables/category_table.dart';
import 'package:pockaw/core/database/tables/wallet_table.dart';
import 'package:pockaw/core/extensions/date_time_extension.dart';
import 'package:pockaw/core/extensions/double_extension.dart';
import 'package:pockaw/core/extensions/popup_extension.dart';
import 'package:pockaw/core/extensions/string_extension.dart';
import 'package:pockaw/core/extensions/text_style_extensions.dart';
import 'package:pockaw/core/services/notification_service/notification_service.dart';
import 'package:pockaw/features/category/data/model/category_model.dart';
import 'package:pockaw/features/category_picker/presentation/screens/category_picker_screen.dart';
import 'package:pockaw/features/subscriptions/data/enum/subscription_cycle.dart';
import 'package:pockaw/features/subscriptions/data/enum/subscription_status.dart';
import 'package:pockaw/features/subscriptions/data/model/subscription_model.dart';
import 'package:pockaw/features/subscriptions/data/model/subscription_preset.dart';
import 'package:pockaw/features/subscriptions/presentation/riverpod/subscription_providers.dart';
import 'package:pockaw/features/transaction/data/model/transaction_model.dart';
import 'package:pockaw/features/wallet/data/model/wallet_model.dart';
import 'package:pockaw/features/wallet/riverpod/wallet_providers.dart';
import 'package:pockaw/features/wallet_switcher/presentation/components/wallet_picker_bottom_sheet.dart';
import 'package:pockaw/l10n/app_localizations.dart';
import 'package:toastification/toastification.dart';

class SubscriptionFormScreen extends HookConsumerWidget {
  final int? subscriptionId;

  const SubscriptionFormScreen({super.key, this.subscriptionId});

  static const List<int> _reminderDayOptions = [0, 1, 2, 3, 7, 14];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final isArabic = locale == 'ar';
    String t(String a, String e) => isArabic ? a : e;
    final isEditing = subscriptionId != null;

    final subAsync = isEditing
        ? ref.watch(subscriptionDetailsProvider(subscriptionId!))
        : null;
    final activeWallet = ref.watch(activeWalletProvider).asData?.value;

    final formKey = useMemoized(() => GlobalKey<FormState>());
    final titleController = useTextEditingController();
    final providerController = useTextEditingController();
    final amountController = useTextEditingController();
    final startDateController = useTextEditingController();
    final endDateController = useTextEditingController();
    final walletController = useTextEditingController();
    final categoryController = useTextEditingController();
    final notesController = useTextEditingController();

    final initialStart = useMemoized(() => DateTime.now());
    final selectedCycle = useState(SubscriptionCycle.monthly);
    final startDate = useState<DateTime>(initialStart);
    final endDate = useState<DateTime>(
      SubscriptionCycle.monthly.addCycle(initialStart),
    );
    final customEndDatePicked = useState<bool>(false);
    final selectedIconKey = useState<String>('repeat');
    final reminderEnabled = useState<bool>(true);
    final remindBeforeDays = useState<int>(3);
    final autoRenew = useState<bool>(true);
    final deductFirstPayment = useState<bool>(false);
    final selectedWallet = useState<WalletModel?>(null);
    final selectedCategory = useState<CategoryModel?>(null);
    final initializedEdit = useState<bool>(false);

    useEffect(() {
      if (!isEditing) {
        startDateController.text = startDate.value.toDayShortMonthYear(locale);
        endDateController.text = endDate.value.toDayShortMonthYear(locale);
      }
      return null;
    }, [locale]);

    useEffect(() {
      if (selectedWallet.value == null && activeWallet != null && !isEditing) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (selectedWallet.value == null) {
            selectedWallet.value = activeWallet;
            walletController.text = activeWallet.name;
          }
        });
      }
      return null;
    }, [activeWallet]);

    useEffect(() {
      if (isEditing &&
          !initializedEdit.value &&
          subAsync is AsyncData<SubscriptionModel?>) {
        final existing = subAsync.value;
        if (existing != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            initializedEdit.value = true;
            titleController.text = existing.title;
            providerController.text = existing.providerName ?? '';
            amountController.text = existing.amount.toPriceFormat();
            selectedCycle.value = existing.cycle;
            startDate.value = existing.startDate;
            endDate.value = existing.endDate;
            customEndDatePicked.value = true;
            startDateController.text =
                existing.startDate.toDayShortMonthYear(locale);
            endDateController.text =
                existing.endDate.toDayShortMonthYear(locale);
            selectedIconKey.value = existing.iconKey;
            reminderEnabled.value = existing.reminderEnabled;
            remindBeforeDays.value = existing.remindBeforeDays;
            autoRenew.value = existing.autoRenew;
            selectedWallet.value = existing.wallet;
            walletController.text = existing.wallet?.name ?? '';
            selectedCategory.value = existing.category;
            categoryController.text =
                existing.category?.getLocalizedTitle(context) ?? '';
            notesController.text = existing.notes ?? '';
          });
        }
      }
      return null;
    }, [isEditing, subAsync]);

    void updateAutoEndDate(DateTime newStart, SubscriptionCycle newCycle) {
      if (!customEndDatePicked.value) {
        final computed = newCycle.addCycle(newStart);
        endDate.value = computed;
        endDateController.text = computed.toDayShortMonthYear(locale);
      }
    }

    String reminderOptionLabel(int days) {
      if (days == 0) return t('نفس اليوم', 'Same day');
      if (days == 1) return t('قبل يوم', '1 day before');
      if (days == 2) return t('قبل يومين', '2 days before');
      if (days == 7) return t('قبل أسبوع', '1 week before');
      if (days == 14) return t('قبل أسبوعين', '2 weeks before');
      return t('قبل $days أيام', '$days days before');
    }

    Future<void> saveSubscription() async {
      if (!(formKey.currentState?.validate() ?? false)) return;

      final title = titleController.text.trim();
      if (title.isEmpty) {
        Toast.show(
          t('يرجى إدخال اسم الاشتراك', 'Please enter subscription name'),
          type: ToastificationType.warning,
        );
        return;
      }

      final amount = amountController.text.takeNumericAsDouble();
      if (amount <= 0) {
        Toast.show(
          t('يرجى إدخال مبلغ صحيح', 'Please enter a valid amount'),
          type: ToastificationType.warning,
        );
        return;
      }

      if (endDate.value.isBefore(
        DateTime(
          startDate.value.year,
          startDate.value.month,
          startDate.value.day,
        ),
      )) {
        Toast.show(
          t(
            'تاريخ الانتهاء لا يمكن أن يكون قبل تاريخ البدء',
            'End date cannot be before start date',
          ),
          type: ToastificationType.warning,
        );
        return;
      }

      final db = ref.read(databaseProvider);
      var walletToUse = selectedWallet.value ?? activeWallet;
      if (walletToUse == null) {
        final wallets = await db.walletDao.getAllWallets();
        if (wallets.isNotEmpty) {
          walletToUse = wallets.first.toModel();
        }
      }

      final currencyCode = walletToUse?.currency ?? 'IQD';
      final dao = ref.read(subscriptionDaoProvider);
      final existing = subAsync?.value;

      try {
        if (reminderEnabled.value) {
          await NotificationService.requestPermission();
        }
        if (isEditing && existing != null) {
          await dao.updateSubscription(
            SubscriptionsCompanion(
              id: drift.Value(subscriptionId!),
              title: drift.Value(title),
              providerName: drift.Value(
                providerController.text.trim().isEmpty
                    ? null
                    : providerController.text.trim(),
              ),
              amount: drift.Value(amount),
              currency: drift.Value(currencyCode),
              cycle: drift.Value(selectedCycle.value.dbValue),
              startDate: drift.Value(startDate.value),
              endDate: drift.Value(endDate.value),
              remindBeforeDays: drift.Value(remindBeforeDays.value),
              reminderEnabled: drift.Value(reminderEnabled.value),
              autoRenew: drift.Value(autoRenew.value),
              status: drift.Value(existing.status.dbValue),
              walletId: drift.Value(walletToUse?.id),
              categoryId: drift.Value(selectedCategory.value?.id),
              iconKey: drift.Value(selectedIconKey.value),
              notes: drift.Value(
                notesController.text.trim().isEmpty
                    ? null
                    : notesController.text.trim(),
              ),
              totalPaidCount: drift.Value(existing.totalPaidCount),
              lastPaidAt: drift.Value(existing.lastPaidAt),
              createdAt: drift.Value(existing.createdAt),
            ),
          );
          Toast.show(
            t('تم تحديث الاشتراك بنجاح', 'Subscription updated'),
            type: ToastificationType.success,
          );
        } else {
          final paidNow = deductFirstPayment.value;
          await dao.insertSubscription(
            SubscriptionsCompanion(
              title: drift.Value(title),
              providerName: drift.Value(
                providerController.text.trim().isEmpty
                    ? null
                    : providerController.text.trim(),
              ),
              amount: drift.Value(amount),
              currency: drift.Value(currencyCode),
              cycle: drift.Value(selectedCycle.value.dbValue),
              startDate: drift.Value(startDate.value),
              endDate: drift.Value(endDate.value),
              remindBeforeDays: drift.Value(remindBeforeDays.value),
              reminderEnabled: drift.Value(reminderEnabled.value),
              autoRenew: drift.Value(autoRenew.value),
              status: drift.Value(SubscriptionStatus.active.dbValue),
              walletId: drift.Value(walletToUse?.id),
              categoryId: drift.Value(selectedCategory.value?.id),
              iconKey: drift.Value(selectedIconKey.value),
              notes: drift.Value(
                notesController.text.trim().isEmpty
                    ? null
                    : notesController.text.trim(),
              ),
              totalPaidCount: drift.Value(paidNow ? 1 : 0),
              lastPaidAt: drift.Value(paidNow ? DateTime.now() : null),
              createdAt: drift.Value(DateTime.now()),
            ),
          );

          if (paidNow && walletToUse != null) {
            final updatedWallet = walletToUse.copyWith(
              balance: walletToUse.balance - amount,
            );
            await db.walletDao.updateWallet(updatedWallet);
            if (activeWallet?.id == updatedWallet.id) {
              ref
                  .read(activeWalletProvider.notifier)
                  .setActiveWallet(updatedWallet);
            }

            CategoryModel? categoryToUse = selectedCategory.value;
            if (categoryToUse == null) {
              final categories = await db.categoryDao.getAllCategories();
              if (categories.isNotEmpty) {
                categoryToUse = categories.first.toModel();
              }
            }
            if (categoryToUse != null) {
              await db.transactionDao.addTransaction(
                TransactionModel(
                  transactionType: TransactionType.expense,
                  amount: amount,
                  date: DateTime.now(),
                  title: '${t('اشتراك', 'Subscription')} - $title',
                  category: categoryToUse,
                  wallet: updatedWallet,
                  notes: notesController.text.trim().isEmpty
                      ? null
                      : notesController.text.trim(),
                ),
              );
            }
          }

          Toast.show(
            t('تمت إضافة الاشتراك بنجاح', 'Subscription added'),
            type: ToastificationType.success,
          );
        }

        if (context.mounted) context.pop();
      } catch (e) {
        Toast.show('Error: $e', type: ToastificationType.error);
      }
    }

    return CustomScaffold(
      title: isEditing
          ? t('تعديل الاشتراك', 'Edit Subscription')
          : t('إضافة اشتراك جديد', 'New Subscription'),
      showBackButton: true,
      showBalance: false,
      actions: [
        if (isEditing)
          CustomIconButton(
            context,
            onPressed: () {
              context.openBottomSheet(
                child: AlertBottomSheet(
                  title: t('حذف الاشتراك', 'Delete Subscription'),
                  content: Text(
                    t(
                      'هل أنت متأكد من حذف هذا الاشتراك؟',
                      'Are you sure you want to delete this subscription?',
                    ),
                    style: AppTextStyles.body3,
                  ),
                  onConfirm: () async {
                    context.pop();
                    context.pop();
                    if (context.canPop()) context.pop();
                    await ref
                        .read(subscriptionDaoProvider)
                        .deleteSubscription(subscriptionId!);
                    Toast.show(
                      t('تم حذف الاشتراك', 'Subscription deleted'),
                      type: ToastificationType.info,
                    );
                  },
                ),
              );
            },
            icon: HugeIcons.strokeRoundedDelete02,
            themeMode: context.themeMode,
          ),
      ],
      body: Stack(
        fit: StackFit.expand,
        children: [
          Form(
            key: formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.spacing16,
                AppSpacing.spacing12,
                AppSpacing.spacing16,
                110,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.spacing16,
                children: [
                  // 1. Quick Popular Services Bar (for fast creation)
                  if (!isEditing)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t('اختيار سريع', 'Quick Pick'),
                          style: AppTextStyles.body4.bold,
                        ),
                        const Gap(AppSpacing.spacing8),
                        SizedBox(
                          height: 36,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: SubscriptionPreset.popularServices.length,
                            separatorBuilder: (_, _) =>
                                const Gap(AppSpacing.spacing8),
                            itemBuilder: (context, index) {
                              final preset =
                                  SubscriptionPreset.popularServices[index];
                              final isMatch =
                                  titleController.text == preset.title;
                              return InkWell(
                                onTap: () {
                                  titleController.text = preset.title;
                                  selectedIconKey.value = preset.iconKey;
                                },
                                borderRadius: BorderRadius.circular(
                                  AppRadius.radiusFull,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.spacing12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isMatch
                                        ? AppColors.primary
                                        : context.secondaryBackground,
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.radiusFull,
                                    ),
                                    border: Border.all(
                                      color: isMatch
                                          ? AppColors.primary
                                          : context.secondaryBorderLighter,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      HugeIcon(
                                        icon: SubscriptionPreset.iconForKey(
                                          preset.iconKey,
                                        ),
                                        size: 14,
                                        color: isMatch
                                            ? Colors.white
                                            : context.purpleIcon,
                                      ),
                                      const Gap(AppSpacing.spacing4),
                                      Text(
                                        preset.title,
                                        style: AppTextStyles.body5.bold.copyWith(
                                          color: isMatch
                                              ? Colors.white
                                              : context.colors.onSurface,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),

                  // 2. Icon Category Selector
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t('أيقونة ونوع الخدمة', 'Service Icon'),
                        style: AppTextStyles.body4.bold,
                      ),
                      const Gap(AppSpacing.spacing8),
                      SizedBox(
                        height: 46,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: SubscriptionPreset.presets.length,
                          separatorBuilder: (_, _) =>
                              const Gap(AppSpacing.spacing8),
                          itemBuilder: (context, index) {
                            final item = SubscriptionPreset.presets[index];
                            final selected = selectedIconKey.value == item.key;
                            return InkWell(
                              onTap: () => selectedIconKey.value = item.key,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.radius12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.spacing12,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? context.purpleBackground
                                      : context.secondaryBackground,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.radius12),
                                  border: Border.all(
                                    color: selected
                                        ? AppColors.primary
                                        : context.secondaryBorderLighter,
                                    width: selected ? 1.5 : 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    HugeIcon(
                                      icon: item.icon,
                                      size: 18,
                                      color: selected
                                          ? AppColors.primary
                                          : context.secondaryText,
                                    ),
                                    const Gap(AppSpacing.spacing8),
                                    Text(
                                      item.label(isArabic: isArabic),
                                      style: AppTextStyles.body5.bold.copyWith(
                                        color: selected
                                            ? AppColors.primary
                                            : context.colors.onSurface,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),

                  // 3. Name, Plan & Amount
                  CustomTextField(
                    controller: titleController,
                    label: t('اسم الاشتراك', 'Subscription Name'),
                    hint: t('مثال: Netflix، إنترنت، نادي رياضي...', 'e.g. Netflix, Gym, Internet...'),
                    prefixIcon: SubscriptionPreset.iconForKey(
                      selectedIconKey.value,
                    ),
                    isRequired: true,
                  ),
                  CustomTextField(
                    controller: providerController,
                    label: t('الخطة أو المزود (اختياري)', 'Plan or Provider (Optional)'),
                    hint: t('مثال: الخطة العائلية / 4K', 'e.g. Family Plan / Pro'),
                    prefixIcon: HugeIcons.strokeRoundedTag01,
                  ),
                  CustomNumericField(
                    controller: amountController,
                    label: l10n.amount,
                    hint: '15,000',
                    icon: HugeIcons.strokeRoundedCoins01,
                    appendCurrencySymbolToHint: true,
                    isRequired: true,
                  ),

                  // 4. Billing Cycle Selector (Daily, Weekly, Monthly, Quarterly, Semi-Annual, Yearly)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t('دورة الاشتراك', 'Billing Cycle'),
                        style: AppTextStyles.body3.bold,
                      ),
                      const Gap(AppSpacing.spacing8),
                      Wrap(
                        spacing: AppSpacing.spacing8,
                        runSpacing: AppSpacing.spacing8,
                        children: SubscriptionCycle.values.map((cycle) {
                          final isSelected = selectedCycle.value == cycle;
                          return ChoiceChip(
                            label: Text(
                              cycle.label(isArabic: isArabic),
                              style: AppTextStyles.body4.copyWith(
                                fontWeight: FontWeight.bold,
                                color: isSelected
                                    ? Colors.white
                                    : context.colors.onSurface,
                              ),
                            ),
                            selected: isSelected,
                            onSelected: (_) {
                              selectedCycle.value = cycle;
                              customEndDatePicked.value = false;
                              updateAutoEndDate(startDate.value, cycle);
                            },
                            selectedColor: AppColors.primary,
                            backgroundColor: context.secondaryBackground,
                            showCheckmark: false,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(AppRadius.radius12),
                              side: BorderSide(
                                color: isSelected
                                    ? AppColors.primary
                                    : context.secondaryBorderLighter,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),

                  // 5. Start Date & End Date
                  CustomSelectField(
                    context: context,
                    controller: startDateController,
                    label: t('تاريخ بدء الاشتراك', 'Start Date'),
                    hint: t('اختر تاريخ البدء', 'Select start date'),
                    prefixIcon: HugeIcons.strokeRoundedCalendar01,
                    isRequired: true,
                    onTap: () async {
                      final picked = await CustomDatePicker.selectSingleDate(
                        context,
                        title: t('تاريخ بدء الاشتراك', 'Start Date'),
                        selectedDate: startDate.value,
                      );
                      if (picked != null) {
                        startDate.value = picked;
                        startDateController.text =
                            picked.toDayShortMonthYear(locale);
                        updateAutoEndDate(picked, selectedCycle.value);
                      }
                    },
                  ),
                  CustomSelectField(
                    context: context,
                    controller: endDateController,
                    label: t('تاريخ انتهاء الاشتراك', 'End / Renewal Date'),
                    hint: t('اختر تاريخ الانتهاء', 'Select end date'),
                    prefixIcon: HugeIcons.strokeRoundedCalendar03,
                    isRequired: true,
                    onTap: () async {
                      final picked = await CustomDatePicker.selectSingleDate(
                        context,
                        title: t(
                          'تاريخ انتهاء الاشتراك',
                          'End / Renewal Date',
                        ),
                        selectedDate: endDate.value,
                      );
                      if (picked != null) {
                        customEndDatePicked.value = true;
                        endDate.value = picked;
                        endDateController.text =
                            picked.toDayShortMonthYear(locale);
                      }
                    },
                  ),

                  // 6. Notification Reminder Before Expiry
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.spacing12),
                    decoration: BoxDecoration(
                      color: context.secondaryBackground,
                      borderRadius: BorderRadius.circular(AppRadius.radius12),
                      border: Border.all(color: context.secondaryBorderLighter),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            HugeIcon(
                              icon: HugeIcons.strokeRoundedNotification01,
                              color: context.purpleIcon,
                              size: 20,
                            ),
                            const Gap(AppSpacing.spacing8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    t(
                                      'تنبيه قبل انتهاء الاشتراك',
                                      'Remind Before Expiry',
                                    ),
                                    style: AppTextStyles.body3.bold,
                                  ),
                                  Text(
                                    t(
                                      'إشعار لتذكيرك قبل موعد التجديد أو الانتهاء',
                                      'Get notified before this subscription ends',
                                    ),
                                    style: AppTextStyles.body5.copyWith(
                                      color: context.secondaryText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Switch.adaptive(
                              value: reminderEnabled.value,
                              onChanged: (v) => reminderEnabled.value = v,
                            ),
                          ],
                        ),
                        if (reminderEnabled.value) ...[
                          const Gap(AppSpacing.spacing12),
                          Wrap(
                            spacing: AppSpacing.spacing8,
                            runSpacing: AppSpacing.spacing8,
                            children: _reminderDayOptions.map((days) {
                              final selected = remindBeforeDays.value == days;
                              return ChoiceChip(
                                label: Text(
                                  reminderOptionLabel(days),
                                  style: AppTextStyles.body5.bold.copyWith(
                                    color: selected
                                        ? Colors.white
                                        : context.colors.onSurface,
                                  ),
                                ),
                                selected: selected,
                                onSelected: (_) =>
                                    remindBeforeDays.value = days,
                                selectedColor: AppColors.primary,
                                backgroundColor: context.purpleBackground,
                                showCheckmark: false,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.radius8,
                                  ),
                                  side: BorderSide(
                                    color: selected
                                        ? AppColors.primary
                                        : context.purpleBorderLighter,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // 7. Auto-Renew & First Payment Deduction Options
                  Container(
                    decoration: BoxDecoration(
                      color: context.secondaryBackground,
                      borderRadius: BorderRadius.circular(AppRadius.radius12),
                      border: Border.all(color: context.secondaryBorderLighter),
                    ),
                    child: Column(
                      children: [
                        SwitchListTile.adaptive(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.spacing12,
                            vertical: 2,
                          ),
                          secondary: HugeIcon(
                            icon: HugeIcons.strokeRoundedDatabaseSync01,
                            color: context.purpleIcon,
                            size: 20,
                          ),
                          title: Text(
                            t('يتجدد تلقائياً', 'Auto-renews'),
                            style: AppTextStyles.body4.bold,
                          ),
                          subtitle: Text(
                            t(
                              'يبقى الاشتراك مستمراً لدورة جديدة عند التجديد',
                              'Continues for another billing cycle on renewal',
                            ),
                            style: AppTextStyles.body5.copyWith(
                              color: context.secondaryText,
                            ),
                          ),
                          value: autoRenew.value,
                          onChanged: (v) => autoRenew.value = v,
                        ),
                        if (!isEditing) ...[
                          Divider(
                            height: 1,
                            thickness: 0.6,
                            color: context.breakLineColor,
                          ),
                          SwitchListTile.adaptive(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.spacing12,
                              vertical: 2,
                            ),
                            secondary: HugeIcon(
                              icon: HugeIcons.strokeRoundedMoneySend01,
                              color: context.purpleIcon,
                              size: 20,
                            ),
                            title: Text(
                              t(
                                'خصم الدفعة الحالية من المحفظة الآن',
                                'Deduct current payment from wallet now',
                              ),
                              style: AppTextStyles.body4.bold,
                            ),
                            subtitle: Text(
                              t(
                                'يسجل معاملة مصروف تلقائياً ويخصم من رصيدك',
                                'Automatically logs an expense transaction',
                              ),
                              style: AppTextStyles.body5.copyWith(
                                color: context.secondaryText,
                              ),
                            ),
                            value: deductFirstPayment.value,
                            onChanged: (v) => deductFirstPayment.value = v,
                          ),
                        ],
                      ],
                    ),
                  ),

                  // 8. Linked Wallet & Category & Notes
                  CustomSelectField(
                    context: context,
                    controller: walletController,
                    label: l10n.selectAccount,
                    hint: l10n.selectAccount,
                    prefixIcon: HugeIcons.strokeRoundedWallet01,
                    onTap: () async {
                      final picked = await context.openBottomSheet<WalletModel?>(
                        child: WalletPickerBottomSheet(
                          selectedWallet: selectedWallet.value,
                          title: l10n.selectAccount,
                        ),
                      );
                      if (picked != null) {
                        selectedWallet.value = picked;
                        walletController.text = picked.name;
                      }
                    },
                  ),
                  CustomSelectField(
                    context: context,
                    controller: categoryController,
                    label: l10n.selectCategory,
                    hint: l10n.selectCategory,
                    prefixIcon: HugeIcons.strokeRoundedStructure01,
                    onTap: () async {
                      final picked = await Navigator.of(context)
                          .push<CategoryModel>(
                            MaterialPageRoute(
                              builder: (_) => const CategoryPickerScreen(),
                            ),
                          );
                      if (picked != null && context.mounted) {
                        selectedCategory.value = picked;
                        categoryController.text =
                            picked.getLocalizedTitle(context);
                      }
                    },
                  ),
                  CustomTextField(
                    controller: notesController,
                    label: l10n.writeSimpleDescription,
                    hint: t(
                      'ملاحظات إضافية (البريد المرتبط، طريقة الإلغاء...)',
                      'Notes (account email, cancellation info...)',
                    ),
                    prefixIcon: HugeIcons.strokeRoundedNote01,
                  ),
                ],
              ),
            ),
          ),
          PrimaryButton(
            label: l10n.confirm,
            onPressed: saveSubscription,
          ).floatingBottomContained,
        ],
      ),
    );
  }
}
