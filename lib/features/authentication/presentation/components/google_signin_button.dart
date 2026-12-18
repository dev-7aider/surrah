import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:pockaw/core/constants/app_colors.dart';
import 'package:pockaw/core/constants/app_radius.dart';
import 'package:pockaw/core/constants/app_spacing.dart';
import 'package:pockaw/core/constants/app_text_styles.dart';
import 'package:pockaw/core/extensions/text_style_extensions.dart';
import 'package:pockaw/core/services/connectivity_service/connectivity_service.dart';
import 'package:pockaw/core/services/google/google_auth_service.dart';
import 'package:pockaw/features/authentication/presentation/riverpod/auth_provider.dart';

class GoogleSignInButton extends ConsumerWidget {
  const GoogleSignInButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (kIsWeb || (!Platform.isAndroid && !Platform.isIOS)) {
      return const SizedBox.shrink();
    }

    final connectionStatus = ref.watch(connectionStatusProvider);
    final googleState = ref.watch(googleAuthProvider);
    final isOffline = connectionStatus.value == ConnectionStatus.offline;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';

    return Opacity(
      opacity: isOffline ? 0.55 : 1.0,
      child: Material(
        color: context.secondaryBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.radius12),
          side: BorderSide(
            color: context.secondaryBorderLighter,
            width: 0.8,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: (isOffline || googleState.isLoading)
              ? null
              : () => ref
                  .read(authStateProvider.notifier)
                  .signInWithGoogle(context: context),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.spacing16,
              vertical: 14,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (googleState.isLoading)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  )
                else
                  Image.asset(
                    'assets/icon/search.png',
                    width: 20,
                    height: 20,
                  ),
                const Gap(AppSpacing.spacing12),
                Flexible(
                  child: Text(
                    isAr
                        ? 'المتابعة باستخدام حساب Google (نسخ سحابي)'
                        : 'Continue with Google (Cloud Backup)',
                    style: AppTextStyles.body3.bold.copyWith(
                      color: context.colors.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
