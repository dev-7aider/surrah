import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:pockaw/core/constants/app_colors.dart';
import 'package:pockaw/core/constants/app_text_styles.dart';
import 'package:pockaw/core/extensions/string_extension.dart';
import 'package:pockaw/features/category/data/model/icon_type.dart';

class CategoryIcon extends StatelessWidget {
  final IconType iconType;
  final String icon;
  final String iconBackground;
  final EdgeInsetsGeometry padding;

  const CategoryIcon({
    super.key,
    required this.iconType,
    required this.icon,
    required this.iconBackground,
    this.padding = const EdgeInsets.all(6),
  });

  @override
  Widget build(BuildContext context) {
    Widget iconWidget = const SizedBox.shrink();
    Color? backgroundColor = context.purpleBackground;

    if (iconBackground.isNotEmpty) {
      backgroundColor = Color(
        int.parse(iconBackground.replaceAll('#', '0xff')),
      );
    }

    switch (iconType) {
      case IconType.emoji:
        iconWidget = Center(
          child: FittedBox(
            fit: BoxFit.contain,
            child: Padding(
              padding: const EdgeInsets.all(1),
              child: Text(
                icon,
                style: AppTextStyles.heading4.copyWith(fontSize: 28, height: 1.1),
              ),
            ),
          ),
        );
        backgroundColor = null;
      case IconType.initial:
        iconWidget = Center(
          child: AutoSizeText(
            icon,
            minFontSize: 16,
            maxFontSize: 24,
            maxLines: 1,
            textAlign: TextAlign.center,
            style: AppTextStyles.heading4.copyWith(
              height: 0.9,
              fontVariations: const [FontVariation.weight(700)],
              color: context.primaryText,
            ),
          ),
        );
        backgroundColor = null;
      case IconType.asset:
        final assetPath = icon.containsImageExtension
            ? icon
            : 'assets/categories/$icon.webp';
        iconWidget = Image.asset(
          assetPath,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.medium,
        );
        backgroundColor = null;
    }

    return AspectRatio(
      aspectRatio: 1 / 1,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(color: backgroundColor),
        child: icon.isEmpty
            ? const Center(
                child: HugeIcon(
                  icon: HugeIcons.strokeRoundedPizza01,
                  size: 24,
                ),
              )
            : iconWidget,
      ),
    );
  }
}
