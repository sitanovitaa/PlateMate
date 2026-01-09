import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:platemate/l10n/app_localizations.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_dimensions.dart';
import '../../router/route_names.dart';
import '../home/home_screen.dart';
import '../history/history_screen.dart';
import '../premium/premium_screen.dart';
import '../profile/profile_screen.dart';

/// MainScaffold with BottomAppBar and FloatingActionButton
/// 
/// Provides the main navigation structure for PlateMate with:
/// - Home (Dashboard) - left icon
/// - Report - left icon
/// - Premium - right icon
/// - Profile - right icon
/// - Add Food (FAB) - center floating button
class MainScaffold extends ConsumerStatefulWidget {
  const MainScaffold({super.key});

  @override
  ConsumerState<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends ConsumerState<MainScaffold> {
  int _currentIndex = 0;

  AppLocalizations get _l10n => AppLocalizations.of(context)!;

  // Define the screens for each tab
  final List<Widget> _screens = const [
    HomeScreen(),
    HistoryScreen(),
    PremiumScreen(),
    ProfileScreen(),
  ];

  /// Handle tab selection
  void _onTabSelected(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  /// Handle FAB tap - navigate to Add Food screen
  void _onAddFoodTap() {
    // Navigate to Add Food screen using GoRouter
    context.push(RouteNames.addFood);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // AppBar is removed since HomeScreen and ProfileScreen have their own app bars
      // If screens don't have app bars, uncomment below:
      // appBar: AppBar(
      //   title: Text(_titles[_currentIndex]),
      // ),
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      
      // FloatingActionButton positioned at center-docked
      floatingActionButton: FloatingActionButton(
        onPressed: _onAddFoodTap,
        backgroundColor: AppColors.secondary,
        elevation: AppDimensions.cardElevation,
        child: const Icon(
          Icons.add,
          color: AppColors.textWhite,
          size: AppDimensions.iconLg,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      
      // BottomAppBar with notch for FAB
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: AppDimensions.spacingSm,
        elevation: AppDimensions.cardElevation,
        color: AppColors.surfaceLight,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              // Home Tab (left side)
              Expanded(
                child: InkWell(
                  onTap: () => _onTabSelected(0),
                  borderRadius: AppDimensions.borderRadiusLg,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _currentIndex == 0 ? Icons.home : Icons.home_outlined,
                        color: _currentIndex == 0
                            ? AppColors.primary
                            : AppColors.textSecondary,
                        size: AppDimensions.iconMd,
                      ),
                      const SizedBox(height: AppDimensions.spacingXs),
                      Text(
                        _l10n.navHome,
                        style: TextStyle(
                          fontSize: AppDimensions.fontCaption,
                          color: _currentIndex == 0
                              ? AppColors.primary
                              : AppColors.textSecondary,
                          fontWeight: _currentIndex == 0
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Report Tab (center-left)
              Expanded(
                child: InkWell(
                  onTap: () => _onTabSelected(1),
                  borderRadius: AppDimensions.borderRadiusLg,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _currentIndex == 1
                            ? Icons.bar_chart
                            : Icons.bar_chart_outlined,
                        color: _currentIndex == 1
                            ? AppColors.primary
                            : AppColors.textSecondary,
                        size: AppDimensions.iconMd,
                      ),
                      const SizedBox(height: AppDimensions.spacingXs),
                      Text(
                        _l10n.navHistory,
                        style: TextStyle(
                          fontSize: AppDimensions.fontCaption,
                          color: _currentIndex == 1
                              ? AppColors.primary
                              : AppColors.textSecondary,
                          fontWeight: _currentIndex == 1
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Spacer for FAB in center
              const SizedBox(width: AppDimensions.spacingXl * 2),

              // Premium Tab (center-right)
              Expanded(
                child: InkWell(
                  onTap: () => _onTabSelected(2),
                  borderRadius: AppDimensions.borderRadiusLg,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _currentIndex == 2 ? Icons.star : Icons.star_border,
                        color: _currentIndex == 2
                            ? AppColors.primary
                            : AppColors.textSecondary,
                        size: AppDimensions.iconMd,
                      ),
                      const SizedBox(height: AppDimensions.spacingXs),
                      Text(
                        _l10n.navPremium,
                        style: TextStyle(
                          fontSize: AppDimensions.fontCaption,
                          color: _currentIndex == 2
                              ? AppColors.primary
                              : AppColors.textSecondary,
                          fontWeight: _currentIndex == 2
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Profile Tab (right side)
              Expanded(
                child: InkWell(
                  onTap: () => _onTabSelected(3),
                  borderRadius: AppDimensions.borderRadiusLg,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _currentIndex == 3 ? Icons.person : Icons.person_outline,
                        color: _currentIndex == 3
                            ? AppColors.primary
                            : AppColors.textSecondary,
                        size: AppDimensions.iconMd,
                      ),
                      const SizedBox(height: AppDimensions.spacingXs),
                      Text(
                        _l10n.navProfile,
                        style: TextStyle(
                          fontSize: AppDimensions.fontCaption,
                          color: _currentIndex == 3
                              ? AppColors.primary
                              : AppColors.textSecondary,
                          fontWeight: _currentIndex == 3
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
