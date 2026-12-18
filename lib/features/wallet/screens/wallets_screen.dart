import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:pockaw/core/components/buttons/custom_icon_button.dart';
import 'package:pockaw/core/components/buttons/menu_tile_button.dart';
import 'package:pockaw/core/components/empty_states/app_empty_state.dart';
import 'package:pockaw/core/components/loading_indicators/app_shimmer.dart';
import 'package:pockaw/core/components/scaffolds/custom_scaffold.dart';
import 'package:pockaw/core/constants/app_colors.dart';
import 'package:pockaw/core/constants/app_spacing.dart';
import 'package:pockaw/core/constants/app_text_styles.dart';
import 'package:pockaw/core/extensions/double_extension.dart';
import 'package:pockaw/core/extensions/popup_extension.dart';
import 'package:pockaw/features/currency_picker/data/sources/currency_local_source.dart';
import 'package:pockaw/features/currency_picker/presentation/riverpod/currency_picker_provider.dart';
import 'package:pockaw/features/wallet/data/model/wallet_model.dart';
import 'package:pockaw/features/wallet/riverpod/wallet_providers.dart';
import 'package:pockaw/features/wallet/screens/wallet_form_bottom_sheet.dart';

import 'package:pockaw/l10n/app_localizations.dart';

class WalletsScreen extends ConsumerWidget {
  const WalletsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allWalletsAsync = ref.watch(allWalletsStreamProvider);
    final l10n = AppLocalizations.of(context);

    return CustomScaffold(
      title: l10n.accounts,
      showBalance: false,
      actions: [
        CustomIconButton(
          context,
          icon: HugeIcons.strokeRoundedAdd01,
          onPressed: () {
            context.openBottomSheet(child: const WalletFormBottomSheet());
          },
          themeMode: context.themeMode,
        ),
      ],
      body: allWalletsAsync.when(
        data: (wallets) {
          if (wallets.isEmpty) {
            final isAr = Localizations.localeOf(context).languageCode == 'ar';
            return AppEmptyState(
              scene: EmptyVectorScene.wallets,
              badgeText: l10n.accounts,
              badgeIcon: HugeIcons.strokeRoundedWallet02,
              title: l10n.noWalletSelected,
              subtitle: isAr
                  ? 'أضف محفظتك الأولى لتنظيم أرصدتك ومعاملاتك بمختلف العملات.'
                  : 'Create your first wallet to organize your balances and multi-currency accounts.',
              actionLabel: isAr ? 'إضافة محفظة جديدة' : 'Add Account',
              onAction: () =>
                  context.openBottomSheet(child: const WalletFormBottomSheet()),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.spacing16,
            ),
            itemCount: wallets.length,
            itemBuilder: (context, index) {
              final wallet = wallets[index];
              return MenuTileButton(
                label: wallet.name,
                subtitle: Text(
                  '${wallet.currencyByIsoCode(ref).symbol} ${wallet.balance.toPriceFormat()}',
                  style: AppTextStyles.body3,
                ),
                icon: HugeIcons.strokeRoundedWallet02,
                onTap: () {
                  final bool isNotLastWallet = wallets.length > 1;
                  final defaultCurrencies = ref.read(currenciesStaticProvider);

                  final selectedCurrency = defaultCurrencies.firstWhere(
                    (currency) => currency.isoCode == wallet.currency,
                    orElse: () => defaultCurrencies.isNotEmpty
                        ? defaultCurrencies.first
                        : CurrencyLocalDataSource.dummy,
                  );

                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    ref
                        .read(currencyProvider.notifier)
                        .setCurrency(selectedCurrency);
                  });

                  context.openBottomSheet(
                    child: WalletFormBottomSheet(
                      wallet: wallet,
                      showDeleteButton: isNotLastWallet,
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
          itemCount: 4,
          shrinkWrap: false,
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.spacing16),
        ),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }
}
