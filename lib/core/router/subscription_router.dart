import 'package:go_router/go_router.dart';
import 'package:pockaw/core/router/routes.dart';
import 'package:pockaw/features/subscriptions/presentation/screens/subscription_details_screen.dart';
import 'package:pockaw/features/subscriptions/presentation/screens/subscription_form_screen.dart';
import 'package:pockaw/features/subscriptions/presentation/screens/subscriptions_screen.dart';

class SubscriptionRouter {
  static final routes = <GoRoute>[
    GoRoute(
      path: Routes.subscriptions,
      builder: (context, state) => const SubscriptionsScreen(),
    ),
    GoRoute(
      path: '${Routes.subscriptionDetails}/:subscriptionId',
      builder: (context, state) {
        final id =
            int.tryParse(state.pathParameters['subscriptionId'] ?? '') ?? 0;
        return SubscriptionDetailsScreen(subscriptionId: id);
      },
    ),
    GoRoute(
      path: '${Routes.subscriptionForm}/edit/:subscriptionId',
      builder: (context, state) {
        final id = int.tryParse(state.pathParameters['subscriptionId'] ?? '');
        return SubscriptionFormScreen(subscriptionId: id);
      },
    ),
    GoRoute(
      path: Routes.subscriptionForm,
      builder: (context, state) => const SubscriptionFormScreen(),
    ),
  ];
}
