import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pockaw/core/components/bottom_sheets/alert_bottom_sheet.dart';
import 'package:pockaw/core/components/dialogs/toast.dart';
import 'package:pockaw/core/constants/app_text_styles.dart';
import 'package:pockaw/core/database/daos/user_dao.dart';
import 'package:pockaw/core/database/database_provider.dart';
import 'package:pockaw/core/extensions/date_time_extension.dart';
import 'package:pockaw/core/extensions/popup_extension.dart';
import 'package:pockaw/core/router/routes.dart';
import 'package:pockaw/core/services/connectivity_service/connectivity_service.dart';
import 'package:pockaw/core/services/google/google_auth_service.dart';
import 'package:pockaw/core/services/keyboard_service/virtual_keyboard_service.dart';
import 'package:pockaw/core/utils/locale_utils.dart';
import 'package:pockaw/core/utils/logger.dart';
import 'package:pockaw/features/authentication/data/repositories/user_repository.dart';
import 'package:pockaw/features/authentication/data/models/user_model.dart';
import 'package:pockaw/features/backup_and_restore/presentation/riverpod/backup_controller.dart';
import 'package:pockaw/features/currency_picker/presentation/riverpod/currency_picker_provider.dart';
import 'package:pockaw/features/user_activity/data/enum/user_activity_action.dart';
import 'package:pockaw/features/user_activity/riverpod/user_activity_provider.dart';
import 'package:pockaw/features/wallet/data/model/wallet_model.dart';
import 'package:pockaw/features/wallet/riverpod/wallet_providers.dart';
import 'package:pockaw/core/services/widget_service/presentation/add_widget_prompt_bottom_sheet.dart';
import 'package:pockaw/core/services/widget_service/widget_sync_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toastification/toastification.dart';

// Provider for the UserDao
final userDaoProvider = Provider<UserDao>((ref) {
  final db = ref.watch(databaseProvider);
  return db.userDao;
});

final authProvider = FutureProvider<UserModel?>((ref) async {
  return await ref.read(authStateProvider.notifier).getSession();
});

/// Migrated from StateNotifier to Notifier (Riverpod 3 pattern)
class AuthNotifier extends Notifier<UserModel> {
  bool isLoading = false;

  @override
  UserModel build() {
    return UserRepository.dummy;
  }

  Future<void> setUser(UserModel user) async {
    state = user;
    Log.d(state.toJson(), label: 'existing user state');
    await _setSession();
  }

  Future<void> setImage(String? imagePath) async {
    state = state.copyWith(profilePicture: imagePath);
    await _setSession();
  }

  Future<void> signInWithGoogle({
    required BuildContext context,
  }) async {
    KeyboardService.closeKeyboard();
    final isAr = Localizations.localeOf(context).languageCode == 'ar';

    final connectionStatus = ref.read(connectionStatusProvider);
    if (connectionStatus.value == ConnectionStatus.offline) {
      Toast.show(
        isAr
            ? 'لا يوجد اتصال بالإنترنت. تحقق من الشبكة وحاول مجدداً.'
            : 'No internet connection. Please check your connection and try again.',
        type: ToastificationType.error,
      );
      return;
    }

    await ref.read(googleAuthProvider.notifier).signIn(
      onSuccess: (account) async {
        if (!context.mounted) return;
        Log.d('Google Sign-In succeeded: ${account.email}', label: 'GoogleAuth');

        final displayName = (account.displayName != null &&
                account.displayName!.trim().isNotEmpty)
            ? account.displayName!.trim()
            : account.email.split('@').first;

        // Check if this Google account already has a cloud backup on Google Drive
        final backupNotifier = ref.read(backupControllerProvider.notifier);
        final cloudBackups = await backupNotifier.fetchDriveBackups(
          isArabic: isAr,
          silent: true,
        );

        if (cloudBackups.isNotEmpty && context.mounted) {
          final latest = cloudBackups.first;
          final dateLabel = latest.modifiedTime != null
              ? latest.modifiedTime!.toLocal().toDayMonthYearTime12Hour()
              : (isAr ? 'نسخة سابقة' : 'Previous backup');

          bool choseRestore = false;
          await context.openBottomSheet<void>(
            isScrollControlled: false,
            child: AlertBottomSheet(
              context: context,
              title: isAr
                  ? 'تم العثور على نسخة احتياطية'
                  : 'Cloud Backup Found',
              confirmText: isAr ? 'استعادة بياناتي' : 'Restore Data',
              cancelText: isAr ? 'البدء من جديد' : 'Start Fresh',
              content: Text(
                isAr
                    ? 'وجدنا نسخة احتياطية محفوظة في حسابك (${account.email}) بتاريخ $dateLabel (${latest.formattedSize}).\n\nهل تريد استعادة كافة بياناتك ومحافظك واشتراكاتك الآن؟'
                    : 'We found a backup on your Google Drive (${account.email}) from $dateLabel (${latest.formattedSize}).\n\nWould you like to restore all your data now?',
                style: AppTextStyles.body3,
                textAlign: TextAlign.center,
              ),
              onConfirm: () {
                choseRestore = true;
                context.pop();
              },
            ),
          );

          if (choseRestore && context.mounted) {
            final restored = await backupNotifier.restoreFromDrive(
              latest.id,
              isArabic: isAr,
            );
            if (restored && context.mounted) {
              context.replace(Routes.main);
              return;
            }
          }
        }

        if (!context.mounted) return;
        await signInOrRegister(
          context: context,
          username: displayName,
          email: account.email,
          profilePicture: account.photoUrl,
        );
      },
      onError: (err) {
        if (context.mounted) {
          Toast.show(
            err.localizedMessage(isArabic: isAr),
            type: ToastificationType.error,
          );
        }
      },
    );
  }

  Future<void> startJourney({
    required BuildContext context,
    required String username,
    String? email,
    String? profilePicture,
  }) async {
    KeyboardService.closeKeyboard();
    isLoading = true;

    await signInOrRegister(
      context: context,
      username: username,
      email: email,
      profilePicture: profilePicture,
    );

    isLoading = false;
  }

  /// Initiates the user journey process
  ///
  /// Validates the username, creates a user profile, saves it, and navigates to main screen.
  /// Uses AsyncNotifier state to represent loading / error / data states.
  Future<void> signInOrRegister({
    required BuildContext context,
    required String username,
    String? email,
    String? profilePicture,
  }) async {
    try {
      KeyboardService.closeKeyboard();

      // Validate username
      if (username.trim().isEmpty) {
        if (context.mounted) {
          final isAr = Localizations.localeOf(context).languageCode == 'ar';
          Toast.show(
            isAr
                ? 'يرجى إدخال اسمك للمتابعة.'
                : 'Please enter your name to continue.',
            type: ToastificationType.error,
          );
        }
        return;
      }

      String userEmail =
          email ??
          '${username.trim().toLowerCase().replaceAll(' ', '_')}@mail.com';

      state = UserModel(
        name: username.trim(),
        email: userEmail,
        profilePicture: profilePicture,
        createdAt: DateTime.now(),
      );

      // Find existing user
      final db = ref.read(databaseProvider);
      await getSession(userEmail);
      bool userExists = state.id != null;
      Log.d('User exists: ${state.id}', label: 'sign in or register');

      if (userExists) {
        await _setSession();
        // find wallet by user id and set active wallet
        final wallet = await db.walletDao.getWalletByUserId(state.id ?? 0);
        if (wallet != null) {
          ref
              .read(activeWalletProvider.notifier)
              .setActiveWalletByID(wallet.id);
        }

        ref
            .read(userActivityServiceProvider)
            .logActivity(action: UserActivityAction.signIn);
      } else {
        await _setSession();
        final currentActiveWallet = ref.read(activeWalletProvider).asData?.value;
        if (currentActiveWallet != null) {
          // If a wallet was created or configured in onboarding, link it to the new user ID if needed
          final updatedWallet = currentActiveWallet.copyWith(userId: state.id);
          if (updatedWallet.id != null) {
            await db.walletDao.updateWallet(updatedWallet);
            ref.read(activeWalletProvider.notifier).updateActiveWallet(updatedWallet);
          } else {
            int walletID = await db.walletDao.addWallet(updatedWallet);
            ref.read(activeWalletProvider.notifier).setActiveWalletByID(walletID);
          }
        } else {
          final currencyNotifier = ref.read(currenciesStaticProvider.notifier);
          final deviceRegion = await getDeviceRegion();
          final selectedCurrency = currencyNotifier.getCurrencyByISOCode(
            deviceRegion,
          );

          Log.d(selectedCurrency.toJson(), label: 'selected currency');
          ref.read(currencyProvider.notifier).setCurrency(selectedCurrency);

          final wallet = WalletModel(
            userId: state.id,
            currency: selectedCurrency.isoCode,
          );
          int walletID = await db.walletDao.addWallet(wallet);
          Log.d(wallet.toJson(), label: 'selected wallet');
          ref.read(activeWalletProvider.notifier).setActiveWalletByID(walletID);
        }

        ref
            .read(userActivityServiceProvider)
            .logActivity(action: UserActivityAction.journeyStarted);
      }

      // Sync widget with latest wallet info
      await ref.read(widgetSyncProvider).syncWidgetData();

      // Check if user should be prompted to add home screen widget
      final prefs = await SharedPreferences.getInstance();
      final hasSeenWidgetPrompt =
          prefs.getBool('has_seen_widget_prompt') ?? false;

      if (!hasSeenWidgetPrompt && context.mounted) {
        // Persist immediately so barrier-tap, swipe-down, or back key never traps the user in a loop
        await prefs.setBool('has_seen_widget_prompt', true);
        if (context.mounted) {
          await AddWidgetPromptBottomSheet.show(context);
        }
        if (context.mounted) {
          context.replace(Routes.main);
        }
        return;
      }

      // Navigate to main screen
      if (context.mounted) {
        context.replace(Routes.main);
      }
    } catch (e, stackTrace) {
      Log.e(stackTrace.toString(), label: 'sign in or register');
      if (context.mounted) {
        Toast.show(
          'An error occurred. Please try again.',
          type: ToastificationType.error,
        );
      }
    }
  }

  UserModel getUser() => state;

  Future<void> _setSession() async {
    final prefs = await SharedPreferences.getInstance();
    final userDao = ref.read(userDaoProvider);
    final existingUser = await userDao.getUserByEmail(state.email);
    Log.d(existingUser?.toJson(), label: 'existing user');

    if (existingUser != null) {
      // Update the user, ensuring the ID from the database is preserved
      await userDao.updateUser(
        state.copyWith(id: existingUser.id).toCompanion(),
      );
      Log.i(state.toJson(), label: 'updated user session');
    } else {
      // Insert a new user
      final newId = await userDao.insertUser(state.toCompanion());
      state = state.copyWith(id: newId); // Update state with the new ID from DB
      Log.i(state.toJson(), label: 'created user session');
    }

    prefs.setString('user', jsonEncode(state.toJson()));
  }

  Future<UserModel?> getSession([String? email]) async {
    final prefs = await SharedPreferences.getInstance();
    // get user from preferences and convert to UserModel
    final userString = prefs.getString('user');
    UserModel? userModel;

    if (userString != null) {
      try {
        final userJson = jsonDecode(userString);
        userModel = UserModel.fromJson(userJson);
        state = userModel;
        Log.i(userModel.toJson(), label: 'user session from prefs');
      } catch (e) {
        Log.e('Failed to parse user from prefs: $e');
      }

      // Populate currencies and verify/refresh user from DB in the background
      unawaited(() async {
        await selectDefaultCurrency();
        final userDao = ref.read(userDaoProvider);
        final userFromDb = await userDao.getUserByEmail(
          userModel?.email ?? email ?? '',
        );
        if (userFromDb != null) {
          state = userFromDb.toModel();
          Log.i(state.toJson(), label: 'user session refreshed from db');
        }
      }());

      return userModel;
    }

    // No user in prefs, warm up currencies in background
    unawaited(selectDefaultCurrency());
    Log.i(null, label: 'no user session in db');
    return null;
  }

  Future<void> selectDefaultCurrency() async {
    try {
      final currencyList = await ref.read(currenciesProvider.future);
      ref.read(currenciesStaticProvider.notifier).setCurrencies(currencyList);
      Log.d(currencyList.length, label: 'currencies populated');
    } catch (e) {
      Log.e(
        'Failed to load currencies for static provider',
        label: 'currencies',
      );
    }
  }

  Future<void> deleteUser() async {
    final userDao = ref.read(userDaoProvider);
    await userDao.deleteAllUsers();
  }

  Future<void> clearDatabase() async {
    final db = ref.read(databaseProvider);
    await db.clearAllTables();
    await db.populateCategories();

    await ref
        .read(userActivityServiceProvider)
        .logActivity(action: UserActivityAction.databaseCleared);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user');

    await ref
        .read(userActivityServiceProvider)
        .logActivity(action: UserActivityAction.signOut);

    // reset all providers
    ref.read(activeWalletProvider.notifier).reset();

    await ref.read(googleAuthProvider.notifier).signOut();

    state = UserRepository.dummy;
  }

  Future<void> deleteData() async {
    // reset all providers
    ref.read(activeWalletProvider.notifier).reset();

    await logout();
    await deleteUser();
    await clearDatabase();
  }
}

/// Replace StateNotifierProvider with NotifierProvider
final authStateProvider = NotifierProvider<AuthNotifier, UserModel>(
  AuthNotifier.new,
);
