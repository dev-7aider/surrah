import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:pockaw/core/components/form_fields/custom_text_field.dart';
import 'package:pockaw/core/extensions/double_extension.dart';
import 'package:pockaw/core/extensions/popup_extension.dart';
import 'package:pockaw/features/currency_picker/data/sources/currency_local_source.dart';
import 'package:pockaw/features/currency_picker/presentation/riverpod/currency_picker_provider.dart';
import 'package:pockaw/features/wallet/data/model/wallet_model.dart';
import 'package:pockaw/features/wallet/riverpod/wallet_providers.dart';
import 'package:pockaw/features/wallet/screens/wallet_form_bottom_sheet.dart';
import 'package:pockaw/l10n/app_localizations.dart';

class CreateFirstWalletField extends HookConsumerWidget {
  const CreateFirstWalletField({super.key});

  String _localizedWalletName(WalletModel? wallet, bool isArabic, String fallback) {
    if (wallet == null) return fallback;
    if (!isArabic && wallet.name == 'محفظتي الرئيسية') return 'Main Wallet';
    if (isArabic && (wallet.name == 'Main Wallet' || wallet.name == 'My Wallet')) {
      return 'محفظتي الرئيسية';
    }
    return wallet.name;
  }

  String _localizedCurrencySymbol(WalletModel wallet, WidgetRef ref, bool isArabic) {
    final raw = wallet.currencyByIsoCode(ref).symbol;
    if (!isArabic && raw == 'د.ع') return wallet.currency;
    return raw;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final wallet = ref.watch(activeWalletProvider).asData?.value;

    final formattedValue = wallet != null
        ? '${_localizedCurrencySymbol(wallet, ref, isArabic)} ${wallet.balance.toPriceFormat()}'
        : l10n.setupWallet;

    final textController = useTextEditingController(text: formattedValue);

    useEffect(() {
      if (textController.text != formattedValue) {
        textController.text = formattedValue;
      }
      return null;
    }, [formattedValue]);

    final displayName = _localizedWalletName(wallet, isArabic, l10n.account);

    return CustomTextField(
      context: context,
      controller: textController,
      label: displayName,
      hint: wallet != null ? '' : l10n.tapToSetupFirstWallet,
      prefixIcon: HugeIcons.strokeRoundedWallet01,
      suffixIcon: HugeIcons.strokeRoundedEdit02,
      readOnly: true,
      onTap: () async {
        var defaultCurrencies = ref.read(currenciesStaticProvider);
        if (defaultCurrencies.isEmpty) {
          defaultCurrencies = await ref.read(currenciesProvider.future);
          ref
              .read(currenciesStaticProvider.notifier)
              .setCurrencies(defaultCurrencies);
        }

        if (!context.mounted) return;

        if (wallet == null) {
          context.openBottomSheet(
            child: const WalletFormBottomSheet(
              wallet: null,
              showDeleteButton: false,
            ),
          );
        } else {
          final selectedCurrency = defaultCurrencies.firstWhere(
            (currency) => currency.isoCode == wallet.currency,
            orElse: () => defaultCurrencies.isNotEmpty
                ? defaultCurrencies.first
                : CurrencyLocalDataSource.dummy,
          );

          ref.read(currencyProvider.notifier).setCurrency(selectedCurrency);

          context.openBottomSheet(
            child: WalletFormBottomSheet(
              wallet: wallet.copyWith(name: displayName),
              showDeleteButton: false,
            ),
          );
        }
      },
    );
  }
}
