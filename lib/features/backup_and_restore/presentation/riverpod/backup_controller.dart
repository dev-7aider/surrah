import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart';
import 'package:pockaw/core/components/dialogs/toast.dart';
import 'package:pockaw/core/database/daos/user_dao.dart';
import 'package:pockaw/core/services/data_backup_service/data_backup_service.dart';
import 'package:pockaw/core/services/data_backup_service/data_backup_service_provider.dart';
import 'package:pockaw/core/services/google/google_auth_service.dart';
import 'package:pockaw/core/services/google/google_drive_service.dart';
import 'package:pockaw/core/services/widget_service/widget_sync_provider.dart';
import 'package:pockaw/core/utils/logger.dart';
import 'package:pockaw/features/authentication/presentation/riverpod/auth_provider.dart';
import 'package:pockaw/features/user_activity/data/enum/user_activity_action.dart';
import 'package:pockaw/features/user_activity/riverpod/user_activity_provider.dart';
import 'package:pockaw/features/wallet/riverpod/wallet_providers.dart';
import 'package:share_plus/share_plus.dart';
import 'package:toastification/toastification.dart';

final googleDriveServiceProvider = Provider<GoogleDriveService>(
  (ref) => GoogleDriveService(ref.watch(googleAuthServiceProvider)),
);

final backupControllerProvider =
    NotifierProvider<BackupController, BackupState>(BackupController.new);

/// Represents the status of the backup operation
enum BackupStatus { idle, loading, success, error }

/// Represents the result of a user's choice from a dialog
enum RestoreSource { googleDrive, localFile, cancel }

/// Immutable state class for the backup screen
class BackupState {
  final BackupStatus status;
  final String message;
  final String? localDirectory;
  final DateTime? lastLocalBackupTime;
  final DateTime? lastLocalRestoreTime;
  final String? driveDirectory;
  final DateTime? lastDriveBackupTime;
  final DateTime? lastDriveRestoreTime;
  final List<DriveFileSummary> driveBackups;
  final List<File> localBackups;

  const BackupState({
    this.status = BackupStatus.idle,
    this.message = '',
    this.localDirectory = '',
    this.lastLocalBackupTime,
    this.lastLocalRestoreTime,
    this.driveDirectory,
    this.lastDriveBackupTime,
    this.lastDriveRestoreTime,
    this.driveBackups = const [],
    this.localBackups = const [],
  });

  BackupState copyWith({
    BackupStatus? status,
    String? message,
    String? localDirectory,
    DateTime? lastLocalBackupTime,
    DateTime? lastLocalRestoreTime,
    String? driveDirectory,
    bool clearDriveInfo = false,
    DateTime? lastDriveBackupTime,
    DateTime? lastDriveRestoreTime,
    List<DriveFileSummary>? driveBackups,
    List<File>? localBackups,
  }) {
    return BackupState(
      status: status ?? this.status,
      message: message ?? this.message,
      localDirectory: localDirectory ?? this.localDirectory,
      lastLocalBackupTime: lastLocalBackupTime ?? this.lastLocalBackupTime,
      lastLocalRestoreTime: lastLocalRestoreTime ?? this.lastLocalRestoreTime,
      driveDirectory:
          clearDriveInfo ? null : (driveDirectory ?? this.driveDirectory),
      lastDriveBackupTime: clearDriveInfo
          ? null
          : (lastDriveBackupTime ?? this.lastDriveBackupTime),
      lastDriveRestoreTime:
          lastDriveRestoreTime ?? this.lastDriveRestoreTime,
      driveBackups:
          clearDriveInfo ? const [] : (driveBackups ?? this.driveBackups),
      localBackups: localBackups ?? this.localBackups,
    );
  }
}

class BackupController extends Notifier<BackupState> {
  late GoogleAuthService _authService;
  late GoogleDriveService _driveService;
  late DataBackupService _backupService;

  @override
  BackupState build() {
    _authService = ref.watch(googleAuthServiceProvider);
    _driveService = ref.watch(googleDriveServiceProvider);
    _backupService = ref.watch(dataBackupServiceProvider);

    // Refresh Drive backup info automatically whenever Google account changes
    ref.listen<GoogleAuthState>(googleAuthProvider, (previous, next) {
      if (next.isSignedIn && previous?.account?.id != next.account?.id) {
        fetchLastDriveBackupFile();
      } else if (!next.isSignedIn && (previous?.isSignedIn ?? false)) {
        state = state.copyWith(clearDriveInfo: true);
      }
    });

    Future.microtask(fetchLastBackup);
    return const BackupState();
  }

  void fetchLastBackup() {
    fetchLastLocalBackupFile();
    fetchLastDriveBackupFile();
  }

  // --- Drive Backup Flow ---
  Future<bool> backupToDrive({bool isArabic = true}) async {
    state = state.copyWith(
      status: BackupStatus.loading,
      message: isArabic
          ? 'جاري التحقق من صلاحية Google Drive...'
          : 'Checking Google Drive permissions...',
    );

    try {
      bool hasAccess = await _authService.hasDriveAccess();
      if (!hasAccess) {
        hasAccess = await _authService.requestDriveAccess();
      }

      if (!hasAccess) {
        state = state.copyWith(
          status: BackupStatus.error,
          message: isArabic
              ? 'لم يتم منح صلاحية الوصول إلى Google Drive.'
              : 'Permission denied.',
        );
        Toast.show(
          isArabic
              ? 'يرجى تسجيل الدخول ومنح صلاحية Google Drive لإتمام النسخ الاحتياطي.'
              : 'Please sign in and grant Google Drive access.',
          type: ToastificationType.warning,
        );
        return false;
      }

      state = state.copyWith(
        status: BackupStatus.loading,
        message: isArabic
            ? 'جاري تجهيز ملف النسخة الاحتياطية...'
            : 'Creating backup archive...',
      );

      final zip = await _backupService.createBackupZipFile(
        deleteImageBackupDirectory: true,
        deleteDataBackupFile: true,
        deleteBackupZipFile: false,
      );

      state = state.copyWith(
        status: BackupStatus.loading,
        message: isArabic
            ? 'جاري رفع النسخة إلى Google Drive...'
            : 'Uploading to Google Drive...',
      );

      final uploaded = await _driveService.uploadBackup(zip);
      final allDriveBackups = await _driveService.searchBackups();

      state = state.copyWith(
        status: BackupStatus.success,
        message: isArabic
            ? 'تم رفع النسخة الاحتياطية إلى Google Drive بنجاح!'
            : 'Backup uploaded to Google Drive successfully!',
        driveDirectory:
            '${GoogleDriveService.backupFolderName} / ${uploaded?.name ?? basename(zip.path)}',
        lastDriveBackupTime: uploaded?.modifiedTime ?? DateTime.now(),
        driveBackups: allDriveBackups,
      );

      ref.read(userActivityServiceProvider).logActivity(
            action: UserActivityAction.cloudBackupCreated,
            metadata: basename(zip.path),
            userId: ref.read(authStateProvider).id,
          );

      Toast.show(
        isArabic
            ? 'تم حفظ النسخة الاحتياطية على Google Drive بنجاح'
            : 'Backup uploaded to Google Drive successfully!',
        type: ToastificationType.success,
      );

      // Keep local copy list updated as well, or cleanup temp duplicate
      await fetchLastLocalBackupFile();
      return true;
    } on GoogleAuthException catch (e) {
      final msg = e.localizedMessage(isArabic: isArabic);
      state = state.copyWith(
        status: BackupStatus.error,
        message: msg,
      );
      Toast.show(msg, type: ToastificationType.error);
      return false;
    } catch (e, st) {
      Log.e('backupToDrive failed: $e\n$st', label: 'BackupController');
      state = state.copyWith(
        status: BackupStatus.error,
        message: 'Backup failed: $e',
      );

      ref.read(userActivityServiceProvider).logActivity(
            action: UserActivityAction.cloudBackupFailed,
            userId: ref.read(authStateProvider).id,
          );

      Toast.show(
        isArabic
            ? 'فشل رفع النسخة الاحتياطية إلى Google Drive.'
            : 'Google Drive backup failed.',
        type: ToastificationType.error,
      );
      return false;
    }
  }

  /// Create a local backup zip file and return the [File] if successful.
  Future<File?> backupLocally() async {
    state = state.copyWith(
      status: BackupStatus.loading,
      message: 'Creating local backup...',
    );

    try {
      final zip = await _backupService.createBackupZipFile(
        deleteDataBackupFile: true,
        deleteImageBackupDirectory: true,
        deleteBackupZipFile: false,
      );

      if (await zip.exists()) {
        final localFiles = await _backupService.getLocalBackupFiles();
        state = state.copyWith(
          status: BackupStatus.success,
          message: 'Backup saved to: ${zip.path}',
          localDirectory: zip.path,
          lastLocalBackupTime: DateTime.now(),
          localBackups: localFiles,
        );

        ref.read(userActivityServiceProvider).logActivity(
              action: UserActivityAction.backupCreated,
              metadata: zip.path,
              userId: ref.read(authStateProvider).id,
            );

        Toast.show(
          'تم حفظ النسخة الاحتياطية بنجاح',
          type: ToastificationType.success,
        );

        try {
          await SharePlus.instance.share(
            ShareParams(
              files: [XFile(zip.path, mimeType: 'application/zip')],
              text: 'SURRAH Backup - صُـرّة',
              subject: 'SURRAH Backup',
            ),
          );
        } catch (e) {
          Log.d('Share backup prompt dismissed or failed: $e',
              label: 'BackupController');
        }

        return zip;
      } else {
        state = state.copyWith(
          status: BackupStatus.error,
          message: 'Backup failed or cancelled.',
        );

        ref
            .read(userActivityServiceProvider)
            .logActivity(action: UserActivityAction.restoreFailed);

        Toast.show('Backup failed or cancelled.');
        return null;
      }
    } catch (e, st) {
      Log.e('backupLocally failed: $e\n$st', label: 'BackupController');
      await ref
          .read(userActivityServiceProvider)
          .logActivity(action: UserActivityAction.backupFailed);

      state = state.copyWith(
        status: BackupStatus.error,
        message: 'Backup failed: $e',
      );
      Toast.show('Backup failed');
      return null;
    }
  }

  // --- Drive Restore Flow (Step 1: List) ---
  Future<List<DriveFileSummary>> fetchDriveBackups({
    bool isArabic = true,
    bool silent = false,
  }) async {
    if (!silent) {
      state = state.copyWith(
        status: BackupStatus.loading,
        message: isArabic
            ? 'جاري البحث عن النسخ الاحتياطية في Google Drive...'
            : 'Searching Google Drive backups...',
      );
    }

    try {
      bool hasAccess = await _authService.hasDriveAccess();
      if (!hasAccess && !silent) {
        hasAccess = await _authService.requestDriveAccess();
      }
      if (!hasAccess) {
        state = state.copyWith(
          status: BackupStatus.idle,
          message: 'Permission denied',
        );
        return const [];
      }

      final backups = await _driveService.searchBackups();
      final latest = backups.isNotEmpty ? backups.first : null;

      state = state.copyWith(
        status: BackupStatus.idle,
        driveBackups: backups,
        driveDirectory: latest != null
            ? '${GoogleDriveService.backupFolderName} / ${latest.name}'
            : state.driveDirectory,
        lastDriveBackupTime: latest?.modifiedTime ?? state.lastDriveBackupTime,
        message: backups.isEmpty
            ? (isArabic
                ? 'لا توجد نسخ احتياطية محفوظة على Google Drive.'
                : 'No backups found on Google Drive.')
            : 'Found ${backups.length} backups.',
      );
      return backups;
    } on GoogleAuthException catch (e) {
      final msg = e.localizedMessage(isArabic: isArabic);
      state = state.copyWith(
        status: BackupStatus.error,
        message: msg,
      );
      if (!silent) {
        Toast.show(msg, type: ToastificationType.error);
      }
      return const [];
    } catch (e, st) {
      Log.e('fetchDriveBackups failed: $e\n$st', label: 'BackupController');
      state = state.copyWith(
        status: BackupStatus.error,
        message: 'Search failed: $e',
      );
      if (!silent) {
        Toast.show(
          isArabic
              ? 'تعذر جلب النسخ الاحتياطية من Google Drive.'
              : 'Could not fetch backups from Google Drive.',
          type: ToastificationType.error,
        );
      }
      return const [];
    }
  }

  // --- Drive Restore Flow (Step 2: Restore) ---
  Future<bool> restoreFromDrive(String fileId, {bool isArabic = true}) async {
    state = state.copyWith(
      status: BackupStatus.loading,
      message: isArabic
          ? 'جاري تنزيل النسخة الاحتياطية من Google Drive...'
          : 'Downloading backup from Google Drive...',
    );
    File? file;
    try {
      file = await _driveService.downloadBackup(fileId);
      if (file == null) throw Exception('Download failed');

      state = state.copyWith(
        status: BackupStatus.loading,
        message: isArabic
            ? 'جاري استعادة كافة البيانات...'
            : 'Restoring your data...',
      );

      final success = await _backupService.restoreDataFromFile(file);

      if (!success) {
        state = state.copyWith(
          status: BackupStatus.error,
          message: 'Restore process failed.',
        );
        ref.read(userActivityServiceProvider).logActivity(
              action: UserActivityAction.cloudRestoreFailed,
              userId: ref.read(authStateProvider).id,
            );
        Toast.show(
          isArabic
              ? 'فشلت استعادة البيانات من النسخة الاحتياطية.'
              : 'Restore from Google Drive failed.',
          type: ToastificationType.error,
        );
        return false;
      }

      // Reload restored user profile & active wallet
      final userRow = await ref.read(userDaoProvider).getFirstUser();
      if (userRow != null) {
        var restoredUser = userRow.toModel();
        final googleUser = ref.read(googleAuthProvider).account;
        if ((restoredUser.profilePicture == null ||
                restoredUser.profilePicture!.isEmpty) &&
            googleUser?.photoUrl != null) {
          restoredUser = restoredUser.copyWith(
            profilePicture: googleUser!.photoUrl,
          );
        }
        await ref.read(authStateProvider.notifier).setUser(restoredUser);
      }

      await ref.read(activeWalletProvider.notifier).setDefaultWallet();
      await ref.read(widgetSyncProvider).syncWidgetData();

      state = state.copyWith(
        status: BackupStatus.success,
        message: isArabic
            ? 'تمت استعادة البيانات من Google Drive بنجاح!'
            : 'Restore from Google Drive complete!',
        lastDriveRestoreTime: DateTime.now(),
      );

      ref.read(userActivityServiceProvider).logActivity(
            action: UserActivityAction.cloudBackupRestored,
            metadata: fileId,
            userId: ref.read(authStateProvider).id,
          );

      Toast.show(
        isArabic
            ? 'تمت استعادة كافة بياناتك من Google Drive بنجاح!'
            : 'Data restored from Google Drive successfully!',
        type: ToastificationType.success,
      );

      return true;
    } catch (e, st) {
      Log.e('restoreFromDrive failed: $e\n$st', label: 'BackupController');
      state = state.copyWith(
        status: BackupStatus.error,
        message: 'Restore failed: $e',
      );
      Toast.show(
        isArabic
            ? 'حدث خطأ أثناء الاستعادة من Google Drive.'
            : 'Restore from Google Drive error.',
        type: ToastificationType.error,
      );
      return false;
    } finally {
      if (file != null && await file.exists()) {
        try {
          await file.delete();
        } catch (_) {}
      }
    }
  }

  /// Delete a specific cloud backup from Google Drive
  Future<bool> deleteDriveBackup(String fileId, {bool isArabic = true}) async {
    final deleted = await _driveService.deleteBackup(fileId);
    if (deleted) {
      final remaining =
          state.driveBackups.where((b) => b.id != fileId).toList();
      final latest = remaining.isNotEmpty ? remaining.first : null;
      state = state.copyWith(
        driveBackups: remaining,
        driveDirectory: latest != null
            ? '${GoogleDriveService.backupFolderName} / ${latest.name}'
            : null,
        lastDriveBackupTime: latest?.modifiedTime,
        clearDriveInfo: remaining.isEmpty,
      );
      Toast.show(
        isArabic
            ? 'تم حذف النسخة الاحتياطية من Google Drive'
            : 'Backup deleted from Google Drive',
        type: ToastificationType.info,
      );
    }
    return deleted;
  }

  /// Restore last backup from google drive
  Future<bool> restoreLastBackupFromDrive({bool isArabic = true}) async {
    final backups = await fetchDriveBackups(isArabic: isArabic, silent: true);
    if (backups.isEmpty) return false;
    return restoreFromDrive(backups.first.id, isArabic: isArabic);
  }

  // --- Local Restore Flow ---
  Future<bool> restoreFromFile(File file) async {
    state = state.copyWith(
      status: BackupStatus.loading,
      message: 'Restoring data...',
    );

    try {
      final success = await _backupService.restoreDataFromFile(file);

      if (!success) {
        state = state.copyWith(
          status: BackupStatus.error,
          message: 'Restore failed. The backup file may be corrupt.',
        );

        ref
            .read(userActivityServiceProvider)
            .logActivity(action: UserActivityAction.restoreFailed);

        Toast.show('Restore failed');
        return false;
      }

      Toast.show('Starting restore...');

      final userRow = await ref.read(userDaoProvider).getFirstUser();
      if (userRow == null) {
        state = state.copyWith(
          status: BackupStatus.error,
          message: 'Restore failed.',
        );

        ref
            .read(userActivityServiceProvider)
            .logActivity(action: UserActivityAction.restoreFailed);

        Toast.show('Restore failed', type: ToastificationType.error);
        return false;
      }

      final userModel = userRow.toModel();
      await ref.read(authStateProvider.notifier).setUser(userModel);
      await ref.read(activeWalletProvider.notifier).setDefaultWallet();
      await ref.read(widgetSyncProvider).syncWidgetData();

      await Future.delayed(const Duration(milliseconds: 800));

      state = state.copyWith(
        status: BackupStatus.success,
        message: 'Restore complete!',
        lastLocalRestoreTime: DateTime.now(),
      );

      ref
          .read(userActivityServiceProvider)
          .logActivity(action: UserActivityAction.backupRestored);

      Toast.show(
        'Data restored successfully! refreshing app...',
        type: ToastificationType.success,
      );

      return true;
    } catch (e, st) {
      Log.e('restoreFromFile failed: $e\n$st', label: 'BackupController');

      state = state.copyWith(
        status: BackupStatus.error,
        message: 'Restore failed.',
      );

      ref
          .read(userActivityServiceProvider)
          .logActivity(action: UserActivityAction.restoreFailed);

      Toast.show('Restore failed', type: ToastificationType.error);
      return false;
    }
  }

  Future<bool> restoreFromLocalFile() async {
    state = state.copyWith(
      status: BackupStatus.loading,
      message: 'Waiting for file selection...',
    );

    try {
      final file = await _backupService.pickBackupZipFile();
      if (file == null) {
        state = state.copyWith(status: BackupStatus.idle);
        return false;
      }

      return restoreFromFile(file);
    } catch (e, st) {
      Log.e('restoreFromLocalFile failed: $e\n$st', label: 'BackupController');

      state = state.copyWith(
        status: BackupStatus.error,
        message: 'Restore failed.',
      );

      ref
          .read(userActivityServiceProvider)
          .logActivity(action: UserActivityAction.restoreFailed);

      Toast.show('Restore failed', type: ToastificationType.error);
      return false;
    }
  }

  Future<bool> restoreLatestLocalBackup() async {
    final file = await _backupService.getLatestLocalBackupFile();
    if (file == null) {
      Toast.show('No local backup found');
      return false;
    }
    return restoreFromFile(file);
  }

  Future<void> shareBackup(File file) async {
    try {
      if (await file.exists()) {
        await SharePlus.instance.share(
          ShareParams(
            files: [XFile(file.path, mimeType: 'application/zip')],
            text: 'SURRAH Backup - صُـرّة',
            subject: 'SURRAH Backup',
          ),
        );
      } else {
        Toast.show('Backup file not found');
      }
    } catch (e) {
      Log.e('shareBackup failed: $e', label: 'BackupController');
    }
  }

  Future<void> fetchLastLocalBackupFile() async {
    final localFiles = await _backupService.getLocalBackupFiles();

    final user = ref.read(authStateProvider);
    final uid = user.id;
    DateTime? lastBackupTime;
    String? localDirectory;

    if (localFiles.isNotEmpty) {
      final latest = localFiles.first;
      localDirectory = latest.path;
      lastBackupTime = latest.lastModifiedSync();
    }

    if (uid != null) {
      final dao = ref.read(userActivityDaoProvider);
      final activities = await dao.getByUserId(uid);

      final backupActionNames = {
        UserActivityAction.backupCreated.nameAsString,
        UserActivityAction.backupFailed.nameAsString,
      };

      final list = activities
          .where((a) => backupActionNames.contains(a.action))
          .toList();
      if (list.isNotEmpty) {
        list.sort((a, b) => b.timestamp.compareTo(a.timestamp));
        final latestActivity = list.first;
        if (latestActivity.action ==
            UserActivityAction.backupCreated.nameAsString) {
          lastBackupTime = latestActivity.timestamp;
          if (latestActivity.metadata != null) {
            localDirectory = latestActivity.metadata;
          }
        }
      }
    }

    state = state.copyWith(
      localBackups: localFiles,
      localDirectory: localDirectory,
      lastLocalBackupTime: lastBackupTime,
    );
  }

  Future<void> fetchLastDriveBackupFile() async {
    if (kIsWeb || Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
      return;
    }
    if (!(await _authService.hasDriveAccess())) return;

    try {
      final backups = await _driveService.searchBackups();
      final latest = backups.isNotEmpty ? backups.first : null;
      state = state.copyWith(
        driveDirectory: latest != null
            ? '${GoogleDriveService.backupFolderName} / ${latest.name}'
            : null,
        lastDriveBackupTime: latest?.modifiedTime,
        driveBackups: backups,
        status: BackupStatus.idle,
      );
    } catch (e) {
      Log.d('fetchLastDriveBackupFile skipped: $e', label: 'BackupController');
    }
  }

  Future<RestoreSource> onRestoreButtonPressed() async {
    return RestoreSource.googleDrive;
  }
}
