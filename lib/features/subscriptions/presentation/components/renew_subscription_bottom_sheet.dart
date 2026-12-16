import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:pockaw/core/components/bottom_sheets/custom_bottom_sheet.dart';
import 'package:pockaw/core/components/buttons/primary_button.dart';
import 'package:pockaw/core/components/date_picker/custom_date_picker.dart';
import 'package:pockaw/core/components/dialogs/toast.dart';
import 'package:pockaw/core/components/form_fields/custom_select_field.dart';
import 'package:pockaw/core/constants/app_colors.dart';
import 'package:pockaw/core/constants/app_radius.dart';
import 'package:pockaw/core/constants/app_spacing.dart';
import 'package:pockaw/core/constants/app_text_styles.dart';
import 'package:pockaw/core/database/database_provider.dart';
import 'package:pockaw/core/database/tables/category_table.dart';
import 'package:pockaw/core/database/tables/wallet_table.dart';
import 'package:pockaw/core/extensions/date_time_extension.dart';
import 'package:pockaw/core/extensions/double_extension.dart';
import 'package:pockaw/core/extensions/popup_extension.dart';
import 'package:pockaw/core/extensions/text_style_extensions.dart';
import 'package:pockaw/features/subscriptions/data/model/subscription_model.dart';
import 'package:pockaw/features/subscriptions/presentation/riverpod/subscription_providers.dart';
import 'package:pockaw/features/transaction/data/model/transaction_model.dart';
import 'package:pockaw/features/wallet/data/model/wallet_model.dart';
import 'package:pockaw/features/wallet/riverpod/wallet_providers.dart';
import 'package:pockaw/features/wallet_switcher/presentation/components/wallet_picker_bottom_sheet.dart';
import 'package:pockaw/l10n/app_localizations.dart';
import 'package:toastification/toastification.dart';

class RenewSubscriptionBottomSheet extends ConsumerStatefulWidget {
  final SubscriptionModel subscription;

  const RenewSubscriptionBottomSheet({
    super.key,
    required this.subscription,
  });

  @override
  ConsumerState<RenewSubscriptionBottomSheet> createState() =>
      _RenewSubscriptionBottomSheetState();
}

class _RenewSubscriptionBottomSheetState
    extends ConsumerState<RenewSubscriptionBottomSheet> {
  late DateTime _nextEndDate;
  late TextEditingController _dateController;
  late TextEditingController _walletController;
  WalletModel? _selectedWallet;
  bool _recordExpense = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final sub = widget.subscription;
    final now = DateTime.now();
    final baseDate = sub.endDate.isAfter(now) ? sub.endDate : now;
    _nextEndDate = sub.cycle.addCycle(baseDate);
    _dateController = TextEditingController();
    _walletController = TextEditingController(text: sub.wallet?.name ?? '');
    _selectedWallet = sub.wallet;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context).languageCode;
    _dateController.text = _nextEndDate.toDayShortMonthYear(locale);
    if (_selectedWallet == null) {
      final activeWallet = ref.read(activeWalletProvider).asData?.value;
      if (activeWallet != null) {
        _selectedWallet = activeWallet;
        _walletController.text = activeWallet.name;
      }
    }
  }

  @override
  void dispose() {
    _dateController.dispose();
    _walletController.dispose();
    super.dispose();
  }

  Future<void> _confirmRenewal() async {
    if (_isSaving) return;
    final sub = widget.subscription;
    if (sub.id == null) return;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    String t(String a, String e) => isArabic ? a : e;

    setState(() => _isSaving = true);
    try {
      final db = ref.read(databaseProvider);
      final dao = ref.read(subscriptionDaoProvider);
      final now = DateTime.now();

      if (_recordExpense) {
        WalletModel? walletToUse =
            _selectedWallet ?? ref.read(activeWalletProvider).asData?.value;
        if (walletToUse == null) {
          final wallets = await db.walletDao.getAllWallets();
          if (wallets.isNotEmpty) walletToUse = wallets.first.toModel();
        }

        if (walletToUse != null) {
          final updatedWallet = walletToUse.copyWith(
            balance: walletToUse.balance - sub.amount,
          );
          await db.walletDao.updateWallet(updatedWallet);

          final activeWallet = ref.read(activeWalletProvider).asData?.value;
          if (activeWallet?.id == updatedWallet.id) {
            ref
                .read(activeWalletProvider.notifier)
                .setActiveWallet(updatedWallet);
          }

          var categoryToUse = sub.category;
          if (categoryToUse == null) {
            final categories = await db.categoryDao.getAllCategories();
            if (categories.isNotEmpty) {
              final match = categories.firstWhere(
                (c) {
                  final lower = c.title.toLowerCase();
                  return lower.contains('sub') ||
                      lower.contains('bill') ||
                      lower.contains('entertain') ||
                      c.title.contains('اشتراك') ||
                      c.title.contains('فواتير');
                },
                orElse: () => categories.first,
              );
              categoryToUse = match.toModel();
            }
          }

          if (categoryToUse != null) {
            await db.transactionDao.addTransaction(
              TransactionModel(
                transactionType: TransactionType.expense,
                amount: sub.amount,
                date: now,
                title: '${t('تجديد اشتراك', 'Subscription renewal')} - ${sub.title}',
                category: categoryToUse,
                wallet: updatedWallet,
                notes: sub.notes,
              ),
            );
          }
        }
      }

      await dao.renewSubscription(
        id: sub.id!,
        newEndDate: _nextEndDate,
        newPaidCount: sub.totalPaidCount + 1,
        paidAt: now,
      );

      Toast.show(
        t('تم تجديد الاشتراك بنجاح', 'Subscription renewed successfully'),
        type: ToastificationType.success,
      );
      if (mounted) context.pop();
    } catch (e) {
      Toast.show('Error: $e', type: ToastificationType.error);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sub = widget.subscription;
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final isArabic = locale == 'ar';
    String t(String a, String e) => isArabic ? a : e;
    final currencyDisplay =
        (sub.currency == 'IQD' && isArabic) ? 'د.ع' : sub.currency;

    return CustomBottomSheet(
      title: t('تجديد اشتراك ${sub.title}', 'Renew ${sub.title}'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.spacing16,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.spacing12),
            decoration: BoxDecoration(
              color: context.purpleBackground,
              borderRadius: BorderRadius.circular(AppRadius.radius12),
              border: Border.all(color: context.purpleBorderLighter),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t('مبلغ التجديد', 'Renewal Amount'),
                      style: AppTextStyles.body5.copyWith(
                        color: context.secondaryText,
                      ),
                    ),
                    Text(
                      '${sub.amount.toPriceFormat()} $currencyDisplay',
                      style: AppTextStyles.heading6.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.spacing12,
                    vertical: AppSpacing.spacing4,
                  ),
                  decoration: BoxDecoration(
                    color: context.secondaryBackground,
                    borderRadius: BorderRadius.circular(AppRadius.radiusFull),
                  ),
                  child: Text(
                    sub.cycle.label(isArabic: isArabic),
                    style: AppTextStyles.body5.bold,
                  ),
                ),
              ],
            ),
          ),
          CustomSelectField(
            context: context,
            controller: _dateController,
            label: t('تاريخ الانتهاء الجديد', 'New End Date'),
            hint: t('اختر تاريخ الانتهاء الجديد', 'Select new end date'),
            prefixIcon: HugeIcons.strokeRoundedCalendar03,
            onTap: () async {
              final picked = await CustomDatePicker.selectSingleDate(
                context,
                title: t('تاريخ الانتهاء الجديد', 'New End Date'),
                selectedDate: _nextEndDate,
              );
              if (picked != null) {
                setState(() {
                  _nextEndDate = picked;
                  _dateController.text = picked.toDayShortMonthYear(locale);
                });
              }
            },
          ),
          Container(
            decoration: BoxDecoration(
              color: context.secondaryBackground,
              borderRadius: BorderRadius.circular(AppRadius.radius12),
              border: Border.all(color: context.secondaryBorderLighter),
            ),
            child: SwitchListTile.adaptive(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.spacing12,
                vertical: 2,
              ),
              title: Text(
                t(
                  'خصم المبلغ وتسجيله كمعاملة مصروف',
                  'Deduct from wallet & log expense',
                ),
                style: AppTextStyles.body4.bold,
              ),
              value: _recordExpense,
              onChanged: (val) => setState(() => _recordExpense = val),
            ),
          ),
          if (_recordExpense)
            CustomSelectField(
              context: context,
              controller: _walletController,
              label: l10n.selectAccount,
              hint: l10n.selectAccount,
              prefixIcon: HugeIcons.strokeRoundedWallet01,
              onTap: () async {
                final picked = await context.openBottomSheet<WalletModel?>(
                  child: WalletPickerBottomSheet(
                    selectedWallet: _selectedWallet,
                    title: l10n.selectAccount,
                  ),
                );
                if (picked != null) {
                  setState(() {
                    _selectedWallet = picked;
                    _walletController.text = picked.name;
                  });
                }
              },
            ),
          const Gap(AppSpacing.spacing4),
          PrimaryButton(
            label: t('تأكيد التجديد', 'Confirm Renewal'),
            isLoading: _isSaving,
            onPressed: _confirmRenewal,
          ),
        ],
      ),
    );
  }
}
