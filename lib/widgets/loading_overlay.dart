import 'package:flutter/material.dart';
import '../constants/constants.dart';

/// Full-screen loading overlay that can be displayed over any content
/// 
/// Shows a semi-transparent background with centered loading indicator
/// and optional message. Prevents user interaction while loading.
class LoadingOverlay extends StatelessWidget {
  /// Whether to show the loading overlay
  final bool isLoading;
  
  /// The child widget to display below the overlay
  final Widget child;
  
  /// Optional loading message to display
  final String? message;
  
  /// Background color of the overlay
  final Color backgroundColor;
  
  /// Opacity of the background overlay
  final double backgroundOpacity;
  
  /// Color of the loading indicator
  final Color? indicatorColor;

  const LoadingOverlay({
    super.key,
    required this.isLoading,
    required this.child,
    this.message,
    this.backgroundColor = AppColors.overlay,
    this.backgroundOpacity = 0.5,
    this.indicatorColor,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Main content
        child,
        
        // Loading overlay
        if (isLoading)
          Positioned.fill(
            child: Container(
              color: backgroundColor.withValues(alpha: backgroundOpacity),
              child: Center(
                child: Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: AppDimensions.borderRadiusLg,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppDimensions.spacingLg),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Loading indicator
                        CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            indicatorColor ?? AppColors.primary,
                          ),
                        ),
                        
                        // Optional message
                        if (message != null) ...[
                          const SizedBox(height: AppDimensions.spacingMd),
                          SizedBox(
                            width: 200,
                            child: Text(
                              message!,
                              style: const TextStyle(
                                fontSize: AppDimensions.fontBodyMd,
                                color: AppColors.textPrimary,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Simple inline loading indicator for smaller sections
class InlineLoadingIndicator extends StatelessWidget {
  /// Optional loading message
  final String? message;
  
  /// Size of the loading indicator
  final double size;
  
  /// Color of the loading indicator
  final Color? color;

  const InlineLoadingIndicator({
    super.key,
    this.message,
    this.size = AppDimensions.iconLg,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation<Color>(
                color ?? AppColors.primary,
              ),
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: AppDimensions.spacingMd),
            Text(
              message!,
              style: const TextStyle(
                fontSize: AppDimensions.fontBodySm,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

/// Shimmer loading effect for list items
class ShimmerLoading extends StatefulWidget {
  /// Height of the shimmer box
  final double height;
  
  /// Width of the shimmer box
  final double? width;
  
  /// Border radius of the shimmer box
  final BorderRadius? borderRadius;

  const ShimmerLoading({
    super.key,
    required this.height,
    this.width,
    this.borderRadius,
  });

  @override
  State<ShimmerLoading> createState() => _ShimmerLoadingState();
}

class _ShimmerLoadingState extends State<ShimmerLoading>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
    
    _animation = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          height: widget.height,
          width: widget.width ?? double.infinity,
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius ?? AppDimensions.borderRadiusMd,
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: const [
                AppColors.backgroundLight,
                AppColors.divider,
                AppColors.backgroundLight,
              ],
              stops: [
                _animation.value - 0.3,
                _animation.value,
                _animation.value + 0.3,
              ],
            ),
          ),
        );
      },
    );
  }
}
