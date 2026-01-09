import 'package:flutter/material.dart';
import 'package:platemate/constants/app_colors.dart';
import 'package:platemate/constants/app_dimensions.dart';
import 'package:platemate/widgets/animations/animations.dart';

/// Example demonstration of all animation widgets
///
/// This file provides examples of how to use each animation widget
/// in the PlateMate app. Use this as a reference for implementation.
class AnimationsDemoScreen extends StatefulWidget {
  const AnimationsDemoScreen({super.key});

  @override
  State<AnimationsDemoScreen> createState() => _AnimationsDemoScreenState();
}

class _AnimationsDemoScreenState extends State<AnimationsDemoScreen> {
  double _caloriesConsumed = 1500;
  double _proteinProgress = 0.65;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Animations Demo'),
        backgroundColor: AppColors.primary,
      ),
      body: ListView(
        padding: AppDimensions.screenPadding,
        children: [
          // 1. Animated Ring Chart
          _buildSection(
            'Animated Ring Chart',
            AnimatedRingChart(
              consumed: _caloriesConsumed,
              target: 2000,
              consumedColor: AppColors.primary,
              remainingColor: AppColors.divider,
              center: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${_caloriesConsumed.toInt()}',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Text(
                    '/ 2000 cal',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            action: ElevatedButton(
              onPressed: () {
                setState(() {
                  _caloriesConsumed = (_caloriesConsumed + 200) % 2200;
                });
              },
              child: const Text('Add 200 cal'),
            ),
          ),

          // 2. Animated Progress Bar
          _buildSection(
            'Animated Progress Bar',
            Column(
              children: [
                AnimatedProgressBar(
                  value: _proteinProgress,
                  color: AppColors.success,
                  label: '${(_proteinProgress * 100).toInt()}g / 100g',
                ),
                const SizedBox(height: AppDimensions.spacingMd),
                AnimatedProgressBar(
                  value: 0.8,
                  color: AppColors.secondary,
                  height: 12,
                  useGradient: true,
                  gradientColors: const [
                    AppColors.secondary,
                    AppColors.secondaryLight,
                  ],
                  label: '80g',
                ),
              ],
            ),
            action: ElevatedButton(
              onPressed: () {
                setState(() {
                  _proteinProgress = (_proteinProgress + 0.1) % 1.1;
                });
              },
              child: const Text('Add 10%'),
            ),
          ),

          // 3. Pop Animation
          _buildSection(
            'Pop Animation',
            Center(
              child: PopAnimation(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Button tapped!')),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius:
                        BorderRadius.circular(AppDimensions.radiusLg),
                  ),
                  child: const Text(
                    'Tap Me!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // 4. Fade Slide Animation
          _buildSection(
            'Fade Slide Animation',
            StaggeredListAnimation(
              staggerDelay: const Duration(milliseconds: 100),
              children: List.generate(
                3,
                (index) => Container(
                  margin: const EdgeInsets.only(bottom: AppDimensions.spacingSm),
                  padding: const EdgeInsets.all(AppDimensions.spacingMd),
                  decoration: BoxDecoration(
                    color: AppColors.cardLight,
                    borderRadius:
                        BorderRadius.circular(AppDimensions.radiusMd),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: Text('Staggered Item ${index + 1}'),
                ),
              ),
            ),
          ),

          // 5. Shimmer Loading
          _buildSection(
            'Shimmer Loading',
            Column(
              children: const [
                ShimmerFoodCard(),
                SizedBox(height: AppDimensions.spacingMd),
                ShimmerNutrientBar(),
                SizedBox(height: AppDimensions.spacingMd),
                Row(
                  children: [
                    ShimmerCircle(size: 48),
                    SizedBox(width: AppDimensions.spacingSm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ShimmerBox(height: 16, width: 150),
                          SizedBox(height: AppDimensions.spacingSm),
                          ShimmerBox(height: 12, width: 100),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // 6. Pulse Animation
          _buildSection(
            'Pulse Animation',
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: const [
                PulseAnimation(
                  child: Icon(
                    Icons.notifications,
                    color: AppColors.error,
                    size: 32,
                  ),
                ),
                PulseGlow(
                  color: AppColors.primary,
                  child: CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.primary,
                    child: Icon(Icons.add, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),

          // 7. Count Up Animation
          _buildSection(
            'Count Up Animation',
            Column(
              children: const [
                CountUpAnimation(
                  begin: 0,
                  end: 2000,
                  duration: Duration(seconds: 2),
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                  suffix: ' cal',
                ),
                SizedBox(height: AppDimensions.spacingLg),
                CounterRow(
                  counters: [
                    CounterData(
                      value: 1500,
                      label: 'Calories',
                      suffix: ' cal',
                    ),
                    CounterData(
                      value: 75,
                      label: 'Protein',
                      suffix: 'g',
                    ),
                    CounterData(
                      value: 200,
                      label: 'Carbs',
                      suffix: 'g',
                    ),
                  ],
                ),
                SizedBox(height: AppDimensions.spacingLg),
                AnimatedPercentage(
                  percentage: 75.5,
                  size: 100,
                  strokeWidth: 10,
                  color: AppColors.success,
                  decimalPlaces: 1,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, Widget child, {Widget? action}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppDimensions.spacingLg),
        Text(
          title,
          style: const TextStyle(
            fontSize: AppDimensions.fontH6,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppDimensions.spacingMd),
        Container(
          padding: const EdgeInsets.all(AppDimensions.spacingMd),
          decoration: BoxDecoration(
            color: AppColors.cardLight,
            borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
            border: Border.all(color: AppColors.divider),
          ),
          child: child,
        ),
        if (action != null) ...[
          const SizedBox(height: AppDimensions.spacingSm),
          Center(child: action),
        ],
        const SizedBox(height: AppDimensions.spacingMd),
        const Divider(),
      ],
    );
  }
}
