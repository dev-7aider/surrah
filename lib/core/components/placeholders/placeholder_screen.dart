import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:pockaw/core/components/scaffolds/custom_scaffold.dart';
import 'package:pockaw/core/constants/app_colors.dart';
import 'package:pockaw/core/constants/app_spacing.dart';
import 'package:pockaw/core/constants/app_text_styles.dart';
import 'package:pockaw/core/services/url_launcher/url_launcher.dart';
import 'package:pockaw/l10n/app_localizations.dart';

class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CustomScaffold(
      showBalance: false,
      title: l10n.comingSoon,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.spacing24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: AppSpacing.spacing16,
            children: [
              SizedBox(
                width: 200,
                height: 200,
                child: LottieBuilder.asset(
                  'assets/lottie/coming_soon.json',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(
                      Icons.hourglass_empty_rounded,
                      size: 80,
                      color: Theme.of(context).colorScheme.primary,
                    );
                  },
                ),
              ),
              Text(l10n.comingSoon, style: AppTextStyles.heading3),
              Text.rich(
                TextSpan(
                  text: 'Lottie animation by ',
                  style: AppTextStyles.body4,
                  children: [
                    TextSpan(
                      text: 'Febri Prastyo',
                      style: AppTextStyles.body4.copyWith(
                        decoration: TextDecoration.underline,
                        decorationColor: context.secondaryText,
                        color: context.secondaryText,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          LinkLauncher.launch(
                            'https://lottiefiles.com/free-animation/under-construction-I1T7555ZQG',
                          );
                        },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
