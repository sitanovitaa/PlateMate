import 'package:flutter/material.dart';
import '../constants/constants.dart';

/// Horizontal progress bar for displaying nutrient consumption
/// 
/// Shows label, animated progress bar, and current/target values.
/// Color-coded by nutrient type: protein (red), carbs (yellow), fat (blue).
class NutrientBar extends StatefulWidget {
  /// Nutrient label (e.g., "Protein", "Karbo", "Lemak")
  final String label;
  
  /// Current consumed value
  final double current;
  
  /// Target daily value
  final double target;
  
  /// Unit of measurement (e.g., "g", "mg")
  final String unit;
  
  /// Bar color (defaults based on nutrient type if not specified)
  final Color? color;
  
  /// Duration for value change animation
  final Duration animationDuration;

  const NutrientBar({
    super.key,
    required this.label,
    required this.current,
    required this.target,
    required this.unit,
    this.color,
    this.animationDuration = const Duration(milliseconds: 800),
  });

  @override
  State<NutrientBar> createState() => _NutrientBarState();
}

class _NutrientBarState extends State<NutrientBar> 
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _progressAnimation;
  double _previousProgress = 0.0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );
    _updateAnimation();
  }

  @override
  void didUpdateWidget(NutrientBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.current != widget.current || 
        oldWidget.target != widget.target) {
      _updateAnimation();
    }
  }

  void _updateAnimation() {
    final double newProgress = widget.target > 0 
        ? (widget.current / widget.target).clamp(0.0, 1.0) 
        : 0.0;
    
    _progressAnimation = Tween<double>(
      begin: _previousProgress,
      end: newProgress,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    
    _previousProgress = newProgress;
    _animationController.forward(from: 0.0);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final barColor = widget.color ?? _getDefaultColor(widget.label);
    final percentage = widget.target > 0 
        ? ((widget.current / widget.target) * 100).clamp(0.0, 100.0) 
        : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Label and values
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              widget.label,
              style: const TextStyle(
                fontSize: AppDimensions.fontBodySm,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              '${widget.current.toStringAsFixed(0)}/${widget.target.toStringAsFixed(0)} ${widget.unit}',
              style: TextStyle(
                fontSize: AppDimensions.fontBodySm,
                fontWeight: FontWeight.w600,
                color: barColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.spacingSm),
        
        // Animated progress bar
        AnimatedBuilder(
          animation: _progressAnimation,
          builder: (context, child) {
            return Stack(
              children: [
                // Background track
                Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppColors.divider,
                    borderRadius: AppDimensions.borderRadiusSm,
                  ),
                ),
                
                // Progress bar
                FractionallySizedBox(
                  widthFactor: _progressAnimation.value,
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: barColor,
                      borderRadius: AppDimensions.borderRadiusSm,
                      boxShadow: [
                        BoxShadow(
                          color: barColor.withValues(alpha: 0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: AppDimensions.spacingXs),
        
        // Percentage text
        Text(
          '${percentage.toStringAsFixed(0)}%',
          style: const TextStyle(
            fontSize: AppDimensions.fontCaption,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  /// Get default color based on nutrient type
  Color _getDefaultColor(String label) {
    final lowerLabel = label.toLowerCase();
    
    if (lowerLabel.contains('protein')) {
      return AppColors.error; // Red for protein
    } else if (lowerLabel.contains('karbo') || 
               lowerLabel.contains('carb')) {
      return AppColors.warning; // Yellow for carbs
    } else if (lowerLabel.contains('lemak') || 
               lowerLabel.contains('fat')) {
      return AppColors.info; // Blue for fat
    } else if (lowerLabel.contains('kalori') || 
               lowerLabel.contains('calor')) {
      return AppColors.secondary; // Orange for calories
    }
    
    return AppColors.primary; // Default color
  }
}

/// Compact version of nutrient bar for smaller displays
class CompactNutrientBar extends StatelessWidget {
  /// Nutrient label
  final String label;
  
  /// Current consumed value
  final double current;
  
  /// Target daily value
  final double target;
  
  /// Bar color
  final Color color;

  const CompactNutrientBar({
    super.key,
    required this.label,
    required this.current,
    required this.target,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final progress = target > 0 ? (current / target).clamp(0.0, 1.0) : 0.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: AppDimensions.fontCaption,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppDimensions.spacingXs),
        SizedBox(
          height: 4,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: AppColors.divider,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ),
        const SizedBox(height: AppDimensions.spacingXs),
        Text(
          '${current.toStringAsFixed(0)}/${target.toStringAsFixed(0)}',
          style: TextStyle(
            fontSize: AppDimensions.fontCaption,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}
