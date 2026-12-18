part of '../screens/settings_screen.dart';

class ProfileCard extends ConsumerWidget {
  const ProfileCard({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final auth = ref.watch(authStateProvider);
    final googleAuth = ref.watch(googleAuthProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final wallet = ref.watch(activeWalletProvider).value ?? wallets.first;
    return Row(
      children: [
        CircleAvatar(
          backgroundColor: colorScheme.surfaceContainerHighest,
          radius: 50,
          child: ProfilePicture(radius: 45),
        ),
        const Gap(AppSpacing.spacing12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.spacing8,
            children: [
              Text(
                auth.name,
                style: AppTextStyles.body1,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (googleAuth.isSignedIn && googleAuth.email != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset('assets/icon/search.png', width: 14, height: 14),
                    const Gap(AppSpacing.spacing4),
                    Flexible(
                      child: Text(
                        googleAuth.email!,
                        style: AppTextStyles.body5.copyWith(
                          color: context.secondaryText,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              CustomCurrencyChip(
                currencyCode: wallet.currency,
                label:
                    '${wallet.currencyByIsoCode(ref).symbol} - ${wallet.currencyByIsoCode(ref).country}',
                background: context.purpleBackground,
                borderColor: context.purpleBorderLighter,
                foreground: context.purpleText,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
