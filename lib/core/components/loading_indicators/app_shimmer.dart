import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:pockaw/core/constants/app_colors.dart';
import 'package:pockaw/core/constants/app_radius.dart';
import 'package:pockaw/core/constants/app_spacing.dart';

/// Smooth, GPU-accelerated shimmer effect adapted to Pockaw's Light & Dark themes.
class AppShimmer extends StatefulWidget {
  final Widget child;

  const AppShimmer({
    super.key,
    required this.child,
  });

  @override
  State<AppShimmer> createState() => _AppShimmerState();
}

class _AppShimmerState extends State<AppShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1450),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    final baseColor = isDark
        ? const Color(0xFF262530)
        : const Color(0xFFEAE8F3);
    final highlightColor = isDark
        ? const Color(0xFF3A384A)
        : const Color(0xFFFDFCFF);

    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final slide = (_controller.value * 2.6) - 0.8;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: isRtl
                  ? const Alignment(1.0, -0.25)
                  : const Alignment(-1.0, -0.25),
              end: isRtl
                  ? const Alignment(-1.0, 0.25)
                  : const Alignment(1.0, 0.25),
              colors: [baseColor, highlightColor, baseColor],
              stops: [
                (slide - 0.32).clamp(0.0, 1.0),
                slide.clamp(0.0, 1.0),
                (slide + 0.32).clamp(0.0, 1.0),
              ],
            ).createShader(bounds);
          },
          child: child,
        );
      },
    );
  }
}

/// Solid bone primitive painted by [AppShimmer]'s [ShaderMask].
class ShimmerBone extends StatelessWidget {
  final double? width;
  final double height;
  final double radius;
  final BoxShape shape;

  const ShimmerBone({
    super.key,
    this.width,
    required this.height,
    this.radius = AppRadius.radius8,
    this.shape = BoxShape.rectangle,
  });

  const ShimmerBone.circle({
    super.key,
    required double size,
  }) : width = size,
       height = size,
       radius = 0,
       shape = BoxShape.circle;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final boneFill = isDark
        ? const Color(0xFF262530)
        : const Color(0xFFEAE8F3);

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: boneFill,
        shape: shape,
        borderRadius: shape == BoxShape.circle
            ? null
            : BorderRadius.circular(radius),
      ),
    );
  }
}

/// Inline shimmer pill for small status bars or single fields.
class AppShimmerInline extends StatelessWidget {
  final double width;
  final double height;
  final double radius;

  const AppShimmerInline({
    super.key,
    this.width = 96,
    this.height = 16,
    this.radius = AppRadius.radius8,
  });

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ShimmerBone(
        width: width,
        height: height,
        radius: radius,
      ),
    );
  }
}

/// Matches [BalanceCard] & [BudgetSummaryCard].
class AppShimmerBalanceCard extends StatelessWidget {
  const AppShimmerBalanceCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.spacing16),
      decoration: BoxDecoration(
        color: context.secondaryBackground,
        borderRadius: BorderRadius.circular(AppRadius.radius12),
        border: Border.all(color: context.secondaryBorderLighter),
      ),
      child: const AppShimmer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ShimmerBone(width: 84, height: 13, radius: AppRadius.radius4),
                Row(
                  children: [
                    ShimmerBone.circle(size: 30),
                    Gap(AppSpacing.spacing8),
                    ShimmerBone.circle(size: 30),
                  ],
                ),
              ],
            ),
            Gap(AppSpacing.spacing12),
            ShimmerBone(width: 130, height: 28, radius: AppRadius.radiusFull),
            Gap(AppSpacing.spacing12),
            ShimmerBone(width: 185, height: 34, radius: AppRadius.radius8),
          ],
        ),
      ),
    );
  }
}

/// Matches an individual [TransactionCard] inside [CashFlowCards].
class AppShimmerStatCard extends StatelessWidget {
  const AppShimmerStatCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.spacing16),
      decoration: BoxDecoration(
        color: context.secondaryBackground,
        borderRadius: BorderRadius.circular(AppRadius.radius12),
        border: Border.all(color: context.secondaryBorderLighter),
      ),
      child: const AppShimmer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShimmerBone(width: 95, height: 12, radius: AppRadius.radius4),
            Gap(AppSpacing.spacing12),
            ShimmerBone(width: 120, height: 24, radius: AppRadius.radius8),
            Gap(AppSpacing.spacing12),
            Row(
              children: [
                ShimmerBone(
                  width: 46,
                  height: 18,
                  radius: AppRadius.radiusFull,
                ),
                Gap(AppSpacing.spacing8),
                Expanded(
                  child: ShimmerBone(height: 11, radius: AppRadius.radius4),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Matches [SpendingProgressChart].
class AppShimmerSpendingProgress extends StatelessWidget {
  const AppShimmerSpendingProgress({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.spacing16),
      decoration: BoxDecoration(
        color: context.secondaryBackground,
        borderRadius: BorderRadius.circular(AppRadius.radius12),
        border: Border.all(color: context.secondaryBorderLighter),
      ),
      child: const AppShimmer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ShimmerBone(width: 135, height: 14, radius: AppRadius.radius4),
                ShimmerBone(width: 68, height: 12, radius: AppRadius.radius4),
              ],
            ),
            Gap(AppSpacing.spacing16),
            ShimmerBone(
              width: double.infinity,
              height: 16,
              radius: AppRadius.radiusFull,
            ),
            Gap(AppSpacing.spacing16),
            Row(
              children: [
                ShimmerBone(
                  width: 68,
                  height: 14,
                  radius: AppRadius.radiusFull,
                ),
                Gap(AppSpacing.spacing8),
                ShimmerBone(
                  width: 78,
                  height: 14,
                  radius: AppRadius.radiusFull,
                ),
                Gap(AppSpacing.spacing8),
                ShimmerBone(
                  width: 60,
                  height: 14,
                  radius: AppRadius.radiusFull,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Matches [TransactionTile], [PlannedPurchaseItemTile], category rows, wallet rows, currency rows, etc.
class AppShimmerTileList extends StatelessWidget {
  final int itemCount;
  final bool compact;
  final EdgeInsetsGeometry padding;
  final bool shrinkWrap;

  const AppShimmerTileList({
    super.key,
    this.itemCount = 5,
    this.compact = false,
    this.padding = const EdgeInsets.symmetric(horizontal: AppSpacing.spacing16),
    this.shrinkWrap = true,
  });

  @override
  Widget build(BuildContext context) {
    final iconSize = compact ? 38.0 : 48.0;
    return ListView.separated(
      padding: padding,
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      itemCount: itemCount,
      separatorBuilder: (_, _) => Gap(
        compact ? AppSpacing.spacing8 : AppSpacing.spacing12,
      ),
      itemBuilder: (context, index) {
        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.spacing12,
            vertical: compact ? AppSpacing.spacing8 : AppSpacing.spacing12,
          ),
          decoration: BoxDecoration(
            color: context.secondaryBackground,
            borderRadius: BorderRadius.circular(AppRadius.radius12),
            border: Border.all(color: context.secondaryBorderLighter),
          ),
          child: AppShimmer(
            child: Row(
              children: [
                ShimmerBone(
                  width: iconSize,
                  height: iconSize,
                  radius: AppRadius.radius12,
                ),
                const Gap(AppSpacing.spacing12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FractionallySizedBox(
                        widthFactor: index.isEven ? 0.68 : 0.52,
                        child: const ShimmerBone(
                          height: 14,
                          radius: AppRadius.radius4,
                        ),
                      ),
                      const Gap(AppSpacing.spacing8),
                      FractionallySizedBox(
                        widthFactor: index.isEven ? 0.42 : 0.35,
                        child: const ShimmerBone(
                          height: 11,
                          radius: AppRadius.radius4,
                        ),
                      ),
                    ],
                  ),
                ),
                const Gap(AppSpacing.spacing12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ShimmerBone(
                      width: 68,
                      height: 14,
                      radius: AppRadius.radius4,
                    ),
                    Gap(AppSpacing.spacing4),
                    ShimmerBone(
                      width: 44,
                      height: 10,
                      radius: AppRadius.radius4,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Matches [BudgetCard], [DebtCard], [SubscriptionCard], [GoalCard], [WalletsScreen], and [Khums] cards.
class AppShimmerCardList extends StatelessWidget {
  final int itemCount;
  final EdgeInsetsGeometry padding;
  final bool shrinkWrap;

  const AppShimmerCardList({
    super.key,
    this.itemCount = 3,
    this.padding = const EdgeInsets.symmetric(horizontal: AppSpacing.spacing16),
    this.shrinkWrap = true,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: padding,
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      itemCount: itemCount,
      separatorBuilder: (_, _) => const Gap(AppSpacing.spacing12),
      itemBuilder: (context, index) => const AppShimmerFeatureCard(),
    );
  }
}

/// Single rich feature card skeleton (icon + title/tag + amount + progress bar + footer metadata).
class AppShimmerFeatureCard extends StatelessWidget {
  const AppShimmerFeatureCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.spacing16),
      decoration: BoxDecoration(
        color: context.secondaryBackground,
        borderRadius: BorderRadius.circular(AppRadius.radius12),
        border: Border.all(color: context.secondaryBorderLighter),
      ),
      child: const AppShimmer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                ShimmerBone(
                  width: 40,
                  height: 40,
                  radius: AppRadius.radius12,
                ),
                Gap(AppSpacing.spacing12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShimmerBone(
                        width: 130,
                        height: 14,
                        radius: AppRadius.radius4,
                      ),
                      Gap(AppSpacing.spacing8),
                      ShimmerBone(
                        width: 72,
                        height: 11,
                        radius: AppRadius.radius4,
                      ),
                    ],
                  ),
                ),
                ShimmerBone(width: 78, height: 18, radius: AppRadius.radius4),
              ],
            ),
            Gap(AppSpacing.spacing16),
            ShimmerBone(
              width: double.infinity,
              height: 8,
              radius: AppRadius.radiusFull,
            ),
            Gap(AppSpacing.spacing12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ShimmerBone(width: 96, height: 11, radius: AppRadius.radius4),
                ShimmerBone(width: 78, height: 11, radius: AppRadius.radius4),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Matches horizontal dashboard carousels ([GoalPinnedHolder], [DebtDashboardHolder], [SubscriptionsDashboardHolder]).
class AppShimmerHorizontalCards extends StatelessWidget {
  final double height;

  const AppShimmerHorizontalCards({
    super.key,
    this.height = 148,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.spacing16),
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 2,
        separatorBuilder: (_, _) => const Gap(AppSpacing.spacing12),
        itemBuilder: (context, index) => const SizedBox(
          width: 280,
          child: AppShimmerFeatureCard(),
        ),
      ),
    );
  }
}

/// Matches chart cards ([MoneyInsiderChart], [SixMonthsIncomeExpenseChart], [SpendingPieChart]).
class AppShimmerChart extends StatelessWidget {
  final bool isCircular;
  final double height;

  const AppShimmerChart({
    super.key,
    this.isCircular = false,
    this.height = 210,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height,
      padding: const EdgeInsets.all(AppSpacing.spacing16),
      decoration: BoxDecoration(
        color: context.secondaryBackground,
        borderRadius: BorderRadius.circular(AppRadius.radius12),
        border: Border.all(color: context.secondaryBorderLighter),
      ),
      child: AppShimmer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ShimmerBone(width: 130, height: 14, radius: AppRadius.radius4),
                ShimmerBone(
                  width: 64,
                  height: 18,
                  radius: AppRadius.radiusFull,
                ),
              ],
            ),
            const Gap(AppSpacing.spacing16),
            Expanded(
              child: isCircular
                  ? const Center(
                      child: ShimmerBone.circle(size: 120),
                    )
                  : const Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ShimmerBone(
                          width: 22,
                          height: 62,
                          radius: AppRadius.radius8,
                        ),
                        ShimmerBone(
                          width: 22,
                          height: 98,
                          radius: AppRadius.radius8,
                        ),
                        ShimmerBone(
                          width: 22,
                          height: 76,
                          radius: AppRadius.radius8,
                        ),
                        ShimmerBone(
                          width: 22,
                          height: 118,
                          radius: AppRadius.radius8,
                        ),
                        ShimmerBone(
                          width: 22,
                          height: 86,
                          radius: AppRadius.radius8,
                        ),
                        ShimmerBone(
                          width: 22,
                          height: 105,
                          radius: AppRadius.radius8,
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Full Home Screen skeleton for [DashboardScreen] initial loading.
class AppShimmerDashboard extends StatelessWidget {
  const AppShimmerDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.spacing16,
        AppSpacing.spacing4,
        AppSpacing.spacing16,
        100,
      ),
      physics: const NeverScrollableScrollPhysics(),
      children: const [
        AppShimmerBalanceCard(),
        Gap(AppSpacing.spacing12),
        Row(
          children: [
            Expanded(child: AppShimmerStatCard()),
            Gap(AppSpacing.spacing12),
            Expanded(child: AppShimmerStatCard()),
          ],
        ),
        Gap(AppSpacing.spacing12),
        AppShimmerSpendingProgress(),
        Gap(AppSpacing.spacing16),
        AppShimmerTileList(
          itemCount: 3,
          padding: EdgeInsets.zero,
        ),
      ],
    );
  }
}

/// Full details/form screen skeleton ([DebtDetailsScreen], [BudgetDetailsScreen], [SubscriptionDetailsScreen], [GoalDetailsScreen], [KhumsDashboardScreen]).
class AppShimmerDetailScreen extends StatelessWidget {
  const AppShimmerDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.spacing16),
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppShimmerFeatureCard(),
          const Gap(AppSpacing.spacing16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.spacing16),
            decoration: BoxDecoration(
              color: context.secondaryBackground,
              borderRadius: BorderRadius.circular(AppRadius.radius12),
              border: Border.all(color: context.secondaryBorderLighter),
            ),
            child: const AppShimmer(
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ShimmerBone(width: 96, height: 13),
                      ShimmerBone(width: 112, height: 13),
                    ],
                  ),
                  Gap(AppSpacing.spacing16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ShimmerBone(width: 115, height: 13),
                      ShimmerBone(width: 84, height: 13),
                    ],
                  ),
                  Gap(AppSpacing.spacing16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ShimmerBone(width: 88, height: 13),
                      ShimmerBone(width: 105, height: 13),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const Gap(AppSpacing.spacing16),
          const AppShimmerTileList(
            itemCount: 3,
            compact: true,
            padding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }
}

/// Icon asset grid skeleton for [CategoryIconAssetPicker].
class AppShimmerGrid extends StatelessWidget {
  final int itemCount;

  const AppShimmerGrid({
    super.key,
    this.itemCount = 16,
  });

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: GridView.builder(
        padding: const EdgeInsets.all(AppSpacing.spacing16),
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: AppSpacing.spacing12,
          crossAxisSpacing: AppSpacing.spacing12,
        ),
        itemCount: itemCount,
        itemBuilder: (_, _) => const ShimmerBone(
          height: 64,
          radius: AppRadius.radius12,
        ),
      ),
    );
  }
}
