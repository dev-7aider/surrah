import 'package:flutter/material.dart';
import 'package:pockaw/core/components/tabs/custom_tab.dart';
import 'package:pockaw/core/components/tabs/custom_tab_bar.dart';

class SubscriptionTabBar extends StatelessWidget {
  const SubscriptionTabBar({super.key});

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    String t(String a, String e) => isArabic ? a : e;

    return CustomTabBar(
      tabs: [
        CustomTab(label: t('الكل', 'All')),
        CustomTab(label: t('النشطة', 'Active')),
        CustomTab(label: t('تنتهي قريباً', 'Ending Soon')),
        CustomTab(label: t('المتوقفة والملغاة', 'Paused & Ended')),
      ],
    );
  }
}
