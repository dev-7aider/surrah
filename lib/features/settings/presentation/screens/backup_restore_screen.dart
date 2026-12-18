import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:pockaw/core/components/bottom_sheets/alert_bottom_sheet.dart';
import 'package:pockaw/core/components/bottom_sheets/custom_bottom_sheet.dart';
import 'package:pockaw/core/components/buttons/primary_button.dart';
import 'package:pockaw/core/components/buttons/menu_tile_button.dart';
import 'package:pockaw/core/components/dialogs/toast.dart';
import 'package:pockaw/core/components/scaffolds/custom_scaffold.dart';
import 'package:pockaw/core/constants/app_colors.dart';
import 'package:pockaw/core/constants/app_radius.dart';
import 'package:pockaw/core/constants/app_spacing.dart';
import 'package:pockaw/core/constants/app_text_styles.dart';
import 'package:pockaw/core/extensions/date_time_extension.dart';
import 'package:pockaw/core/extensions/popup_extension.dart';
import 'package:pockaw/core/extensions/screen_utils_extensions.dart';
import 'package:pockaw/core/extensions/text_style_extensions.dart';
import 'package:pockaw/core/router/routes.dart';
import 'package:pockaw/core/services/connectivity_service/connectivity_service.dart';
import 'package:pockaw/core/services/google/google_auth_service.dart';
import 'package:pockaw/core/services/google/google_drive_service.dart';
import 'package:pockaw/features/authentication/presentation/riverpod/auth_provider.dart';
import 'package:pockaw/features/backup_and_restore/presentation/components/backup_dialog.dart';
import 'package:pockaw/features/backup_and_restore/presentation/riverpod/backup_controller.dart';
import 'package:pockaw/features/user_activity/data/enum/user_activity_action.dart';
import 'package:pockaw/features/user_activity/riverpod/user_activity_provider.dart';
import 'package:toastification/toastification.dart';

import 'package:pockaw/l10n/app_localizations.dart';

part '../../../backup_and_restore/presentation/components/local_backup_section.dart';
part '../../../backup_and_restore/presentation/components/drive_backup_section.dart';
part '../../../backup_and_restore/presentation/components/backup_info_cards.dart';

enum BackupSchedule { daily, weekly, monthly }

class BackupRestoreScreen extends StatelessWidget {
  const BackupRestoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    return CustomScaffold(
      title: l10n.backupAndRestore,
      showBalance: false,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.spacing16,
          AppSpacing.spacing8,
          AppSpacing.spacing16,
          AppSpacing.spacing32,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.spacing12,
          children: [
            Text(
              isAr
                  ? 'النسخ الاحتياطي السحابي (Google Drive)'
                  : 'Cloud Backup (Google Drive)',
              style: AppTextStyles.body3.bold,
            ),
            const DriveBackupSection(),
            const Gap(AppSpacing.spacing4),
            Divider(color: context.breakLineColor, thickness: 0.6),
            const Gap(AppSpacing.spacing4),
            Text(
              isAr
                  ? 'النسخ الاحتياطي المحلي (على الهاتف)'
                  : 'Local Backup (On Device)',
              style: AppTextStyles.body3.bold,
            ),
            const LocalBackupSection(),
          ],
        ),
      ),
    );
  }
}
