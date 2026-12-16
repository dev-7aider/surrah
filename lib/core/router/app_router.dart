import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import 'package:pockaw/core/components/placeholders/placeholder_screen.dart';

import 'package:pockaw/core/router/authentication_router.dart';
import 'package:pockaw/core/router/budget_router.dart';
import 'package:pockaw/core/router/category_router.dart';
import 'package:pockaw/core/router/currency_router.dart';
import 'package:pockaw/core/router/debt_router.dart';
import 'package:pockaw/core/router/goal_router.dart'; // ← import your GoalRouter
import 'package:pockaw/core/router/khums_router.dart';
import 'package:pockaw/core/router/onboarding_router.dart';
import 'package:pockaw/core/router/planned_purchases_router.dart';
import 'package:pockaw/core/router/report_router.dart';
import 'package:pockaw/core/router/routes.dart';
import 'package:pockaw/core/router/settings_router.dart';
import 'package:pockaw/core/router/subscription_router.dart';
import 'package:pockaw/core/router/transaction_router.dart';
import 'package:pockaw/core/router/wallet_router.dart';
import 'package:pockaw/features/splash/presentation/screens/splash_screen.dart';

final rootNavKey = GlobalKey<NavigatorState>();

GoRouter createRouter({String initialLocation = Routes.splash}) {
  return GoRouter(
    navigatorKey: rootNavKey,
    initialLocation: initialLocation,
    observers: <NavigatorObserver>[],
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: Routes.comingSoon,
        builder: (context, state) => const PlaceholderScreen(),
      ),

      // feature‐specific sub‐routers:
      ...OnboardingRouter.routes,
      ...AuthenticationRouter.routes,
      ...TransactionRouter.routes,
      ...CategoryRouter.routes,
      ...GoalRouter.routes,
      ...BudgetRouter.routes,
      ...DebtRouter.routes,
      ...KhumsRouter.routes,
      ...PlannedPurchasesRouter.routes,
      ...SubscriptionRouter.routes,
      ...SettingsRouter.routes,
      ...CurrencyRouter.routes,
      ...WalletRouter.routes,
      ...ReportRouter.routes,
    ],
  );
}

GoRouter router = createRouter();

void initRouter({String initialLocation = Routes.splash}) {
  router = createRouter(initialLocation: initialLocation);
}

