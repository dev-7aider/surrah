part of '../../../settings/presentation/screens/backup_restore_screen.dart';

class DriveBackupSection extends ConsumerWidget {
  const DriveBackupSection({super.key});

  void _confirmDriveRestore(
    BuildContext context,
    WidgetRef ref,
    DriveFileSummary backup,
    bool isAr,
    AppLocalizations l10n,
  ) {
    final dateText = backup.modifiedTime != null
        ? backup.modifiedTime!.toLocal().toDayMonthYearTime12Hour()
        : l10n.unknownDate;

    context.openBottomSheet(
      isScrollControlled: false,
      child: AlertBottomSheet(
        title: l10n.restoreData,
        context: context,
        confirmText: l10n.restoreData,
        cancelText: isAr ? 'إلغاء' : 'Cancel',
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const HugeIcon(icon: HugeIcons.strokeRoundedCloudDownload),
            const Gap(AppSpacing.spacing12),
            Text(
              l10n.restoreNoticeFormat,
              style: AppTextStyles.body3,
              textAlign: TextAlign.center,
            ),
            const Gap(AppSpacing.spacing8),
            Text(
              backup.name,
              style: AppTextStyles.body4.bold,
              textAlign: TextAlign.center,
            ),
            const Gap(AppSpacing.spacing4),
            Text(
              '${backup.formattedSize} • $dateText',
              style: AppTextStyles.body4.copyWith(
                color: context.secondaryText,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        onConfirm: () async {
          context.pop(); // Close confirmation sheet
          if (context.mounted) {
            context.pop(); // Close Drive backups list sheet
          }
          final restored = await ref
              .read(backupControllerProvider.notifier)
              .restoreFromDrive(backup.id, isArabic: isAr);
          if (restored && context.mounted) {
            context.replace(Routes.main);
          }
        },
      ),
    );
  }

  void _openDriveBackupsSheet(
    BuildContext context,
    bool isAr,
    AppLocalizations l10n,
  ) {
    context.openBottomSheet(
      isScrollControlled: true,
      child: Consumer(
        builder: (sheetContext, ref, _) {
          final liveState = ref.watch(backupControllerProvider);
          final notifier = ref.read(backupControllerProvider.notifier);

          return CustomBottomSheet(
            title: isAr
                ? 'نسخ Google Drive الاحتياطية'
                : 'Google Drive Backups',
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (liveState.driveBackups.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.spacing20,
                    ),
                    child: Column(
                      children: [
                        Image.asset(
                          'assets/icon/drive.png',
                          width: 40,
                          height: 40,
                        ),
                        const Gap(AppSpacing.spacing12),
                        Text(
                          isAr
                              ? 'لا توجد نسخ احتياطية محفوظة على هذا الحساب بعد.'
                              : 'No backups found on this Google Drive account yet.',
                          style: AppTextStyles.body3.copyWith(
                            color: sheetContext.secondaryText,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                else ...[
                  Text(
                    isAr
                        ? 'اختر النسخة الاحتياطية التي تريد استعادتها:'
                        : 'Select a cloud backup to restore:',
                    style: AppTextStyles.body4.copyWith(
                      color: sheetContext.secondaryText,
                    ),
                  ),
                  const Gap(AppSpacing.spacing12),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: sheetContext.screenSize.height * 0.42,
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: liveState.driveBackups.length,
                      separatorBuilder: (_, _) =>
                          const Gap(AppSpacing.spacing8),
                      itemBuilder: (itemCtx, index) {
                        final backup = liveState.driveBackups[index];
                        final dateStr = backup.modifiedTime != null
                            ? backup.modifiedTime!
                                .toLocal()
                                .toDayMonthYearTime12Hour()
                            : l10n.unknownDate;

                        return Container(
                          decoration: BoxDecoration(
                            color: itemCtx.secondaryBackground,
                            borderRadius:
                                BorderRadius.circular(AppRadius.radius12),
                            border: Border.all(
                              color: itemCtx.secondaryBorderLighter,
                              width: 0.8,
                            ),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.spacing12,
                              vertical: AppSpacing.spacing4,
                            ),
                            leading: Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: AppColors.primaryAlpha10,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.radius8),
                              ),
                              child: const Center(
                                child: HugeIcon(
                                  icon: HugeIcons.strokeRoundedCloudDownload,
                                  size: 19,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                            title: Text(
                              dateStr,
                              style: AppTextStyles.body3.bold,
                            ),
                            subtitle: Text(
                              '${backup.name}\n${backup.formattedSize}',
                              style: AppTextStyles.body5.copyWith(
                                color: itemCtx.secondaryText,
                              ),
                            ),
                            isThreeLine: true,
                            trailing: IconButton(
                              tooltip: isAr ? 'حذف النسخة' : 'Delete backup',
                              icon: const HugeIcon(
                                icon: HugeIcons.strokeRoundedDelete02,
                                size: 18,
                                color: AppColors.red,
                              ),
                              onPressed: () async {
                                await notifier.deleteDriveBackup(
                                  backup.id,
                                  isArabic: isAr,
                                );
                              },
                            ),
                            onTap: () => _confirmDriveRestore(
                              sheetContext,
                              ref,
                              backup,
                              isAr,
                              l10n,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(backupControllerProvider);
    final notifier = ref.read(backupControllerProvider.notifier);
    final googleAuth = ref.watch(googleAuthProvider);
    final googleNotifier = ref.read(googleAuthProvider.notifier);
    final connectionStatus = ref.watch(connectionStatusProvider);
    final l10n = AppLocalizations.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final isOffline = connectionStatus.value == ConnectionStatus.offline;
    final isMobileSupported =
        !kIsWeb && (Platform.isAndroid || Platform.isIOS);

    return Column(
      spacing: AppSpacing.spacing12,
      children: [
        // 1. Google Account Connection Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.spacing16),
          decoration: BoxDecoration(
            color: context.secondaryBackground,
            borderRadius: BorderRadius.circular(AppRadius.radius12),
            border: Border.all(
              color: googleAuth.isSignedIn
                  ? AppColors.primary.withValues(alpha: 0.20)
                  : context.secondaryBorderLighter,
              width: 0.8,
            ),
          ),
          child: googleAuth.isSignedIn
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (googleAuth.photoUrl != null &&
                            googleAuth.photoUrl!.isNotEmpty)
                          CachedNetworkImage(
                            imageUrl: googleAuth.photoUrl!,
                            imageBuilder: (context, img) => CircleAvatar(
                              radius: 21,
                              backgroundImage: img,
                            ),
                            placeholder: (_, _) => CircleAvatar(
                              radius: 21,
                              backgroundColor: context.purpleBackground,
                            ),
                            errorWidget: (_, _, _) => CircleAvatar(
                              radius: 21,
                              backgroundColor: context.purpleBackground,
                              child: Image.asset(
                                'assets/icon/search.png',
                                width: 20,
                                height: 20,
                              ),
                            ),
                          )
                        else
                          CircleAvatar(
                            radius: 21,
                            backgroundColor: context.purpleBackground,
                            child: Image.asset(
                              'assets/icon/search.png',
                              width: 20,
                              height: 20,
                            ),
                          ),
                        const Gap(AppSpacing.spacing12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                googleAuth.displayName ??
                                    (isAr ? 'حساب Google' : 'Google Account'),
                                style: AppTextStyles.body3.bold,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const Gap(AppSpacing.spacing2),
                              Text(
                                googleAuth.email ?? '',
                                style: AppTextStyles.body5.copyWith(
                                  color: context.secondaryText,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.spacing8,
                            vertical: AppSpacing.spacing4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.green200.withValues(alpha: 0.12),
                            borderRadius:
                                BorderRadius.circular(AppRadius.radiusFull),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: AppColors.green200,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const Gap(AppSpacing.spacing4),
                              Text(
                                isAr ? 'متصل' : 'Linked',
                                style: AppTextStyles.body5.bold.copyWith(
                                  color: AppColors.green200,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Gap(AppSpacing.spacing12),
                    Divider(
                      height: 1,
                      thickness: 0.6,
                      color: context.breakLineColor,
                    ),
                    const Gap(AppSpacing.spacing8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton.icon(
                          onPressed: googleAuth.isLoading || isOffline
                              ? null
                              : () async {
                                  await googleNotifier.switchAccount();
                                  await notifier.fetchLastDriveBackupFile();
                                },
                          icon: HugeIcon(
                            icon: HugeIcons.strokeRoundedUserSwitch,
                            size: 15,
                            color: context.purpleIcon,
                          ),
                          label: Text(
                            isAr ? 'تبديل الحساب' : 'Switch Account',
                            style: AppTextStyles.body5.bold.copyWith(
                              color: context.purpleIcon,
                            ),
                          ),
                        ),
                        const Gap(AppSpacing.spacing4),
                        TextButton.icon(
                          onPressed: googleAuth.isLoading
                              ? null
                              : () async {
                                  await googleNotifier.signOut();
                                  Toast.show(
                                    isAr
                                        ? 'تم فك ارتباط حساب Google'
                                        : 'Google account unlinked',
                                    type: ToastificationType.info,
                                  );
                                },
                          icon: const HugeIcon(
                            icon: HugeIcons.strokeRoundedLogout03,
                            size: 15,
                            color: AppColors.red,
                          ),
                          label: Text(
                            isAr ? 'فك الارتباط' : 'Disconnect',
                            style: AppTextStyles.body5.bold.copyWith(
                              color: AppColors.red,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: context.purpleBackground,
                            borderRadius:
                                BorderRadius.circular(AppRadius.radius12),
                          ),
                          child: Center(
                            child: Image.asset(
                              'assets/icon/drive.png',
                              width: 24,
                              height: 24,
                            ),
                          ),
                        ),
                        const Gap(AppSpacing.spacing12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isAr
                                    ? 'اربط حسابك في Google'
                                    : 'Connect Google Account',
                                style: AppTextStyles.body3.bold,
                              ),
                              const Gap(AppSpacing.spacing2),
                              Text(
                                isAr
                                    ? 'لحفظ نسخك الاحتياطية بأمان على Google Drive واستعادتها على أي جهاز جديد.'
                                    : 'Safely back up your financial data to Google Drive and restore on any device.',
                                style: AppTextStyles.body5.copyWith(
                                  color: context.secondaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Gap(AppSpacing.spacing12),
                    SizedBox(
                      width: double.infinity,
                      child: Material(
                        color: context.colors.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppRadius.radius12),
                          side: BorderSide(
                            color: context.secondaryBorderLighter,
                            width: 0.8,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: (!isMobileSupported ||
                                  isOffline ||
                                  googleAuth.isLoading)
                              ? null
                              : () async {
                                  await googleNotifier.signIn(
                                    onSuccess: (acc) async {
                                      Toast.show(
                                        isAr
                                            ? 'تم ربط الحساب (${acc.email}) بنجاح'
                                            : 'Connected as ${acc.email}',
                                        type: ToastificationType.success,
                                      );
                                      await notifier.fetchLastDriveBackupFile();
                                    },
                                    onError: (err) {
                                      Toast.show(
                                        err.localizedMessage(isArabic: isAr),
                                        type: ToastificationType.error,
                                      );
                                    },
                                  );
                                },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.spacing12,
                              horizontal: AppSpacing.spacing16,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (googleAuth.isLoading)
                                  const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.primary,
                                    ),
                                  )
                                else
                                  Image.asset(
                                    'assets/icon/search.png',
                                    width: 18,
                                    height: 18,
                                  ),
                                const Gap(AppSpacing.spacing8),
                                Text(
                                  isAr
                                      ? 'تسجيل الدخول بحساب Google'
                                      : 'Sign in with Google',
                                  style: AppTextStyles.body4.bold,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
        ),

        // 2. Upload Backup to Google Drive Tile
        MenuTileButton(
          label: isAr
              ? 'رفع نسخة احتياطية إلى Google Drive'
              : l10n.backupData,
          subtitle: Text(
            isAr
                ? 'حفظ كافة المحافظ والمعاملات والاشتراكات سحابياً'
                : 'Upload encrypted archive to SURRAH Backups folder',
          ),
          icon: HugeIcons.strokeRoundedCloudUpload,
          disabled: isOffline || !isMobileSupported,
          onTap: () {
            if (state.status == BackupStatus.loading || isOffline) return;

            context.openBottomSheet(
              isScrollControlled: false,
              child: AlertBottomSheet(
                title: isAr
                    ? 'نسخ احتياطي إلى Google Drive'
                    : l10n.backupData,
                context: context,
                confirmText: l10n.save,
                cancelText: isAr ? 'إلغاء' : 'Cancel',
                content: Text(
                  l10n.backupNoticeFormat,
                  style: AppTextStyles.body3,
                  textAlign: TextAlign.center,
                ),
                onConfirm: () async {
                  context.pop();
                  await notifier.backupToDrive(isArabic: isAr);
                },
              ),
            );
          },
        ),

        // 3. Restore Backup from Google Drive Tile
        MenuTileButton(
          label: isAr
              ? 'استعادة البيانات من Google Drive'
              : l10n.restoreData,
          icon: HugeIcons.strokeRoundedCloudDownload,
          subtitle: Text(
            isAr
                ? 'عرض واسترجاع النسخ المحفوظة في حسابك'
                : 'Browse and restore cloud backups from your Drive',
          ),
          disabled: isOffline || !isMobileSupported,
          onTap: () async {
            if (state.status == BackupStatus.loading || isOffline) return;

            await notifier.fetchDriveBackups(isArabic: isAr);
            if (context.mounted) {
              _openDriveBackupsSheet(context, isAr, l10n);
            }
          },
        ),

        // 4. Cloud Backup Status Info Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.spacing16),
          decoration: BoxDecoration(
            color: context.secondaryBackground,
            borderRadius: BorderRadius.circular(AppRadius.radius12),
            border: Border.all(
              color: context.secondaryBorderLighter,
              width: 0.8,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.googleDriveBackupInfo,
                style: AppTextStyles.body4.bold,
              ),
              const Gap(AppSpacing.spacing8),
              Text(
                l10n.backupFileLabel(state.driveDirectory ?? l10n.notSet),
                style: AppTextStyles.body4.copyWith(
                  color: context.secondaryText,
                ),
              ),
              const Gap(AppSpacing.spacing4),
              Text(
                l10n.lastBackupTimeLabel(
                  state.lastDriveBackupTime != null
                      ? state.lastDriveBackupTime!
                          .toLocal()
                          .toDayMonthYearTime12Hour()
                      : l10n.noBackupsYet,
                ),
                style: AppTextStyles.body4.copyWith(
                  color: context.secondaryText,
                ),
              ),
              const Gap(AppSpacing.spacing4),
              Text(
                l10n.lastRestoreTimeLabel(
                  state.lastDriveRestoreTime != null
                      ? state.lastDriveRestoreTime!
                          .toLocal()
                          .toDayMonthYearTime12Hour()
                      : l10n.noRestoresYet,
                ),
                style: AppTextStyles.body4.copyWith(
                  color: context.secondaryText,
                ),
              ),
              if (state.status == BackupStatus.loading) ...[
                const Gap(AppSpacing.spacing12),
                Text(
                  state.message,
                  style: AppTextStyles.body5.copyWith(
                    color: AppColors.primary,
                  ),
                ),
                const Gap(AppSpacing.spacing4),
                LinearProgressIndicator(
                  value: null,
                  color: AppColors.primary,
                  backgroundColor: context.breakLineColor,
                  borderRadius: BorderRadius.circular(AppRadius.radius12),
                  minHeight: 5.0,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
