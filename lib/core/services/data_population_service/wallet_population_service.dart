import 'dart:ui';

import 'package:pockaw/core/database/pockaw_database.dart';
import 'package:pockaw/core/utils/logger.dart';
import 'package:pockaw/features/wallet/data/model/wallet_model.dart';

class WalletPopulationService {
  static const Map<String, String> _countryCurrencyMap = {
    'IQ': 'IQD',
    'US': 'USD',
    'GB': 'GBP',
    'DE': 'EUR',
    'FR': 'EUR',
    'IT': 'EUR',
    'ES': 'EUR',
    'NL': 'EUR',
    'SA': 'SAR',
    'AE': 'AED',
    'KW': 'KWD',
    'QA': 'QAR',
    'BH': 'BHD',
    'OM': 'OMR',
    'JO': 'JOD',
    'EG': 'EGP',
    'LB': 'LBP',
    'SY': 'SYP',
    'MA': 'MAD',
    'DZ': 'DZD',
    'TN': 'TND',
    'TR': 'TRY',
    'CA': 'CAD',
    'AU': 'AUD',
    'CH': 'CHF',
    'SE': 'SEK',
    'JP': 'JPY',
    'CN': 'CNY',
    'IN': 'INR',
    'RU': 'RUB',
    'BR': 'BRL',
  };

  static Future<void> populate(AppDatabase db) async {
    Log.i('Populating default wallets...', label: 'wallet');
    final sysLocale = PlatformDispatcher.instance.locale;
    final isArabic = sysLocale.languageCode == 'ar';
    final country = (sysLocale.countryCode ?? '').toUpperCase();

    final defaultCurrency =
        _countryCurrencyMap[country] ?? (isArabic ? 'IQD' : 'USD');
    final defaultName = isArabic ? 'محفظتي الرئيسية' : 'Main Wallet';

    final seedWallet = WalletModel(
      name: defaultName,
      balance: 0,
      currency: defaultCurrency,
      iconName: 'HugeIcons.strokeRoundedBank',
      colorHex: 'FF4CAF50',
    );

    try {
      await db.walletDao.addWallet(seedWallet);
      Log.d(
        'Successfully added default wallet: ${seedWallet.name} ($defaultCurrency)',
        label: 'wallet',
      );
    } catch (e) {
      Log.e(
        'Failed to add default wallet ${seedWallet.name}: $e',
        label: 'wallet',
      );
    }
  }
}
