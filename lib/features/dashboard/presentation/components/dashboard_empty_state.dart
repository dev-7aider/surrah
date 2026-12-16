import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:pockaw/core/constants/app_colors.dart';
import 'package:pockaw/core/constants/app_radius.dart';
import 'package:pockaw/core/constants/app_spacing.dart';
import 'package:pockaw/core/constants/app_text_styles.dart';
import 'package:pockaw/core/extensions/text_style_extensions.dart';

class DashboardEmptyState extends StatefulWidget {
  final VoidCallback onTapAdd;

  const DashboardEmptyState({
    super.key,
    required this.onTapAdd,
  });

  @override
  State<DashboardEmptyState> createState() => _DashboardEmptyStateState();
}

class _DashboardEmptyStateState extends State<DashboardEmptyState>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatController;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    String t(String a, String e) => isArabic ? a : e;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.spacing24,
          AppSpacing.spacing16,
          AppSpacing.spacing24,
          110,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Cute animated vector illustration matching SURRAH palette
            AnimatedBuilder(
              animation: _floatController,
              builder: (context, _) {
                final floatValue = Curves.easeInOut.transform(
                  _floatController.value,
                );
                return SizedBox(
                  width: 220,
                  height: 185,
                  child: CustomPaint(
                    painter: _CuteFinanceVectorPainter(
                      isDark: isDark,
                      floatProgress: floatValue,
                      cardSurface: context.secondaryBackground,
                      cardBorder: context.secondaryBorderLighter,
                      purpleTint: context.purpleBackground,
                    ),
                  ),
                );
              },
            ),

            const Gap(AppSpacing.spacing16),

            // Status icon pill
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.spacing12,
                vertical: AppSpacing.spacing4,
              ),
              decoration: BoxDecoration(
                color: context.purpleBackground,
                borderRadius: BorderRadius.circular(AppRadius.radiusFull),
                border: Border.all(color: context.purpleBorderLighter),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  HugeIcon(
                    icon: HugeIcons.strokeRoundedWallet02,
                    size: 15,
                    color: context.purpleIcon,
                  ),
                  const Gap(AppSpacing.spacing8),
                  Text(
                    t('بداية مالية جديدة', 'Fresh Financial Start'),
                    style: AppTextStyles.body5.bold.copyWith(
                      color: context.purpleIcon,
                    ),
                  ),
                ],
              ),
            ),

            const Gap(AppSpacing.spacing12),

            // Main Empty Title
            Text(
              t('لا توجد أي بيانات بعد', 'No data here yet'),
              style: AppTextStyles.heading5.bold,
              textAlign: TextAlign.center,
            ),

            const Gap(AppSpacing.spacing8),

            // Friendly guidance advising to press the Add (+) button
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 330),
              child: Text(
                t(
                  'شاشتك الرئيسية تعرض تلقائياً الأقسام التي تضيف فيها بياناتك فقط.\nاضغط على زر الإضافة (+) بالأسفل لإضافة ما تريد من معاملات، اشتراكات، ديون، أو أهداف!',
                  'Your Home Screen stays clean and only displays sections with data.\nTap the Add (+) button below to add transactions, subscriptions, debts, or goals!',
                ),
                style: AppTextStyles.body4.copyWith(
                  color: context.secondaryText,
                  height: 1.55,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            const Gap(AppSpacing.spacing20),

            // Interactive Callout Pill guiding toward the (+) Add action
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.onTapAdd,
                borderRadius: BorderRadius.circular(AppRadius.radiusFull),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.spacing16,
                    AppSpacing.spacing8,
                    AppSpacing.spacing16,
                    AppSpacing.spacing8,
                  ),
                  decoration: BoxDecoration(
                    color: context.secondaryBackground,
                    borderRadius: BorderRadius.circular(AppRadius.radiusFull),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.45),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(
                          alpha: isDark ? 0.14 : 0.08,
                        ),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: HugeIcon(
                            icon: HugeIcons.strokeRoundedPlusSign,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                      const Gap(AppSpacing.spacing8),
                      Text(
                        t('اضغط للإضافة السريعة الآن', 'Tap to add now'),
                        style: AppTextStyles.body4.bold.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                      const Gap(AppSpacing.spacing4),
                      AnimatedBuilder(
                        animation: _floatController,
                        builder: (context, child) {
                          final dy =
                              (_floatController.value - 0.5) * 3.5;
                          return Transform.translate(
                            offset: Offset(0, dy),
                            child: child,
                          );
                        },
                        child: const HugeIcon(
                          icon: HugeIcons.strokeRoundedArrowDown01,
                          size: 16,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Custom cute multi-layered vector illustration drawn natively on Canvas:
/// A friendly floating wallet/pouch character surrounded by soft dashboard cards,
/// a golden coin, upward growth mini-badge, and twinkling vector sparkles.
class _CuteFinanceVectorPainter extends CustomPainter {
  final bool isDark;
  final double floatProgress;
  final Color cardSurface;
  final Color cardBorder;
  final Color purpleTint;

  const _CuteFinanceVectorPainter({
    required this.isDark,
    required this.floatProgress,
    required this.cardSurface,
    required this.cardBorder,
    required this.purpleTint,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2 + 4;
    final bob = (floatProgress - 0.5) * 7.0;

    const tealPrimary = Color(0xFF00CCCD);
    const tealDeep = Color(0xFF027E83);
    const goldBright = Color(0xFFF2C94C);
    const goldRich = Color(0xFFD4A017);
    const violetSoft = Color(0xFF9156FC);

    // 1. Soft circular backdrop aura
    final auraPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          tealPrimary.withValues(alpha: isDark ? 0.16 : 0.12),
          violetSoft.withValues(alpha: isDark ? 0.08 : 0.06),
          Colors.transparent,
        ],
        stops: const [0.0, 0.58, 1.0],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: 88));
    canvas.drawCircle(Offset(cx, cy), 88, auraPaint);

    // 2. Ground soft shadow under the floating wallet (shrinks slightly when wallet rises)
    final shadowScale = 1.0 - (floatProgress * 0.12);
    final shadowRect = Rect.fromCenter(
      center: Offset(cx, size.height - 16),
      width: 86 * shadowScale,
      height: 11 * shadowScale,
    );
    canvas.drawOval(
      shadowRect,
      Paint()
        ..color = (isDark ? Colors.black : tealDeep).withValues(
          alpha: isDark ? 0.28 : 0.09,
        ),
    );

    // 3. Left floating mini analytics card
    canvas.save();
    canvas.translate(cx - 66, cy - 18 - bob * 0.6);
    canvas.rotate(-0.14);
    final leftCardRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-28, -22, 56, 44),
      const Radius.circular(11),
    );
    canvas.drawRRect(leftCardRect, Paint()..color = cardSurface);
    canvas.drawRRect(
      leftCardRect,
      Paint()
        ..color = cardBorder
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3,
    );
    // Mini bar chart inside left card
    final barPaint1 = Paint()..color = violetSoft.withValues(alpha: 0.45);
    final barPaint2 = Paint()..color = tealPrimary;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-16, 2, 7, 11),
        const Radius.circular(3),
      ),
      barPaint1,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-4, -5, 7, 18),
        const Radius.circular(3),
      ),
      barPaint2,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(8, -11, 7, 24),
        const Radius.circular(3),
      ),
      Paint()..color = goldBright,
    );
    canvas.restore();

    // 4. Right floating mini checklist/subscription card
    canvas.save();
    canvas.translate(cx + 67, cy + 4 + bob * 0.7);
    canvas.rotate(0.13);
    final rightCardRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-28, -20, 56, 40),
      const Radius.circular(11),
    );
    canvas.drawRRect(rightCardRect, Paint()..color = cardSurface);
    canvas.drawRRect(
      rightCardRect,
      Paint()
        ..color = cardBorder
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3,
    );
    canvas.drawCircle(
      const Offset(-14, -5),
      5,
      Paint()..color = tealPrimary.withValues(alpha: 0.25),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-4, -7.5, 22, 5),
        const Radius.circular(3),
      ),
      Paint()..color = tealPrimary.withValues(alpha: 0.65),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-18, 5, 32, 4.5),
        const Radius.circular(3),
      ),
      Paint()..color = cardBorder,
    );
    canvas.restore();

    // 5. Cute Main Floating Wallet Character (center)
    canvas.save();
    canvas.translate(cx, cy + bob);

    // Peeking green/mint banknote from top of wallet
    canvas.save();
    canvas.translate(-6, -38);
    canvas.rotate(-0.12);
    final noteRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-28, -14, 56, 28),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      noteRect,
      Paint()..color = const Color(0xFF52DF83),
    );
    canvas.drawCircle(
      const Offset(0, -1),
      6,
      Paint()..color = Colors.white.withValues(alpha: 0.35),
    );
    canvas.restore();

    // Wallet main rounded body
    const walletWidth = 96.0;
    const walletHeight = 74.0;
    final walletRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset.zero,
        width: walletWidth,
        height: walletHeight,
      ),
      const Radius.circular(22),
    );
    final walletGradient = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF23D5D6),
          Color(0xFF028A90),
        ],
      ).createShader(walletRect.outerRect);
    canvas.drawRRect(walletRect, walletGradient);

    // Top subtle highlight arc on wallet
    final highlightRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-38, -31, 56, 7),
      const Radius.circular(4),
    );
    canvas.drawRRect(
      highlightRect,
      Paint()..color = Colors.white.withValues(alpha: 0.24),
    );

    // Cute friendly face on the left side of the wallet (eyes + rosy cheeks + gentle smile!)
    final eyePaint = Paint()..color = const Color(0xFF00363A);
    canvas.drawCircle(const Offset(-23, -3), 3.4, eyePaint);
    canvas.drawCircle(const Offset(1, -3), 3.4, eyePaint);
    // Tiny white eye sparkles
    final eyeSparkle = Paint()..color = Colors.white;
    canvas.drawCircle(const Offset(-24.1, -4.1), 1.2, eyeSparkle);
    canvas.drawCircle(const Offset(-0.1, -4.1), 1.2, eyeSparkle);

    // Soft rosy cheeks
    final cheekPaint = Paint()
      ..color = const Color(0xFFFF8FA3).withValues(alpha: 0.45);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(-28, 3), width: 7.5, height: 4.5),
      cheekPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(6, 3), width: 7.5, height: 4.5),
      cheekPaint,
    );

    // Gentle happy smile arc
    final smilePath = Path()
      ..moveTo(-16, 4)
      ..quadraticBezierTo(-11, 10, -6, 4);
    canvas.drawPath(
      smilePath,
      Paint()
        ..color = const Color(0xFF00363A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );

    // Wallet clasp / strap on the right side with gold button
    final claspRect = RRect.fromRectAndCorners(
      const Rect.fromLTWH(20, -11, 30, 22),
      topLeft: const Radius.circular(11),
      bottomLeft: const Radius.circular(11),
      topRight: const Radius.circular(8),
      bottomRight: const Radius.circular(8),
    );
    canvas.drawRRect(
      claspRect,
      Paint()..color = const Color(0xFF016B70),
    );
    canvas.drawCircle(
      const Offset(31, 0),
      5.2,
      Paint()..color = goldBright,
    );
    canvas.drawCircle(
      const Offset(31, 0),
      2.3,
      Paint()..color = goldRich,
    );

    canvas.restore();

    // 6. Floating Golden Coin with '+' symbol (top-right)
    final coinCenter = Offset(cx + 42, cy - 48 - bob * 0.85);
    canvas.drawCircle(coinCenter, 15, Paint()..color = goldBright);
    canvas.drawCircle(
      coinCenter,
      15,
      Paint()
        ..color = goldRich
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.drawCircle(
      coinCenter,
      10.5,
      Paint()
        ..color = goldRich.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    // '+' inside golden coin
    final plusPaint = Paint()
      ..color = const Color(0xFF7A5600)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      coinCenter.translate(-4.5, 0),
      coinCenter.translate(4.5, 0),
      plusPaint,
    );
    canvas.drawLine(
      coinCenter.translate(0, -4.5),
      coinCenter.translate(0, 4.5),
      plusPaint,
    );

    // 7. Cute 4-point vector sparkles twinkling softly
    final twinkle = 0.65 + 0.35 * math.sin(floatProgress * math.pi);
    _drawFourPointStar(
      canvas,
      Offset(cx - 54, cy - 54 + bob * 0.3),
      7.5 * twinkle,
      goldBright,
    );
    _drawFourPointStar(
      canvas,
      Offset(cx + 78, cy - 30 - bob * 0.4),
      6.0 * twinkle,
      tealPrimary,
    );
    _drawFourPointStar(
      canvas,
      Offset(cx - 76, cy + 28 + bob * 0.4),
      5.5,
      violetSoft.withValues(alpha: 0.75),
    );
  }

  void _drawFourPointStar(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
  ) {
    final inner = radius * 0.28;
    final path = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..quadraticBezierTo(
        center.dx + inner,
        center.dy - inner,
        center.dx + radius,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx + inner,
        center.dy + inner,
        center.dx,
        center.dy + radius,
      )
      ..quadraticBezierTo(
        center.dx - inner,
        center.dy + inner,
        center.dx - radius,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx - inner,
        center.dy - inner,
        center.dx,
        center.dy - radius,
      )
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _CuteFinanceVectorPainter oldDelegate) {
    return oldDelegate.floatProgress != floatProgress ||
        oldDelegate.isDark != isDark;
  }
}
