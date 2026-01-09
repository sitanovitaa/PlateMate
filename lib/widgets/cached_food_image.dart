import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../constants/constants.dart';

/// Cached network image widget optimized for food images
/// 
/// Provides automatic caching, loading placeholder, and error handling
/// for food images throughout the app. Improves performance by caching
/// images locally and reducing network requests.
class CachedFoodImage extends StatelessWidget {
  /// URL of the image to display
  final String imageUrl;
  
  /// Width of the image container
  final double width;
  
  /// Height of the image container
  final double height;
  
  /// Border radius for the image
  final BorderRadius? borderRadius;
  
  /// Box fit for the image
  final BoxFit fit;

  const CachedFoodImage({
    super.key,
    required this.imageUrl,
    this.width = 80,
    this.height = 80,
    this.borderRadius,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius ?? AppDimensions.borderRadiusMd,
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        width: width,
        height: height,
        fit: fit,
        placeholder: (context, url) => _buildPlaceholder(isLoading: true),
        errorWidget: (context, url, error) => _buildPlaceholder(isLoading: false),
        // Cache configuration
        fadeInDuration: const Duration(milliseconds: 300),
        fadeOutDuration: const Duration(milliseconds: 300),
        memCacheWidth: (width * 2).toInt(), // 2x for high DPI screens
        memCacheHeight: (height * 2).toInt(),
      ),
    );
  }

  /// Builds placeholder widget for loading or error states
  Widget _buildPlaceholder({required bool isLoading}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.backgroundLight,
        borderRadius: borderRadius ?? AppDimensions.borderRadiusMd,
      ),
      child: isLoading
          ? const Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              ),
            )
          : const Icon(
              Icons.restaurant,
              size: AppDimensions.iconLg,
              color: AppColors.textHint,
            ),
    );
  }
}
