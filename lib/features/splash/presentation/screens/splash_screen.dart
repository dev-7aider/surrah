import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lottie/lottie.dart';
import 'package:pockaw/core/database/database_provider.dart';
import 'package:pockaw/core/router/app_router.dart';
import 'package:pockaw/core/router/routes.dart';
import 'package:pockaw/core/services/device_info/device_info.dart';
import 'package:pockaw/core/services/package_info/package_info_provider.dart';
import 'package:pockaw/core/services/widget_service/widget_service.dart';
import 'package:pockaw/core/services/widget_service/widget_sync_provider.dart';
import 'package:pockaw/core/utils/logger.dart';
import 'package:pockaw/features/authentication/presentation/riverpod/auth_provider.dart';
import 'package:pockaw/features/user_activity/data/enum/user_activity_action.dart';
import 'package:pockaw/features/user_activity/riverpod/user_activity_provider.dart';

class SplashScreen extends HookConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final controller = useAnimationController(
      duration: const Duration(milliseconds: 3500),
    );
    final animationDone = useMemoized(() => Completer<void>());

    useEffect(() {
      var navigated = false;

      void statusListener(AnimationStatus status) {
        if (status == AnimationStatus.completed &&
            !animationDone.isCompleted) {
          animationDone.complete();
        }
      }

      controller.addStatusListener(statusListener);

      Future<void> initializeAndNavigate() async {
        final auth = ref.read(authStateProvider.notifier);
        final userFuture = auth.getSession();

        unawaited(
          Future.microtask(() async {
            try {
              ref.read(databaseProvider);
              ref.read(deviceInfoUtilProvider);

              final packageInfoService = ref.read(packageInfoServiceProvider);
              await packageInfoService.init();

              final user = await userFuture;
              final userActivityService = ref.read(userActivityServiceProvider);
              await userActivityService.logActivity(
                action: UserActivityAction.appLaunched,
              );
              if (user != null) {
                await userActivityService.logActivity(
                  action: UserActivityAction.signInWithSession,
                );
              }

              await WidgetService.initialize();
              ref.read(widgetSyncProvider).syncWidgetData();

              if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
                final file = await Log.getLogFile();
                file?.delete();
              }
            } catch (e) {
              debugPrint('Splash background warm-up error: $e');
            }
          }),
        );

        final user = await userFuture;

        await Future.any([
          animationDone.future,
          Future<void>.delayed(const Duration(milliseconds: 4100)),
        ]);

        if (navigated) return;
        navigated = true;

        final navContext = rootNavKey.currentContext ??
            (context.mounted ? context : null);
        if (navContext != null && navContext.mounted) {
          final destination = user == null ? Routes.onboarding : Routes.main;
          GoRouter.of(navContext).go(destination);
        }
      }

      initializeAndNavigate();

      return () {
        navigated = true;
        controller.removeStatusListener(statusListener);
      };
    }, const []);

    final surfaceColor = Theme.of(context).colorScheme.surface;
    final overlayStyle = isDark
        ? SystemUiOverlayStyle.light.copyWith(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: surfaceColor,
            systemNavigationBarIconBrightness: Brightness.light,
          )
        : SystemUiOverlayStyle.dark.copyWith(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: surfaceColor,
            systemNavigationBarIconBrightness: Brightness.dark,
          );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Scaffold(
        backgroundColor: surfaceColor,
        body: Center(
          child: RepaintBoundary(
            child: SizedBox(
              width: 240,
              height: 240,
              child: Lottie.asset(
                'assets/lottie/money_bag_splash.json',
                controller: controller,
                fit: BoxFit.contain,
                frameRate: FrameRate.max,
                filterQuality: FilterQuality.high,
                onLoaded: (composition) {
                  final reduceMotion =
                      MediaQuery.maybeDisableAnimationsOf(context) ?? false;
                  controller.duration = reduceMotion
                      ? const Duration(milliseconds: 900)
                      : composition.duration;
                  controller.forward(from: 0);
                },
                errorBuilder: (context, error, stackTrace) {
                  if (!animationDone.isCompleted) {
                    Future<void>.delayed(
                      const Duration(milliseconds: 1200),
                      () {
                        if (!animationDone.isCompleted) {
                          animationDone.complete();
                        }
                      },
                    );
                  }
                  return Image.asset(
                    'assets/icon/app-icon.png',
                    width: 140,
                    height: 140,
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
