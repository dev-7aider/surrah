import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:pockaw/core/constants/app_colors.dart';
import 'package:pockaw/core/extensions/popup_extension.dart';
import 'package:pockaw/core/router/routes.dart';
import 'package:pockaw/features/planned_purchases/presentation/components/add_planned_item_bottom_sheet.dart';

class QuickFabMenuNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;
  void open() => state = true;
  void close() {
    if (state) state = false;
  }
}

final quickFabMenuOpenProvider =
    NotifierProvider<QuickFabMenuNotifier, bool>(QuickFabMenuNotifier.new);

class QuickFabMenuOverlay extends ConsumerStatefulWidget {
  final bool isDesktop;

  const QuickFabMenuOverlay({
    super.key,
    this.isDesktop = false,
  });

  @override
  ConsumerState<QuickFabMenuOverlay> createState() =>
      _QuickFabMenuOverlayState();
}

class _QuickFabMenuOverlayState extends ConsumerState<QuickFabMenuOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  /// Exact vertical center of the '+' button inside MobileBottomAppBar
  /// (8px bottom margin + 1.5px border + 12px padding + 25px button radius).
  static const double _plusCenterFromBottom = 46.5;

  /// Orbit radius around the '+' button center.
  static const double _orbitRadius = 116.0;

  /// Diameter of each circular icon-only Floating Action Button.
  static const double _fabSize = 52.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
      reverseDuration: const Duration(milliseconds: 230),
    );
    if (ref.read(quickFabMenuOpenProvider)) {
      _controller.value = 1.0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _closeMenu() {
    ref.read(quickFabMenuOpenProvider.notifier).close();
  }

  void _runAction(VoidCallback action) {
    _closeMenu();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) action();
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<bool>(quickFabMenuOpenProvider, (prev, isOpen) {
      if (isOpen) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });

    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    String t(String a, String e) => isArabic ? a : e;

    // 4 symmetric angles forming a circular halo arc around the '+' button:
    // 144°, 108°, 72°, 36° (uniform 36° spacing centered around 90° straight up)
    final items = <_RadialFabItem>[
      _RadialFabItem(
        heroTag: 'radial_fab_debt',
        tooltip: t('إضافة دين', 'Add Debt'),
        angleDeg: 144.0,
        icon: HugeIcons.strokeRoundedUserGroup,
        color: AppColors.red,
        onTap: () => _runAction(() => context.push(Routes.debtForm)),
      ),
      _RadialFabItem(
        heroTag: 'radial_fab_tx',
        tooltip: t('صرف أو إيداع', 'Expense or Deposit'),
        angleDeg: 108.0,
        icon: HugeIcons.strokeRoundedMoneyExchange03,
        color: AppColors.primary,
        onTap: () => _runAction(() => context.push(Routes.transactionForm)),
      ),
      _RadialFabItem(
        heroTag: 'radial_fab_plan',
        tooltip: t('خطة مستقبلية', 'Future Plan'),
        angleDeg: 72.0,
        icon: HugeIcons.strokeRoundedShoppingBag01,
        color: AppColors.tertiary,
        onTap: () => _runAction(
          () => context.openBottomSheet(
            child: const AddPlannedItemBottomSheet(),
          ),
        ),
      ),
      _RadialFabItem(
        heroTag: 'radial_fab_sub',
        tooltip: t('إضافة اشتراك', 'Add Subscription'),
        angleDeg: 36.0,
        icon: HugeIcons.strokeRoundedRepeat,
        color: AppColors.purple,
        onTap: () => _runAction(() => context.push(Routes.subscriptionForm)),
      ),
    ];

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        if (_controller.isDismissed) {
          return const SizedBox.shrink();
        }

        final isReversing = _controller.status == AnimationStatus.reverse;
        final scrimT = Curves.easeInOut.transform(_controller.value);

        return Positioned.fill(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final originX = widget.isDesktop
                  ? 56.0
                  : constraints.maxWidth / 2;
              final originBottom = widget.isDesktop
                  ? 44.0
                  : _plusCenterFromBottom;

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  // 1. Smooth blurred backdrop scrim
                  Positioned.fill(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _closeMenu,
                      child: BackdropFilter(
                        filter: ImageFilter.blur(
                          sigmaX: 4.5 * scrimT,
                          sigmaY: 4.5 * scrimT,
                        ),
                        child: Container(
                          color: Colors.black.withValues(
                            alpha: (isDark ? 0.52 : 0.32) * scrimT,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // 2. Subtle glowing orbit ring hint around '+'
                  if (!widget.isDesktop)
                    Positioned(
                      left: originX - _orbitRadius,
                      bottom: originBottom - _orbitRadius,
                      child: IgnorePointer(
                        child: Opacity(
                          opacity: (0.16 * scrimT).clamp(0.0, 1.0),
                          child: Transform.scale(
                            scale: 0.65 + 0.35 * scrimT,
                            child: Container(
                              width: _orbitRadius * 2,
                              height: _orbitRadius * 2,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isDark
                                      ? Colors.white38
                                      : AppColors.primary,
                                  width: 1.2,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                  // 3. 4 Circular Icon-Only Floating Action Buttons on the arc
                  for (int i = 0; i < items.length; i++)
                    _buildRadialButton(
                      item: items[i],
                      index: i,
                      total: items.length,
                      originX: originX,
                      originBottom: originBottom,
                      isReversing: isReversing,
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildRadialButton({
    required _RadialFabItem item,
    required int index,
    required int total,
    required double originX,
    required double originBottom,
    required bool isReversing,
  }) {
    // Stagger gently when opening; retract smoothly in unison when closing
    final double rawT;
    if (isReversing) {
      final revStart = (index * 0.04).clamp(0.0, 0.16);
      rawT = ((_controller.value - revStart) / (1.0 - revStart)).clamp(
        0.0,
        1.0,
      );
    } else {
      final start = (index * 0.07).clamp(0.0, 0.25);
      final end = (0.76 + index * 0.08).clamp(0.76, 1.0);
      rawT = ((_controller.value - start) / (end - start)).clamp(0.0, 1.0);
    }

    // Spring outward on open, smooth cubic glide inward on close
    final double radiusFactor = isReversing
        ? Curves.easeInCubic.transform(rawT)
        : Curves.easeOutBack.transform(rawT);
    final double scale = isReversing
        ? Curves.easeInCubic.transform(rawT)
        : Curves.easeOutBack.transform(rawT);
    final double opacity = Curves.easeInOut.transform(rawT);
    final double spinRadians =
        (1.0 - Curves.easeOutCubic.transform(rawT)) * -0.35;

    final double angleRad = widget.isDesktop
        ? (15.0 + index * 23.0) * (math.pi / 180.0)
        : item.angleDeg * (math.pi / 180.0);

    final double currentRadius = _orbitRadius * radiusFactor;
    final double dx = currentRadius * math.cos(angleRad);
    final double dy = currentRadius * math.sin(angleRad);

    return Positioned(
      left: originX + dx - (_fabSize / 2),
      bottom: originBottom + dy - (_fabSize / 2),
      child: Opacity(
        opacity: opacity,
        child: Transform.scale(
          scale: scale.clamp(0.0, 1.25),
          child: Transform.rotate(
            angle: spinRadians,
            child: SizedBox(
              width: _fabSize,
              height: _fabSize,
              child: FloatingActionButton(
                heroTag: item.heroTag,
                tooltip: item.tooltip,
                elevation: 6,
                highlightElevation: 10,
                backgroundColor: item.color,
                foregroundColor: Colors.white,
                shape: CircleBorder(
                  side: BorderSide(
                    color: Colors.white.withValues(alpha: 0.28),
                    width: 1.5,
                  ),
                ),
                onPressed: item.onTap,
                child: HugeIcon(
                  icon: item.icon,
                  color: Colors.white,
                  size: 23,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RadialFabItem {
  final String heroTag;
  final String tooltip;
  final double angleDeg;
  final List<List<dynamic>> icon;
  final Color color;
  final VoidCallback onTap;

  const _RadialFabItem({
    required this.heroTag,
    required this.tooltip,
    required this.angleDeg,
    required this.icon,
    required this.color,
    required this.onTap,
  });
}
