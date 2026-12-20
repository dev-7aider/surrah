import 'dart:async';
import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:pockaw/core/constants/app_colors.dart';
import 'package:pockaw/core/constants/app_constants.dart';
import 'package:pockaw/core/constants/app_text_styles.dart';
import 'package:pockaw/core/router/app_router.dart';
import 'package:pockaw/features/theme_switcher/presentation/riverpod/theme_mode_provider.dart';
import 'package:pockaw/firebase_options.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:toastification/toastification.dart';

import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:pockaw/core/localization/locale_provider.dart';
import 'package:pockaw/l10n/app_localizations.dart';

import 'package:home_widget/home_widget.dart';
import 'package:pockaw/core/constants/app_font_families.dart';
import 'package:pockaw/core/services/notification_service/notification_service.dart';
import 'package:pockaw/core/services/widget_service/widget_service.dart';
import 'package:pockaw/core/services/widget_service/widget_sync_provider.dart';
import 'package:pockaw/core/services/notification_service/notification_sync_provider.dart';

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  static GlobalKey<NavigatorState> rootKey = GlobalKey<NavigatorState>();

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  StreamSubscription<Uri?>? _widgetSubscription;
  Timer? _deferredSyncTimer;
  bool _backgroundSyncEnabled = false;

  @override
  void initState() {
    super.initState();
    // Defer platform channels & SQLite stream watchers until the Lottie splash
    // animation is already running smoothly on screen.
    _deferredSyncTimer = Timer(const Duration(milliseconds: 650), () async {
      if (!kIsWeb && Platform.isAndroid && Firebase.apps.isEmpty) {
        try {
          await Firebase.initializeApp(
            options: DefaultFirebaseOptions.currentPlatform,
          );
        } catch (e) {
          debugPrint('Firebase init note: $e');
        }
      }
      await WidgetService.initialize();
      await NotificationService.initialize();
      if (!mounted) return;
      _initHomeWidgetDeepLinks();
      setState(() {
        _backgroundSyncEnabled = true;
      });
    });
  }

  Future<void> _initHomeWidgetDeepLinks() async {
    _widgetSubscription = HomeWidget.widgetClicked.listen((uri) {
      if (uri != null) {
        handleWidgetUri(uri);
      }
    });

    final initialUri = await WidgetService.getInitiallyLaunchedUrl();
    if (initialUri != null) {
      handleWidgetUri(initialUri);
    }
  }

  @override
  void dispose() {
    _deferredSyncTimer?.cancel();
    _widgetSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_backgroundSyncEnabled) {
      ref.watch(autoWidgetSyncProvider);
      ref.watch(autoNotificationSyncProvider);
    }
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeNotifierProvider);

    return ToastificationWrapper(
      child: MaterialApp.router(
        onGenerateTitle: (context) =>
            AppLocalizations.of(context).appName,
        debugShowCheckedModeBanner: false,
        theme: _buildTheme(Brightness.light, locale: locale),
        darkTheme: _buildTheme(Brightness.dark, locale: locale),
        themeMode: themeMode,
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => ResponsiveBreakpoints.builder(
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: MediaQuery.of(
                context,
              ).textScaler.clamp(minScaleFactor: 0.8, maxScaleFactor: 1.2),
            ),
            child: child!,
          ),
          breakpoints: [
            const Breakpoint(
              start: 0,
              end: AppConstants.mobileBreakpointEnd,
              name: MOBILE,
            ),
            const Breakpoint(
              start: AppConstants.tabletBreakpointStart,
              end: AppConstants.tabletBreakpointEnd,
              name: TABLET,
            ),
            const Breakpoint(
              start: AppConstants.desktopBreakpointStart,
              end: AppConstants.desktopBreakpointEnd,
              name: DESKTOP,
            ),
            const Breakpoint(
              start: AppConstants.fourKBreakpointStart,
              end: double.infinity,
              name: '4K',
            ),
          ],
        ),
        routerConfig: router,
      ),
    );
  }

  ThemeData _buildTheme(Brightness brightness, {Locale? locale}) {
    final isArabic = locale?.languageCode == 'ar';
    final activeFontFamily =
        isArabic ? AppFontFamilies.tajawal : AppConstants.fontFamilyPrimary;

    final colorScheme = brightness == Brightness.light
        ? const ColorScheme.light(
            primary: AppColors.primary,
            primaryContainer: AppColors.primary100,
            secondary: AppColors.secondary,
            secondaryContainer: AppColors.secondaryAlpha10,
            tertiary: AppColors.tertiary,
            tertiaryContainer: AppColors.tertiary100,
            error: AppColors.red,
            surface: AppColors.light,
            outline: Color(0x24545454),
            outlineVariant: Color(0x11545454),
          )
        : const ColorScheme.dark(
            primary: AppColors.primary400,
            primaryContainer: AppColors.primary900,
            secondary: AppColors.secondary400,
            secondaryContainer: AppColors.secondaryAlpha25,
            tertiary: AppColors.tertiary400,
            tertiaryContainer: AppColors.tertiary900,
            error: AppColors.red400,
            surface: AppColors.dark,
            outline: Color(0x24FFFFFF),
            outlineVariant: Color(0x14FFFFFF),
          );

    // Use FlexThemeData.dark for the dark theme.
    final baseTheme = brightness == Brightness.light
        ? FlexThemeData.light(
            colorScheme: colorScheme,
            useMaterial3: true,
            fontFamily: activeFontFamily,
            fontFamilyFallback: const [AppFontFamilies.tajawal],
          )
        : FlexThemeData.dark(
            colorScheme: colorScheme,
            useMaterial3: true,
            fontFamily: activeFontFamily,
            fontFamilyFallback: const [AppFontFamilies.tajawal],
          );

    final subtleDividerColor = brightness == Brightness.light
        ? const Color(0x11545454)
        : const Color(0x14FFFFFF);

    return baseTheme.copyWith(
      dividerColor: subtleDividerColor,
      dividerTheme: DividerThemeData(
        color: subtleDividerColor,
        thickness: 0.6,
        space: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 46),
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 20),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(64, 46),
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 20),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 44),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 18),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 40),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: BorderSide(color: colorScheme.outline, width: 0.8),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: BorderSide(color: colorScheme.outline, width: 0.8),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.0),
        ),
        hintStyle: AppTextStyles.body3,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: brightness == Brightness.light
            ? AppColors.neutral50
            : AppColors.neutral950,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: colorScheme.shadow.withAlpha(180),
        dragHandleColor: brightness == Brightness.light
            ? AppColors.neutral200
            : AppColors.neutral700,
        dragHandleSize: const Size(36, 2.5),
      ),
    );
  }
}
