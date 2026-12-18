import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:pockaw/core/constants/app_colors.dart';
import 'package:pockaw/core/constants/app_radius.dart';
import 'package:pockaw/core/constants/app_spacing.dart';
import 'package:pockaw/core/constants/app_text_styles.dart';
import 'package:pockaw/core/extensions/text_style_extensions.dart';

/// Distinct custom vector scenes tailored to each screen in SURRAH.
enum EmptyVectorScene {
  transactions,
  goals,
  budgets,
  debts,
  subscriptions,
  plannedPurchases,
  notifications,
  khums,
  wallets,
  reports,
}

/// Theme-adaptive, GPU-light animated vector empty state widget matching
/// SURRAH's calm financial identity across both full screens and inline sections.
class AppEmptyState extends StatefulWidget {
  final EmptyVectorScene scene;
  final String title;
  final String? subtitle;
  final String? badgeText;
  final List<List<dynamic>>? badgeIcon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final List<List<dynamic>>? actionIcon;
  final bool compact;
  final EdgeInsetsGeometry? padding;

  const AppEmptyState({
    super.key,
    required this.scene,
    required this.title,
    this.subtitle,
    this.badgeText,
    this.badgeIcon,
    this.actionLabel,
    this.onAction,
    this.actionIcon,
    this.compact = false,
    this.padding,
  });

  @override
  State<AppEmptyState> createState() => _AppEmptyStateState();
}

class _AppEmptyStateState extends State<AppEmptyState>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final vectorWidth = widget.compact ? 148.0 : 215.0;
    final vectorHeight = widget.compact ? 122.0 : 178.0;

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = Curves.easeInOut.transform(_controller.value);
            return SizedBox(
              width: vectorWidth,
              height: vectorHeight,
              child: CustomPaint(
                painter: _SceneVectorPainter(
                  scene: widget.scene,
                  isDark: isDark,
                  progress: t,
                  cardSurface: context.secondaryBackground,
                  cardBorder: context.secondaryBorderLighter,
                ),
              ),
            );
          },
        ),
        Gap(widget.compact ? AppSpacing.spacing8 : AppSpacing.spacing12),
        if (!widget.compact && widget.badgeText != null) ...[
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
                if (widget.badgeIcon != null) ...[
                  HugeIcon(
                    icon: widget.badgeIcon!,
                    size: 14,
                    color: context.purpleIcon,
                  ),
                  const Gap(AppSpacing.spacing8),
                ],
                Text(
                  widget.badgeText!,
                  style: AppTextStyles.body5.bold.copyWith(
                    color: context.purpleIcon,
                  ),
                ),
              ],
            ),
          ),
          const Gap(AppSpacing.spacing12),
        ],
        Text(
          widget.title,
          style: widget.compact
              ? AppTextStyles.body2.bold
              : AppTextStyles.heading5.bold,
          textAlign: TextAlign.center,
        ),
        if (widget.subtitle != null && widget.subtitle!.trim().isNotEmpty) ...[
          const Gap(AppSpacing.spacing8),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: widget.compact ? 280 : 330,
            ),
            child: Text(
              widget.subtitle!,
              style: (widget.compact ? AppTextStyles.body5 : AppTextStyles.body4)
                  .copyWith(
                    color: context.secondaryText,
                    height: 1.5,
                  ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
        if (widget.actionLabel != null && widget.onAction != null) ...[
          Gap(widget.compact ? AppSpacing.spacing12 : AppSpacing.spacing20),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onAction,
              borderRadius: BorderRadius.circular(AppRadius.radiusFull),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: widget.compact
                      ? AppSpacing.spacing12
                      : AppSpacing.spacing16,
                  vertical: AppSpacing.spacing8,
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
                      width: widget.compact ? 24 : 28,
                      height: widget.compact ? 24 : 28,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: HugeIcon(
                          icon:
                              widget.actionIcon ??
                              HugeIcons.strokeRoundedPlusSign,
                          color: Colors.white,
                          size: widget.compact ? 13 : 15,
                        ),
                      ),
                    ),
                    const Gap(AppSpacing.spacing8),
                    Flexible(
                      child: Text(
                        widget.actionLabel!,
                        style: AppTextStyles.body4.bold.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );

    if (widget.compact) {
      return Padding(
        padding:
            widget.padding ??
            const EdgeInsets.symmetric(
              horizontal: AppSpacing.spacing16,
              vertical: AppSpacing.spacing12,
            ),
        child: Center(child: content),
      );
    }

    return Center(
      child: SingleChildScrollView(
        padding:
            widget.padding ??
            const EdgeInsets.fromLTRB(
              AppSpacing.spacing24,
              AppSpacing.spacing16,
              AppSpacing.spacing24,
              110,
            ),
        child: content,
      ),
    );
  }
}

class _SceneVectorPainter extends CustomPainter {
  final EmptyVectorScene scene;
  final bool isDark;
  final double progress;
  final Color cardSurface;
  final Color cardBorder;

  const _SceneVectorPainter({
    required this.scene,
    required this.isDark,
    required this.progress,
    required this.cardSurface,
    required this.cardBorder,
  });

  static const _tealLight = Color(0xFF23D5D6);
  static const _tealPrimary = Color(0xFF00CCCD);
  static const _tealDeep = Color(0xFF028A90);
  static const _tealDarkEye = Color(0xFF00363A);
  static const _goldBright = Color(0xFFF2C94C);
  static const _goldRich = Color(0xFFD4A017);
  static const _violetSoft = Color(0xFF9156FC);
  static const _mintSoft = Color(0xFF52DF83);
  static const _cheekRose = Color(0xFFFF8FA3);

  @override
  void paint(Canvas canvas, Size size) {
    // Normalize coordinate space to 220x182 so compact and full sizes scale crisply.
    final sx = size.width / 220.0;
    final sy = size.height / 182.0;
    final scale = math.min(sx, sy);

    canvas.save();
    canvas.translate(
      (size.width - 220.0 * scale) / 2,
      (size.height - 182.0 * scale) / 2,
    );
    canvas.scale(scale);

    const cx = 110.0;
    const cy = 93.0;
    final bob = (progress - 0.5) * 7.2;

    // 1. Soft radial backdrop aura
    final auraPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          _tealPrimary.withValues(alpha: isDark ? 0.17 : 0.12),
          _violetSoft.withValues(alpha: isDark ? 0.08 : 0.05),
          Colors.transparent,
        ],
        stops: const [0.0, 0.58, 1.0],
      ).createShader(Rect.fromCircle(center: const Offset(cx, cy), radius: 86));
    canvas.drawCircle(const Offset(cx, cy), 86, auraPaint);

    // 2. Dynamic ground shadow under the floating character
    final shadowScale = 1.0 - (progress * 0.13);
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(cx, 166),
        width: 82 * shadowScale,
        height: 10.5 * shadowScale,
      ),
      Paint()
        ..color = (isDark ? Colors.black : _tealDeep).withValues(
          alpha: isDark ? 0.30 : 0.09,
        ),
    );

    // 3. Left & right floating mini companion cards
    _drawSideMiniCards(canvas, cx, cy, bob);

    // 4. Scene-specific main floating character
    canvas.save();
    canvas.translate(cx, cy + bob);
    switch (scene) {
      case EmptyVectorScene.transactions:
        _drawReceiptCharacter(canvas);
      case EmptyVectorScene.goals:
        _drawGoalsJarCharacter(canvas, progress);
      case EmptyVectorScene.budgets:
        _drawBudgetDonutCharacter(canvas, progress);
      case EmptyVectorScene.debts:
        _drawDebtLedgerCharacter(canvas);
      case EmptyVectorScene.subscriptions:
        _drawSubscriptionCalendarCharacter(canvas, progress);
      case EmptyVectorScene.plannedPurchases:
        _drawShoppingBagCharacter(canvas);
      case EmptyVectorScene.notifications:
        _drawPeacefulBellCharacter(canvas, progress);
      case EmptyVectorScene.khums:
        _drawKhumsVaultCharacter(canvas);
      case EmptyVectorScene.wallets:
        _drawWalletsStackCharacter(canvas);
      case EmptyVectorScene.reports:
        _drawReportsAnalyticsCharacter(canvas);
    }
    canvas.restore();

    // 5. Floating accent coin/badge & twinkling 4-point sparkles
    _drawFloatingBadgeAndSparkles(canvas, cx, cy, bob);

    canvas.restore();
  }

  void _drawSideMiniCards(Canvas canvas, double cx, double cy, double bob) {
    // Left floating card
    canvas.save();
    canvas.translate(cx - 67, cy - 16 - bob * 0.55);
    canvas.rotate(-0.14);
    final leftRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-25, -19, 50, 38),
      const Radius.circular(10),
    );
    canvas.drawRRect(leftRect, Paint()..color = cardSurface);
    canvas.drawRRect(
      leftRect,
      Paint()
        ..color = cardBorder
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-14, 2, 6, 9),
        const Radius.circular(2.5),
      ),
      Paint()..color = _violetSoft.withValues(alpha: 0.45),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-3, -4, 6, 15),
        const Radius.circular(2.5),
      ),
      Paint()..color = _tealPrimary,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(8, -9, 6, 20),
        const Radius.circular(2.5),
      ),
      Paint()..color = _goldBright,
    );
    canvas.restore();

    // Right floating card
    canvas.save();
    canvas.translate(cx + 68, cy + 8 + bob * 0.65);
    canvas.rotate(0.12);
    final rightRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-25, -17, 50, 34),
      const Radius.circular(10),
    );
    canvas.drawRRect(rightRect, Paint()..color = cardSurface);
    canvas.drawRRect(
      rightRect,
      Paint()
        ..color = cardBorder
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.drawCircle(
      const Offset(-13, -4),
      4.5,
      Paint()..color = _mintSoft.withValues(alpha: 0.4),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-4, -6.5, 20, 4.5),
        const Radius.circular(2.5),
      ),
      Paint()..color = _tealPrimary.withValues(alpha: 0.7),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-16, 4.5, 28, 4),
        const Radius.circular(2.5),
      ),
      Paint()..color = cardBorder,
    );
    canvas.restore();
  }

  /// Cute friendly eyes + rosy cheeks + smile helper
  void _drawCuteFace(
    Canvas canvas, {
    Offset center = Offset.zero,
    double eyeSpacing = 22,
    bool sleeping = false,
  }) {
    final leftEye = Offset(center.dx - eyeSpacing / 2, center.dy - 2);
    final rightEye = Offset(center.dx + eyeSpacing / 2, center.dy - 2);
    final ink = Paint()
      ..color = _tealDarkEye
      ..strokeWidth = 2.3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    if (sleeping) {
      // Gentle happy curved closed eyes
      final e1 = Path()
        ..moveTo(leftEye.dx - 3.5, leftEye.dy)
        ..quadraticBezierTo(leftEye.dx, leftEye.dy + 3.5, leftEye.dx + 3.5, leftEye.dy);
      final e2 = Path()
        ..moveTo(rightEye.dx - 3.5, rightEye.dy)
        ..quadraticBezierTo(rightEye.dx, rightEye.dy + 3.5, rightEye.dx + 3.5, rightEye.dy);
      canvas.drawPath(e1, ink);
      canvas.drawPath(e2, ink);
    } else {
      final dot = Paint()..color = _tealDarkEye;
      canvas.drawCircle(leftEye, 3.2, dot);
      canvas.drawCircle(rightEye, 3.2, dot);
      final sp = Paint()..color = Colors.white;
      canvas.drawCircle(leftEye.translate(-1.0, -1.0), 1.15, sp);
      canvas.drawCircle(rightEye.translate(-1.0, -1.0), 1.15, sp);
    }

    // Rosy cheeks
    final cheek = Paint()..color = _cheekRose.withValues(alpha: 0.45);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(leftEye.dx - 5, center.dy + 4),
        width: 7,
        height: 4.2,
      ),
      cheek,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(rightEye.dx + 5, center.dy + 4),
        width: 7,
        height: 4.2,
      ),
      cheek,
    );

    // Smile arc
    final smile = Path()
      ..moveTo(center.dx - 4.8, center.dy + 4.5)
      ..quadraticBezierTo(
        center.dx,
        center.dy + 9.8,
        center.dx + 4.8,
        center.dy + 4.5,
      );
    canvas.drawPath(smile, ink);
  }

  LinearGradient get _tealBodyGradient => const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [_tealLight, _tealDeep],
  );

  // 1. Transactions: Cute floating receipt scroll with zigzag bottom edge
  void _drawReceiptCharacter(Canvas canvas) {
    final path = Path()
      ..moveTo(-36, -30)
      ..quadraticBezierTo(-36, -42, -24, -42)
      ..lineTo(24, -42)
      ..quadraticBezierTo(36, -42, 36, -30)
      ..lineTo(36, 34);
    // Zigzag receipt teeth along bottom
    const teeth = 6;
    const step = 72.0 / teeth;
    for (int i = 0; i < teeth; i++) {
      final xRight = 36.0 - i * step;
      path.lineTo(xRight - step / 2, 41);
      path.lineTo(xRight - step, 34);
    }
    path.close();

    final bounds = const Rect.fromLTWH(-36, -42, 72, 84);
    canvas.drawPath(
      path,
      Paint()..shader = _tealBodyGradient.createShader(bounds),
    );
    // Top gloss bar
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-22, -33, 44, 6),
        const Radius.circular(3),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.28),
    );
    _drawCuteFace(canvas, center: const Offset(0, -10));
    // Receipt mini lines at bottom
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-22, 11, 28, 5),
        const Radius.circular(3),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.35),
    );
    canvas.drawCircle(const Offset(18, 13.5), 4, Paint()..color = _goldBright);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-22, 21, 20, 4.5),
        const Radius.circular(3),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.24),
    );
  }

  // 2. Goals: Cute savings jar / trophy pot with a golden star coin dropping in
  void _drawGoalsJarCharacter(Canvas canvas, double t) {
    // Dropping star coin above jar neck
    final dropY = -48.0 + (t * 5.0);
    canvas.drawCircle(Offset(0, dropY), 11, Paint()..color = _goldBright);
    canvas.drawCircle(
      Offset(0, dropY),
      11,
      Paint()
        ..color = _goldRich
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    _drawFourPointStar(canvas, Offset(0, dropY), 5.2, const Color(0xFF7A5600));

    // Jar rim / lid
    final rimRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-26, -34, 52, 11),
      const Radius.circular(6),
    );
    canvas.drawRRect(rimRect, Paint()..color = const Color(0xFF016B70));

    // Rounded jar belly
    final bodyRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-40, -24, 80, 64),
      const Radius.circular(26),
    );
    canvas.drawRRect(
      bodyRect,
      Paint()..shader = _tealBodyGradient.createShader(bodyRect.outerRect),
    );
    // Glass shine on left
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-31, -14, 6, 26),
        const Radius.circular(3),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.25),
    );
    _drawCuteFace(canvas, center: const Offset(0, 6));
  }

  // 3. Budgets: Cute pie-chart / donut shield character with pop-out gold slice
  void _drawBudgetDonutCharacter(Canvas canvas, double t) {
    const r = 39.0;
    final rect = Rect.fromCircle(center: const Offset(-2, 2), radius: r);
    // Main 270-degree teal pie character
    canvas.drawArc(
      rect,
      0.15,
      math.pi * 1.52,
      true,
      Paint()..shader = _tealBodyGradient.createShader(rect),
    );
    // Pop-out animated gold budget slice (top-right)
    final offset = 4.0 + t * 3.0;
    final sliceRect = Rect.fromCircle(
      center: Offset(offset, -offset),
      radius: r - 2,
    );
    canvas.drawArc(
      sliceRect,
      -math.pi * 0.42,
      math.pi * 0.50,
      true,
      Paint()..color = _goldBright,
    );
    _drawCuteFace(canvas, center: const Offset(-6, 8), eyeSpacing: 20);
  }

  // 4. Debts: Cute balanced notebook / handshake ledger with gold ribbon
  void _drawDebtLedgerCharacter(Canvas canvas) {
    final rect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-40, -36, 80, 72),
      const Radius.circular(20),
    );
    canvas.drawRRect(
      rect,
      Paint()..shader = _tealBodyGradient.createShader(rect.outerRect),
    );
    // Spine strip on left
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        const Rect.fromLTWH(-40, -36, 13, 72),
        topLeft: const Radius.circular(20),
        bottomLeft: const Radius.circular(20),
      ),
      Paint()..color = const Color(0xFF016B70),
    );
    // Gold bookmark ribbon at top right
    final ribbon = Path()
      ..moveTo(16, -36)
      ..lineTo(28, -36)
      ..lineTo(28, -16)
      ..lineTo(22, -21)
      ..lineTo(16, -16)
      ..close();
    canvas.drawPath(ribbon, Paint()..color = _goldBright);

    _drawCuteFace(canvas, center: const Offset(4, 2));
    // Dual exchange arrows pill at bottom
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-12, 20, 32, 7),
        const Radius.circular(4),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.28),
    );
  }

  // 5. Subscriptions: Cute rounded calendar with top rings & recurring orbit pill
  void _drawSubscriptionCalendarCharacter(Canvas canvas, double t) {
    final body = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-42, -32, 84, 68),
      const Radius.circular(20),
    );
    canvas.drawRRect(
      body,
      Paint()..shader = _tealBodyGradient.createShader(body.outerRect),
    );
    // Calendar header band
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        const Rect.fromLTWH(-42, -32, 84, 19),
        topLeft: const Radius.circular(20),
        topRight: const Radius.circular(20),
      ),
      Paint()..color = const Color(0xFF016B70),
    );
    // Two cute gold binder rings
    for (final rx in [-18.0, 18.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(rx, -33), width: 7, height: 13),
          const Radius.circular(4),
        ),
        Paint()..color = _goldBright,
      );
    }
    _drawCuteFace(canvas, center: const Offset(0, 8));
  }

  // 6. Planned Purchases: Cute smiling shopping bag with curved handle & gift tag
  void _drawShoppingBagCharacter(Canvas canvas) {
    // Curved shopping bag handle at top
    final handlePaint = Paint()
      ..color = const Color(0xFF016B70)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.0
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      const Rect.fromLTWH(-18, -48, 36, 32),
      math.pi,
      math.pi,
      false,
      handlePaint,
    );

    // Peeking pastel mint box/tag
    canvas.save();
    canvas.translate(12, -31);
    canvas.rotate(0.18);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-13, -10, 26, 18),
        const Radius.circular(5),
      ),
      Paint()..color = _goldBright,
    );
    canvas.restore();

    // Bag trapezoid-rounded body
    final bag = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-42, -28, 84, 66),
      const Radius.circular(20),
    );
    canvas.drawRRect(
      bag,
      Paint()..shader = _tealBodyGradient.createShader(bag.outerRect),
    );
    // Handle grommet dots
    final grommet = Paint()..color = Colors.white.withValues(alpha: 0.5);
    canvas.drawCircle(const Offset(-18, -19), 3, grommet);
    canvas.drawCircle(const Offset(18, -19), 3, grommet);

    _drawCuteFace(canvas, center: const Offset(0, 6));
  }

  // 7. Notifications: Cute peaceful swaying bell character
  void _drawPeacefulBellCharacter(Canvas canvas, double t) {
    canvas.save();
    canvas.rotate((t - 0.5) * 0.10);

    // Clapper at bottom
    canvas.drawCircle(const Offset(0, 34), 8.5, Paint()..color = _goldBright);

    // Top bell knob
    canvas.drawCircle(
      const Offset(0, -38),
      7,
      Paint()..color = _goldBright,
    );

    // Bell dome path
    final bell = Path()
      ..moveTo(-30, -8)
      ..quadraticBezierTo(-30, -35, 0, -35)
      ..quadraticBezierTo(30, -35, 30, -8)
      ..lineTo(38, 22)
      ..quadraticBezierTo(40, 30, 30, 30)
      ..lineTo(-30, 30)
      ..quadraticBezierTo(-40, 30, -38, 22)
      ..close();
    canvas.drawPath(
      bell,
      Paint()
        ..shader = _tealBodyGradient.createShader(
          const Rect.fromLTWH(-40, -35, 80, 66),
        ),
    );
    _drawCuteFace(canvas, center: const Offset(0, 4), sleeping: true);
    canvas.restore();
  }

  // 8. Khums: Cute serene safe-vault character with golden dial
  void _drawKhumsVaultCharacter(Canvas canvas) {
    // Little vault feet
    final footPaint = Paint()..color = const Color(0xFF016B70);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-30, 30, 12, 8),
        const Radius.circular(4),
      ),
      footPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(18, 30, 12, 8),
        const Radius.circular(4),
      ),
      footPaint,
    );

    final body = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-42, -34, 84, 68),
      const Radius.circular(20),
    );
    canvas.drawRRect(
      body,
      Paint()..shader = _tealBodyGradient.createShader(body.outerRect),
    );
    // Inner vault door frame
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-34, -26, 68, 52),
        const Radius.circular(14),
      ),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    // Golden vault wheel on right
    canvas.drawCircle(const Offset(22, 0), 9.5, Paint()..color = _goldBright);
    canvas.drawCircle(const Offset(22, 0), 4.0, Paint()..color = _goldRich);

    _drawCuteFace(canvas, center: const Offset(-10, 2), eyeSpacing: 18);
  }

  // 9. Wallets / Categories: Cute layered cards character
  void _drawWalletsStackCharacter(Canvas canvas) {
    // Back tilted card
    canvas.save();
    canvas.translate(0, -10);
    canvas.rotate(-0.12);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-36, -24, 72, 46),
        const Radius.circular(14),
      ),
      Paint()..color = _violetSoft.withValues(alpha: 0.72),
    );
    canvas.restore();

    // Front main wallet card
    final card = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-44, -24, 88, 58),
      const Radius.circular(18),
    );
    canvas.drawRRect(
      card,
      Paint()..shader = _tealBodyGradient.createShader(card.outerRect),
    );
    // Golden EMV chip
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(20, -14, 15, 11),
        const Radius.circular(3.5),
      ),
      Paint()..color = _goldBright,
    );
    _drawCuteFace(canvas, center: const Offset(-8, 7), eyeSpacing: 20);
  }

  // 10. Reports: Cute analytics chart board character
  void _drawReportsAnalyticsCharacter(Canvas canvas) {
    final board = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-44, -32, 88, 64),
      const Radius.circular(18),
    );
    canvas.drawRRect(
      board,
      Paint()..shader = _tealBodyGradient.createShader(board.outerRect),
    );
    // Rising trend line with gold dot at peak
    final trend = Path()
      ..moveTo(-26, -6)
      ..lineTo(-10, -16)
      ..lineTo(6, -10)
      ..lineTo(24, -22);
    canvas.drawPath(
      trend,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawCircle(const Offset(24, -22), 4.5, Paint()..color = _goldBright);
    _drawCuteFace(canvas, center: const Offset(0, 10));
  }

  void _drawFloatingBadgeAndSparkles(
    Canvas canvas,
    double cx,
    double cy,
    double bob,
  ) {
    // Floating golden coin with '+' / star top-right
    final coin = Offset(cx + 44, cy - 48 - bob * 0.8);
    canvas.drawCircle(coin, 13.5, Paint()..color = _goldBright);
    canvas.drawCircle(
      coin,
      13.5,
      Paint()
        ..color = _goldRich
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    final plus = Paint()
      ..color = const Color(0xFF7A5600)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(coin.translate(-4, 0), coin.translate(4, 0), plus);
    canvas.drawLine(coin.translate(0, -4), coin.translate(0, 4), plus);

    // Twinkling 4-point vector stars
    final twinkle = 0.65 + 0.35 * math.sin(progress * math.pi);
    _drawFourPointStar(
      canvas,
      Offset(cx - 54, cy - 52 + bob * 0.3),
      7.2 * twinkle,
      _goldBright,
    );
    _drawFourPointStar(
      canvas,
      Offset(cx + 76, cy - 26 - bob * 0.4),
      5.8 * twinkle,
      _tealPrimary,
    );
    _drawFourPointStar(
      canvas,
      Offset(cx - 74, cy + 28 + bob * 0.4),
      5.2,
      _violetSoft.withValues(alpha: 0.75),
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
  bool shouldRepaint(covariant _SceneVectorPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.isDark != isDark ||
        oldDelegate.scene != scene;
  }
}
