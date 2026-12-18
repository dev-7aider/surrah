part of '../screens/login_screen.dart';

class Form extends HookConsumerWidget {
  final TextEditingController nameField;
  const Form({super.key, required this.nameField});

  @override
  Widget build(BuildContext context, ref) {
    final l10n = AppLocalizations.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(0, AppSpacing.spacing16, 0, 128),
      child: Column(
        children: [
          const LoginImagePicker(),
          const Gap(AppSpacing.spacing20),
          Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                l10n.getStarted,
                style: AppTextStyles.heading5,
                textAlign: TextAlign.center,
              ),
              const Gap(AppSpacing.spacing4),
              const GetStartedDescription(),
            ],
          ),
          const Gap(AppSpacing.spacing20),
          Column(
            spacing: AppSpacing.spacing16,
            children: [
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: nameField,
                builder: (context, value, _) {
                  final hasText = value.text.isNotEmpty;
                  return CustomTextField(
                    context: context,
                    controller: nameField,
                    label: l10n.accountName,
                    hint: isAr ? 'اكتب اسمك هنا...' : 'Enter your name...',
                    isRequired: true,
                    textInputAction: TextInputAction.done,
                    prefixIcon: HugeIcons.strokeRoundedTextSmallcaps,
                    suffixIcon: hasText
                        ? HugeIcons.strokeRoundedCancel01
                        : null,
                    onTapSuffixIcon: hasText ? () => nameField.clear() : null,
                  );
                },
              ),
              const CreateFirstWalletField(),
            ],
          ),
          const Gap(AppSpacing.spacing16),
          Row(
            children: [
              Expanded(child: Divider(color: context.breakLineColor)),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.spacing12,
                ),
                child: Text(
                  isAr ? 'أو للمزامنة السحابية' : 'Or for cloud backup',
                  style: AppTextStyles.body5.copyWith(
                    color: context.secondaryText,
                  ),
                ),
              ),
              Expanded(child: Divider(color: context.breakLineColor)),
            ],
          ),
          const Gap(AppSpacing.spacing16),
          const GoogleSignInButton(),
          const Gap(AppSpacing.spacing20),
          const LoginInfo(),
        ],
      ),
    );
  }
}
