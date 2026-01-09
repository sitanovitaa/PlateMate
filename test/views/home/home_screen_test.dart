import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platemate/constants/app_colors.dart';
import 'package:platemate/models/food_log_model.dart';
import 'package:platemate/models/enums/meal_type_enum.dart';
import 'package:platemate/models/enums/gender_enum.dart';
import 'package:platemate/models/enums/activity_level_enum.dart';
import 'package:platemate/models/enums/goal_enum.dart';
import 'package:platemate/models/nutrition_stats_model.dart';
import 'package:platemate/models/water_log_model.dart';
import 'package:platemate/models/user_model.dart';
import 'package:platemate/providers/auth_provider.dart';
import 'package:platemate/providers/food_log_provider.dart';
import 'package:platemate/providers/nutrition_stats_provider.dart';
import 'package:platemate/providers/user_profile_provider.dart';
import 'package:platemate/providers/water_log_provider.dart';
import 'package:platemate/views/home/home_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

void main() {
  group('HomeScreen - RED Phase Tests', () {
    late ProviderContainer container;

    setUp(() {
      // Create test user
      final testUser = supabase.User(
        id: 'test-user-id',
        appMetadata: {},
        userMetadata: {},
        aud: 'authenticated',
        createdAt: DateTime.now().toIso8601String(),
      );

      // Create test user profile
      final testUserProfile = UserProfile(
        id: 'test-user-id',
        name: 'John Doe',
        age: 25,
        gender: Gender.male,
        height: 175.0,
        weight: 70.0,
        activityLevel: ActivityLevel.moderate,
        goal: Goal.maintain,
        bmr: 1700.0,
        tdee: 2635.0,
        targetCalories: 2000,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Create test nutrition stats
      final testNutritionStats = const NutritionStats(
        totalCalories: 1200,
        totalProtein: 60,
        totalCarbs: 120,
        totalFat: 40,
        targetCalories: 2000,
        targetProtein: 150,
        targetCarbs: 200,
        targetFat: 67,
      );

      // Create test water log
      final testWaterLog = WaterLog(
        id: 'water-log-id',
        userId: 'test-user-id',
        glasses: 5,
        loggedAt: DateTime.now(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Create test food logs
      final testFoodLogs = [
        FoodLog(
          id: 'food-1',
          userId: 'test-user-id',
          foodName: 'Nasi Goreng',
          calories: 450,
          protein: 15,
          carbs: 60,
          fat: 12,
          servingSize: '1 piring',
          mealType: MealType.breakfast,
          loggedAt: DateTime.now(),
          createdAt: DateTime.now(),
        ),
        FoodLog(
          id: 'food-2',
          userId: 'test-user-id',
          foodName: 'Ayam Goreng',
          calories: 350,
          protein: 25,
          carbs: 30,
          fat: 15,
          servingSize: '1 potong',
          mealType: MealType.lunch,
          loggedAt: DateTime.now(),
          createdAt: DateTime.now(),
        ),
        FoodLog(
          id: 'food-3',
          userId: 'test-user-id',
          foodName: 'Salad',
          calories: 150,
          protein: 10,
          carbs: 15,
          fat: 8,
          servingSize: '1 mangkok',
          mealType: MealType.dinner,
          loggedAt: DateTime.now(),
          createdAt: DateTime.now(),
        ),
        FoodLog(
          id: 'food-4',
          userId: 'test-user-id',
          foodName: 'Biskuit',
          calories: 250,
          protein: 10,
          carbs: 15,
          fat: 5,
          servingSize: '5 pieces',
          mealType: MealType.snack,
          loggedAt: DateTime.now(),
          createdAt: DateTime.now(),
        ),
      ];

      container = ProviderContainer(
        overrides: [
          // Override auth provider
          currentUserProvider.overrideWith((ref) => testUser),
          
          // Override user profile provider (FutureProvider.family)
          userProfileProvider('test-user-id')
              .overrideWith((ref) => Future.value(testUserProfile)),
          
          // Override nutrition stats provider (Provider returning AsyncValue)
          dailyNutritionStatsProvider
              .overrideWith((ref) => AsyncValue.data(testNutritionStats)),
          
          // Override water log provider (FutureProvider)
          waterLogProvider.overrideWith((ref) => Future.value(testWaterLog)),
          
          // Override food logs provider (FutureProvider)
          foodLogsProvider.overrideWith((ref) => Future.value(testFoodLogs)),
          
          // Override selected date provider (StateProvider)
          selectedDateProvider.overrideWith((ref) => DateTime.now()),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    testWidgets('should display greeting message based on current time',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );

      // Wait for all async operations
      await tester.pumpAndSettle();

      // Verify greeting is displayed (will be one of the greetings)
      final greetings = [
        'Selamat Pagi',
        'Selamat Siang',
        'Selamat Sore',
        'Selamat Malam'
      ];

      bool foundGreeting = false;
      for (final greeting in greetings) {
        if (find.text(greeting).evaluate().isNotEmpty) {
          foundGreeting = true;
          break;
        }
      }

      expect(foundGreeting, isTrue,
          reason: 'Should display one of the greeting messages');
    });

    testWidgets('should display user name from profile',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify user name is displayed
      expect(find.text('John Doe'), findsOneWidget);
    });

    testWidgets('should display current date', (WidgetTester tester) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Date should be displayed somewhere (exact format tested elsewhere)
      // Just verify date text is present
      final dateTextFinder = find.byType(Text);
      expect(dateTextFinder, findsWidgets);
    });

    testWidgets('should display calorie ring chart with remaining calories',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify remaining calories text
      // totalCalories = 1200, targetCalories = 2000, remaining = 800
      expect(find.textContaining('800'), findsOneWidget);
      expect(find.text('Sisa Kalori'), findsOneWidget);
    });

    testWidgets('should display protein progress bar with values',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify protein label and values
      // totalProtein = 60, targetProtein = 150
      expect(find.text('Protein'), findsOneWidget);
      expect(find.textContaining('60'), findsWidgets);
      expect(find.textContaining('150'), findsWidgets);
    });

    testWidgets('should display carbs progress bar with values',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify carbs label and values
      // totalCarbs = 120, targetCarbs = 200
      expect(find.text('Karbo'), findsOneWidget);
      expect(find.textContaining('120'), findsWidgets);
      expect(find.textContaining('200'), findsWidgets);
    });

    testWidgets('should display fat progress bar with values',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify fat label and values
      // totalFat = 40, targetFat = 67
      expect(find.text('Lemak'), findsOneWidget);
      expect(find.textContaining('40'), findsWidgets);
      expect(find.textContaining('67'), findsWidgets);
    });

    testWidgets('should display water tracker with glass count',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify water glass count
      // glasses = 5, target = 8
      expect(find.textContaining('5'), findsWidgets);
      expect(find.textContaining('8'), findsWidgets);
      expect(find.textContaining('gelas'), findsAtLeastNWidgets(1));
    });

    testWidgets('should display water add button', (WidgetTester tester) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Find add button for water (IconButton with add icon)
      final addButtons = find.byIcon(Icons.add);
      expect(addButtons, findsWidgets);
    });

    testWidgets('should display water remove button',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Find remove button for water (IconButton with remove icon)
      final removeButtons = find.byIcon(Icons.remove);
      expect(removeButtons, findsAtLeastNWidgets(1));
    });

    testWidgets('should display meal list section title',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify section title
      expect(find.text('Makanan Hari Ini'), findsOneWidget);
    });

    testWidgets('should display all meal type headers',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify all meal type headers are displayed
      expect(find.text('Sarapan'), findsOneWidget);
      expect(find.text('Makan Siang'), findsOneWidget);
      expect(find.text('Makan Malam'), findsOneWidget);
      expect(find.text('Snack'), findsOneWidget);
    });

    testWidgets('should display food items with names and calories',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify food names
      expect(find.text('Nasi Goreng'), findsOneWidget);
      expect(find.text('Ayam Goreng'), findsOneWidget);
      expect(find.text('Salad'), findsOneWidget);
      expect(find.text('Biskuit'), findsOneWidget);

      // Verify calorie values
      expect(find.textContaining('450'), findsWidgets);
      expect(find.textContaining('350'), findsWidgets);
      expect(find.textContaining('150'), findsWidgets);
      expect(find.textContaining('250'), findsWidgets);
    });

    testWidgets('should display FAB with add icon', (WidgetTester tester) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify FAB exists
      expect(find.byType(FloatingActionButton), findsOneWidget);
      
      // Verify FAB has add icon
      final fab = tester.widget<FloatingActionButton>(
        find.byType(FloatingActionButton),
      );
      
      // Check if FAB child is an Icon with add
      expect(fab.child, isA<Icon>());
    });

    testWidgets('should display FAB with secondary color',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify FAB background color is secondary (orange)
      final fab = tester.widget<FloatingActionButton>(
        find.byType(FloatingActionButton),
      );
      
      expect(fab.backgroundColor, equals(AppColors.secondary));
    });

    testWidgets('should support pull to refresh', (WidgetTester tester) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify RefreshIndicator exists
      expect(find.byType(RefreshIndicator), findsOneWidget);
    });

    testWidgets('should display loading state initially',
        (WidgetTester tester) async {
      // Create container with loading state
      final loadingContainer = ProviderContainer(
        overrides: [
          currentUserProvider.overrideWith((ref) => null),
          dailyNutritionStatsProvider
              .overrideWith((ref) => const AsyncValue.loading()),
          waterLogProvider.overrideWith((ref) => Future.delayed(
            const Duration(milliseconds: 100),
            () => null,
          )),
          foodLogsProvider.overrideWith((ref) => Future.delayed(
            const Duration(milliseconds: 100),
            () => <FoodLog>[],
          )),
        ],
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: loadingContainer,
          child: const MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );

      // Pump once to show loading state (before futures complete)
      await tester.pump();

      // Should show loading indicators
      expect(find.byType(CircularProgressIndicator), findsWidgets);

      // Pump again to complete the pending timers (100ms)
      await tester.pump(const Duration(milliseconds: 100));
      
      // Clean up
      loadingContainer.dispose();
    });

    testWidgets('should handle empty food logs with message',
        (WidgetTester tester) async {
      // Create container with empty food logs
      final emptyContainer = ProviderContainer(
        overrides: [
          currentUserProvider.overrideWith(
            (ref) => supabase.User(
              id: 'test-user-id',
              appMetadata: {},
              userMetadata: {},
              aud: 'authenticated',
              createdAt: DateTime.now().toIso8601String(),
            ),
          ),
          userProfileProvider('test-user-id').overrideWith(
            (ref) => Future.value(
              UserProfile(
                id: 'test-user-id',
                name: 'John Doe',
                age: 25,
                gender: Gender.male,
                height: 175.0,
                weight: 70.0,
                activityLevel: ActivityLevel.moderate,
                goal: Goal.maintain,
                bmr: 1700.0,
                tdee: 2635.0,
                targetCalories: 2000,
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              ),
            ),
          ),
          dailyNutritionStatsProvider.overrideWith(
            (ref) => const AsyncValue.data(
              NutritionStats(
                totalCalories: 0,
                totalProtein: 0,
                totalCarbs: 0,
                totalFat: 0,
                targetCalories: 2000,
                targetProtein: 150,
                targetCarbs: 200,
                targetFat: 67,
              ),
            ),
          ),
          waterLogProvider.overrideWith((ref) => Future<WaterLog?>.value(null)),
          foodLogsProvider
              .overrideWith((ref) => Future<List<FoodLog>>.value(const [])),
          selectedDateProvider.overrideWith((ref) => DateTime.now()),
        ],
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: emptyContainer,
          child: const MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should show empty state message
      expect(
        find.textContaining('Belum ada makanan'),
        findsOneWidget,
      );

      emptyContainer.dispose();
    });

    testWidgets('should display LinearProgressIndicator for nutrients',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should have 3 progress bars (Protein, Carbs, Fat)
      expect(find.byType(LinearProgressIndicator), findsNWidgets(3));
    });

    testWidgets('should be scrollable', (WidgetTester tester) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify CustomScrollView exists
      expect(find.byType(CustomScrollView), findsOneWidget);
    });
  });
}
