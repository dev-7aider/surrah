import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:pockaw/core/router/routes.dart';
import 'package:pockaw/features/developer_portal/presentation/screens/developer_portal_screen.dart';
import 'package:pockaw/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:pockaw/features/settings/presentation/screens/account_deletion_screen.dart';
import 'package:pockaw/features/settings/presentation/screens/backup_restore_screen.dart';
import 'package:pockaw/features/settings/presentation/screens/dashboard_customization_screen.dart';
import 'package:pockaw/features/settings/presentation/screens/notification_settings_screen.dart';
import 'package:pockaw/features/settings/presentation/screens/personal_details_screen.dart';
import 'package:pockaw/features/settings/presentation/screens/settings_screen.dart';
import 'package:pockaw/features/settings/presentation/screens/privacy_policy_screen.dart';
import 'package:pockaw/features/settings/presentation/screens/terms_and_conditions_screen.dart';

class SettingsRouter {
  static final routes = <GoRoute>[
    GoRoute(
      path: Routes.notifications,
      builder: (context, state) => const NotificationsScreen(),
    ),
    GoRoute(
      path: Routes.notificationSettings,
      builder: (context, state) => const NotificationSettingsScreen(),
    ),
    GoRoute(
      path: Routes.dashboardCustomization,
      builder: (context, state) => const DashboardCustomizationScreen(),
    ),
    GoRoute(
      path: Routes.settings,
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: Routes.personalDetails,
      builder: (context, state) => const PersonalDetailsScreen(),
    ),
    GoRoute(
      path: Routes.backupAndRestore,
      builder: (context, state) => const BackupRestoreScreen(),
    ),
    GoRoute(
      path: Routes.accountDeletion,
      builder: (context, state) => const AccountDeletionScreen(),
    ),
    GoRoute(
      path: Routes.privacyPolicy,
      builder: (context, state) => const PrivacyPolicyScreen(),
    ),
    GoRoute(
      path: Routes.termsAndConditions,
      builder: (context, state) => const TermsAndConditionsScreen(),
    ),
    if (kDebugMode)
      GoRoute(
        path: Routes.developerPortal,
        builder: (context, state) => const DeveloperPortalScreen(),
      ),
  ];
}
