import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:platemate/constants/app_colors.dart';
import 'package:platemate/constants/app_dimensions.dart';

/// Base shimmer configuration for consistent loading states
class _ShimmerConfig {
  static const Color baseColor = Color(0xFFE0E0E0);
  static const Color highlightColor = Color(0xFFF5F5F5);
  static const Duration period = Duration(milliseconds: 1500);
}

/// A simple rectangular shimmer box
///
/// Example usage:
/// ```dart
/// ShimmerBox(
///   width: 200,
///   height: 100,
///   borderRadius: AppDimensions.radiusMd,
/// )
/// ```
class ShimmerBox extends StatelessWidget {
  /// Width of the shimmer box
  final double? width;

  /// Height of the shimmer box
  final double height;

  /// Border radius of the shimmer box
  final double borderRadius;

  /// Margin around the shimmer box
  final EdgeInsetsGeometry? margin;

  const ShimmerBox({
    super.key,
    this.width,
    required this.height,
    this.borderRadius = AppDimensions.radiusMd,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: _ShimmerConfig.baseColor,
      highlightColor: _ShimmerConfig.highlightColor,
      period: _ShimmerConfig.period,
      child: Container(
        width: width,
        height: height,
        margin: margin,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}

/// A circular shimmer, perfect for avatars
///
/// Example usage:
/// ```dart
/// ShimmerCircle(
///   size: AppDimensions.avatarMd,
/// )
/// ```
class ShimmerCircle extends StatelessWidget {
  /// Diameter of the shimmer circle
  final double size;

  /// Margin around the shimmer circle
  final EdgeInsetsGeometry? margin;

  const ShimmerCircle({
    super.key,
    this.size = AppDimensions.avatarMd,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: _ShimmerConfig.baseColor,
      highlightColor: _ShimmerConfig.highlightColor,
      period: _ShimmerConfig.period,
      child: Container(
        width: size,
        height: size,
        margin: margin,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

/// Shimmer loading skeleton for food list items
///
/// Example usage:
/// ```dart
/// ShimmerFoodCard()
/// ```
class ShimmerFoodCard extends StatelessWidget {
  const ShimmerFoodCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: _ShimmerConfig.baseColor,
      highlightColor: _ShimmerConfig.highlightColor,
      period: _ShimmerConfig.period,
      child: Container(
        margin: const EdgeInsets.symmetric(
          horizontal: AppDimensions.screenPaddingHorizontal,
          vertical: AppDimensions.spacingSm,
        ),
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        decoration: BoxDecoration(
          color: AppColors.cardLight,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image placeholder
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
              ),
            ),
            const SizedBox(width: AppDimensions.spacingMd),
            // Content placeholder
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Container(
                    width: double.infinity,
                    height: 16,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusSm),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spacingSm),
                  // Subtitle
                  Container(
                    width: 120,
                    height: 12,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusSm),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spacingMd),
                  // Calories
                  Container(
                    width: 80,
                    height: 14,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusSm),
                    ),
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

/// Shimmer loading skeleton for nutrient progress bars
///
/// Example usage:
/// ```dart
/// ShimmerNutrientBar()
/// ```
class ShimmerNutrientBar extends StatelessWidget {
  const ShimmerNutrientBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: _ShimmerConfig.baseColor,
      highlightColor: _ShimmerConfig.highlightColor,
      period: _ShimmerConfig.period,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label
          Container(
            width: 100,
            height: 14,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
            ),
          ),
          const SizedBox(height: AppDimensions.spacingSm),
          // Progress bar
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                  ),
                ),
              ),
              const SizedBox(width: AppDimensions.spacingSm),
              // Value
              Container(
                width: 60,
                height: 14,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Shimmer loading skeleton for a full nutrition summary
///
/// Example usage:
/// ```dart
/// ShimmerNutritionSummary()
/// ```
class ShimmerNutritionSummary extends StatelessWidget {
  const ShimmerNutritionSummary({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: _ShimmerConfig.baseColor,
      highlightColor: _ShimmerConfig.highlightColor,
      period: _ShimmerConfig.period,
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        decoration: BoxDecoration(
          color: AppColors.cardLight,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        ),
        child: Column(
          children: [
            // Ring chart placeholder
            Container(
              width: 120,
              height: 120,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(height: AppDimensions.spacingLg),
            // Nutrient bars
            ...List.generate(
              3,
              (index) => Padding(
                padding: const EdgeInsets.only(bottom: AppDimensions.spacingMd),
                child: const ShimmerNutrientBar(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shimmer loading for a list of items
///
/// Example usage:
/// ```dart
/// ShimmerList(
///   itemCount: 5,
///   itemBuilder: (context, index) => ShimmerFoodCard(),
/// )
/// ```
class ShimmerList extends StatelessWidget {
  /// Number of shimmer items to display
  final int itemCount;

  /// Builder for each shimmer item
  final Widget Function(BuildContext context, int index) itemBuilder;

  const ShimmerList({
    super.key,
    this.itemCount = 5,
    required this.itemBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: itemCount,
      itemBuilder: itemBuilder,
    );
  }
}
