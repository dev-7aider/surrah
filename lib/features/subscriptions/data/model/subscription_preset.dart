import 'package:hugeicons/hugeicons.dart';

/// Built-in icon & service presets using verified HugeIcons from the app.
class SubscriptionPreset {
  final String key;
  final String nameAr;
  final String nameEn;
  final List<List<dynamic>> icon;

  const SubscriptionPreset({
    required this.key,
    required this.nameAr,
    required this.nameEn,
    required this.icon,
  });

  String label({required bool isArabic}) => isArabic ? nameAr : nameEn;

  static const List<SubscriptionPreset> presets = [
    SubscriptionPreset(
      key: 'repeat',
      nameAr: 'اشتراك عام',
      nameEn: 'General',
      icon: HugeIcons.strokeRoundedRepeat,
    ),
    SubscriptionPreset(
      key: 'streaming',
      nameAr: 'بث وترفيه',
      nameEn: 'Streaming',
      icon: HugeIcons.strokeRoundedSmartPhone01,
    ),
    SubscriptionPreset(
      key: 'music',
      nameAr: 'موسيقى وصوتيات',
      nameEn: 'Music',
      icon: HugeIcons.strokeRoundedMusicNote01,
    ),
    SubscriptionPreset(
      key: 'cloud',
      nameAr: 'تخزين سحابي',
      nameEn: 'Cloud Storage',
      icon: HugeIcons.strokeRoundedCloudUpload,
    ),
    SubscriptionPreset(
      key: 'ai_software',
      nameAr: 'تطبيقات وبرامج',
      nameEn: 'Apps & AI',
      icon: HugeIcons.strokeRoundedLaptop,
    ),
    SubscriptionPreset(
      key: 'internet',
      nameAr: 'إنترنت واتصالات',
      nameEn: 'Internet & Telecom',
      icon: HugeIcons.strokeRoundedGlobal,
    ),
    SubscriptionPreset(
      key: 'shopping',
      nameAr: 'عضوية تسوق',
      nameEn: 'Shopping & Delivery',
      icon: HugeIcons.strokeRoundedShoppingBag01,
    ),
    SubscriptionPreset(
      key: 'education',
      nameAr: 'تعليم ودورات',
      nameEn: 'Education',
      icon: HugeIcons.strokeRoundedLanguageSkill,
    ),
  ];

  static List<List<dynamic>> iconForKey(String? key) {
    for (final p in presets) {
      if (p.key == key) return p.icon;
    }
    return HugeIcons.strokeRoundedRepeat;
  }

  /// Popular service quick-fill chips for the creation form.
  static const List<({String title, String iconKey})> popularServices = [
    (title: 'Netflix', iconKey: 'streaming'),
    (title: 'YouTube Premium', iconKey: 'streaming'),
    (title: 'Spotify', iconKey: 'music'),
    (title: 'iCloud+', iconKey: 'cloud'),
    (title: 'Google One', iconKey: 'cloud'),
    (title: 'ChatGPT Plus', iconKey: 'ai_software'),
    (title: 'إنترنت منزلي', iconKey: 'internet'),
    (title: 'باقة موبايل', iconKey: 'internet'),
  ];
}
