import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:pockaw/core/components/empty_states/app_empty_state.dart';
import 'package:pockaw/core/components/form_fields/custom_text_field.dart';
import 'package:pockaw/core/components/loading_indicators/app_shimmer.dart';
import 'package:pockaw/core/components/scaffolds/custom_scaffold.dart';
import 'package:pockaw/core/constants/app_colors.dart';
import 'package:pockaw/core/constants/app_radius.dart';
import 'package:pockaw/core/constants/app_spacing.dart';
import 'package:pockaw/core/constants/app_text_styles.dart';
import 'package:pockaw/features/currency_picker/presentation/riverpod/currency_picker_provider.dart';
import 'package:pockaw/l10n/app_localizations.dart';

class CurrencyListTiles extends HookConsumerWidget {
  const CurrencyListTiles({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currenciesAsyncValue = ref.watch(currenciesProvider);
    final l10n = AppLocalizations.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final searchController = useTextEditingController();
    final query = useValueListenable(searchController).text.trim().toLowerCase();

    return CustomScaffold(
      title: l10n.chooseCurrency,
      showBalance: false,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.spacing20,
              AppSpacing.spacing8,
              AppSpacing.spacing20,
              AppSpacing.spacing8,
            ),
            child: CustomTextField(
              context: context,
              controller: searchController,
              hint: isAr
                  ? 'ابحث عن العملة أو الدولة أو الرمز (IQD, USD, EGP...)'
                  : 'Search currency, country, or code (IQD, USD, GBP...)',
              prefixIcon: HugeIcons.strokeRoundedSearch01,
              suffixIcon: query.isNotEmpty
                  ? HugeIcons.strokeRoundedCancel01
                  : null,
              onTapSuffixIcon: query.isNotEmpty
                  ? () => searchController.clear()
                  : null,
            ),
          ),
          Expanded(
            child: currenciesAsyncValue.when(
              data: (currencies) {
                if (currencies.isEmpty) {
                  return AppEmptyState(
                    scene: EmptyVectorScene.wallets,
                    compact: true,
                    title: l10n.noCurrenciesAvailable,
                  );
                }

                final filtered = query.isEmpty
                    ? currencies
                    : currencies.where((c) {
                        return c.name.toLowerCase().contains(query) ||
                            c.isoCode.toLowerCase().contains(query) ||
                            c.country.toLowerCase().contains(query) ||
                            c.symbol.toLowerCase().contains(query);
                      }).toList();

                if (filtered.isEmpty) {
                  return AppEmptyState(
                    scene: EmptyVectorScene.wallets,
                    compact: true,
                    title: isAr
                        ? 'لا توجد عملة مطابقة للبحث'
                        : 'No matching currency found',
                    actionLabel: isAr ? 'مسح البحث' : 'Clear Search',
                    onAction: () => searchController.clear(),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.spacing20,
                    vertical: AppSpacing.spacing12,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final currency = filtered[index];
                    return InkWell(
                      borderRadius: BorderRadius.circular(AppRadius.radius8),
                      onTap: () {
                        context.pop(currency);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.spacing12,
                          horizontal: AppSpacing.spacing12,
                        ),
                        decoration: BoxDecoration(
                          color: context.purpleBackground,
                          borderRadius: BorderRadius.circular(AppRadius.radius8),
                          border: Border.all(color: context.purpleBorderLighter),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 54,
                              padding: const EdgeInsets.symmetric(
                                vertical: AppSpacing.spacing8,
                                horizontal: AppSpacing.spacing4,
                              ),
                              decoration: BoxDecoration(
                                color: context.purpleButtonBackground,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.radius4,
                                ),
                                border: Border.all(
                                  color: context.purpleButtonBorder,
                                ),
                              ),
                              child: Text(
                                currency.isoCode,
                                textAlign: TextAlign.center,
                                style: AppTextStyles.body4.copyWith(
                                  color: context.purpleText,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const Gap(AppSpacing.spacing12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    currency.name,
                                    style: AppTextStyles.body3.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    '${currency.country} • ${currency.symbol}',
                                    style: AppTextStyles.body5.copyWith(
                                      color: context.secondaryText,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const Gap(AppSpacing.spacing8),
                            currency.countryCode.isEmpty
                                ? const SizedBox(width: 44, height: 32)
                                : Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.radius4,
                                      ),
                                      border: Border.all(
                                        color: context.purpleBorderLighter,
                                      ),
                                    ),
                                    child: CountryFlag.fromCountryCode(
                                      currency.countryCode,
                                      theme: const ImageTheme(
                                        width: 44,
                                        height: 32,
                                        shape: RoundedRectangle(
                                          AppRadius.radius4,
                                        ),
                                      ),
                                    ),
                                  ),
                          ],
                        ),
                      ),
                    );
                  },
                  separatorBuilder: (context, index) =>
                      const Gap(AppSpacing.spacing8),
                );
              },
              loading: () => const AppShimmerTileList(
                itemCount: 7,
                compact: true,
                shrinkWrap: false,
                padding: EdgeInsets.all(AppSpacing.spacing16),
              ),
              error: (error, stackTrace) =>
                  Center(child: Text('Error loading currencies: $error')),
            ),
          ),
        ],
      ),
    );
  }
}
