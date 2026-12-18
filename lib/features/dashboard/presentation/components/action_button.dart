part of '../screens/dashboard_screen.dart';

class ActionButton extends ConsumerWidget {
  const ActionButton({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final unreadCount = ref.watch(unreadNotificationsCountProvider);

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: context.isDesktopLayout ? AppSpacing.spacing12 : 6,
      children: [
        ThemeModeSwitcher(),
        CustomIconButton(
          context,
          onPressed: () => context.push(Routes.notifications),
          icon: HugeIcons.strokeRoundedNotification02,
          showBadge: unreadCount > 0,
          themeMode: context.themeMode,
        ),
        CustomIconButton(
          context,
          onPressed: () => context.push(Routes.debtList),
          icon: HugeIcons.strokeRoundedUserGroup,
          themeMode: context.themeMode,
        ),
        CustomIconButton(
          context,
          onPressed: () {
            context.push(Routes.settings);
          },
          icon: HugeIcons.strokeRoundedSettings01,
          themeMode: context.themeMode,
        ),
      ],
    );
  }
}
