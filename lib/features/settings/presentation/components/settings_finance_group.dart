part of '../screens/settings_screen.dart';

class SettingsFinanceGroup extends StatelessWidget {
  const SettingsFinanceGroup({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return SettingsGroupHolder(
      title: l10n.overview,
      settingTiles: [
        MenuTileButton(
          label: l10n.accounts,
          icon: HugeIcons.strokeRoundedWallet03,
          onTap: () => context.push(Routes.manageWallets),
        ),
        MenuTileButton(
          label: l10n.categories,
          icon: HugeIcons.strokeRoundedStructure01,
          onTap: () => context.push(Routes.manageCategories),
        ),
        MenuTileButton(
          label: l10n.debts,
          icon: HugeIcons.strokeRoundedUserGroup,
          onTap: () => context.push(Routes.debtList),
        ),
        MenuTileButton(
          label: isArabic ? 'الاشتراكات' : 'Subscriptions',
          icon: HugeIcons.strokeRoundedRepeat,
          onTap: () => context.push(Routes.subscriptions),
        ),
        MenuTileButton(
          label: l10n.plannedPurchases,
          icon: HugeIcons.strokeRoundedShoppingBag01,
          onTap: () => context.push(Routes.plannedPurchases),
        ),
        MenuTileButton(
          label: l10n.khums,
          icon: HugeIcons.strokeRoundedSafe,
          onTap: () => context.push(Routes.khums),
        ),
      ],
    );
  }
}
