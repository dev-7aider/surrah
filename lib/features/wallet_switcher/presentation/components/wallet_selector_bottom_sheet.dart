import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:pockaw/core/components/bottom_sheets/alert_bottom_sheet.dart';
import 'package:pockaw/core/components/bottom_sheets/custom_bottom_sheet.dart';
import 'package:pockaw/core/components/loading_indicators/app_shimmer.dart';
import 'package:pockaw/core/constants/app_colors.dart';
import 'package:pockaw/core/constants/app_spacing.dart';
import 'package:pockaw/core/constants/app_text_styles.dart';
import 'package:pockaw/core/extensions/double_extension.dart';
import 'package:pockaw/core/extensions/popup_extension.dart';
import 'package:pockaw/core/extensions/text_style_extensions.dart';
import 'package:pockaw/core/services/widget_service/widget_sync_provider.dart';
import 'package:pockaw/features/wallet/data/model/wallet_model.dart';
import 'package:pockaw/features/wallet/riverpod/wallet_providers.dart';
import 'package:pockaw/l10n/app_localizations.dart';

class WalletSelectorBottomSheet extends ConsumerWidget {
  const WalletSelectorBottomSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allWalletsAsync = ref.watch(allWalletsStreamProvider);
    final activeWalletAsync = ref.watch(activeWalletProvider);
    final l10n = AppLocalizations.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return CustomBottomSheet(
      title: l10n.selectWallet,
      child: allWalletsAsync.when(
        data: (wallets) {
          if (wallets.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.spacing16),
                child: Text(l10n.noWalletSelected),
              ),
            );
          }
          return ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: AppSpacing.spacing16),
            itemCount: wallets.length,
            itemBuilder: (context, index) {
              final wallet = wallets[index];
              final bool isSelected =
                  activeWalletAsync.asData?.value?.id == wallet.id;
              final rawSymbol = wallet.currencyByIsoCode(ref).symbol;
              final currencyDisplay =
                  (rawSymbol == 'IQD' && isArabic) ? 'د.ع' : rawSymbol;

              return ListTile(
                title: Text(
                  wallet.name,
                  style: AppTextStyles.body2.bold.copyWith(
                    color: context.colors.onSurface,
                  ),
                ),
                dense: true,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.spacing12),
                  side: BorderSide(
                    color: isSelected
                        ? AppColors.primary.withValues(alpha: 0.45)
                        : context.secondaryBorderLighter,
                    width: isSelected ? 1.1 : 0.8,
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.spacing16,
                  vertical: 2,
                ),
                subtitle: Text(
                  '${wallet.balance.toPriceFormat()} $currencyDisplay',
                  style: AppTextStyles.body3.copyWith(
                    color: context.secondaryText,
                  ),
                ),
                trailing: HugeIcon(
                  icon: isSelected
                      ? HugeIcons.strokeRoundedCheckmarkCircle02
                      : HugeIcons.strokeRoundedCircle,
                  color: isSelected
                      ? AppColors.primary
                      : context.secondaryText.withValues(alpha: 0.5),
                ),
                onTap: () {
                  if (isSelected) return;
                  context.openBottomSheet(
                    child: AlertBottomSheet(
                      context: context,
                      title: isArabic ? 'تبديل المحفظة' : 'Switch Wallet',
                      confirmText: isArabic ? 'تبديل' : 'Switch',
                      cancelText: isArabic ? 'إلغاء' : 'Cancel',
                      content: Text(
                        isArabic
                            ? 'هل أنت متأكد من التبديل إلى محفظة "${wallet.name}"؟'
                            : 'Are you sure you want to switch to "${wallet.name}"?',
                        style: AppTextStyles.body2,
                        textAlign: TextAlign.center,
                      ),
                      onConfirm: () {
                        ref
                            .read(activeWalletProvider.notifier)
                            .setActiveWallet(wallet);
                        ref.read(widgetSyncProvider).syncWidgetData();
                        context.pop(); // Close confirmation sheet
                        context.pop(); // Close wallet selector sheet
                      },
                    ),
                  );
                },
              );
            },
            separatorBuilder: (context, index) =>
                const SizedBox(height: AppSpacing.spacing8),
          );
        },
        loading: () => const AppShimmerTileList(
          itemCount: 3,
          compact: true,
          padding: EdgeInsets.zero,
        ),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }
}
