# PlateMate Animation Widgets

Reusable animation widgets and micro-interactions untuk aplikasi PlateMate.

## 📦 Instalasi

Import semua animation widgets dengan single line:

```dart
import 'package:platemate/widgets/animations/animations.dart';
```

## 🎨 Available Animations

### 1. AnimatedRingChart
Animated donut/ring chart untuk menampilkan progress (kalori, makronutrien, dll).

**Features:**
- Animasi smooth dari 0 ke nilai consumed
- Customizable colors
- Center widget slot untuk text/content
- Auto-update saat value berubah

**Example:**
```dart
AnimatedRingChart(
  consumed: 1500,
  target: 2000,
  consumedColor: AppColors.primary,
  remainingColor: AppColors.divider,
  center: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text('1500', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      Text('/ 2000 cal', style: TextStyle(fontSize: 12)),
    ],
  ),
)
```

### 2. AnimatedProgressBar
Linear progress bar dengan animasi smooth.

**Features:**
- Smooth transitions saat value berubah
- Support gradient colors
- Optional label
- Vertical variant tersedia

**Example:**
```dart
AnimatedProgressBar(
  value: 0.65,
  color: AppColors.success,
  label: '65g / 100g',
  useGradient: true,
  gradientColors: [AppColors.primary, AppColors.primaryLight],
)
```

### 3. PopAnimation
Pop/bounce effect dengan haptic feedback.

**Features:**
- Scale up then return to normal saat tap
- Haptic feedback (light, medium, heavy, selection)
- Customizable scale dan duration

**Example:**
```dart
PopAnimation(
  onTap: () => print('Tapped!'),
  scale: 1.1,
  enableHaptic: true,
  child: YourButton(),
)
```

### 4. FadeSlideAnimation
Fade + slide animation untuk staggered lists.

**Features:**
- 4 arah slide (up, down, left, right)
- Customizable delay dan duration
- StaggeredListAnimation helper widget

**Example:**
```dart
// Single widget
FadeSlideAnimation(
  delay: Duration(milliseconds: 100),
  direction: SlideDirection.up,
  child: YourWidget(),
)

// Staggered list
StaggeredListAnimation(
  staggerDelay: Duration(milliseconds: 100),
  children: [
    Card(...),
    Card(...),
    Card(...),
  ],
)
```

### 5. Shimmer Loading Widgets
Complete set of shimmer loading skeletons.

**Available Widgets:**
- `ShimmerBox` - rectangular shimmer
- `ShimmerCircle` - circular shimmer untuk avatar
- `ShimmerFoodCard` - shimmer untuk food list item
- `ShimmerNutrientBar` - shimmer untuk progress bar
- `ShimmerNutritionSummary` - shimmer untuk nutrition summary
- `ShimmerList` - shimmer list wrapper

**Example:**
```dart
// Loading state
isLoading 
  ? ShimmerFoodCard()
  : FoodCard(...)

// Multiple items
ShimmerList(
  itemCount: 5,
  itemBuilder: (context, index) => ShimmerFoodCard(),
)
```

### 6. PulseAnimation
Pulsing/breathing effect untuk highlight.

**Features:**
- Continuous loop animation
- Customizable min/max scale
- PulseGlow variant untuk glow effect

**Example:**
```dart
// Scale pulse
PulseAnimation(
  minScale: 1.0,
  maxScale: 1.2,
  child: Icon(Icons.notifications, color: AppColors.error),
)

// Glow pulse
PulseGlow(
  color: AppColors.primary,
  child: YourWidget(),
)
```

### 7. CountUpAnimation
Animated number counter.

**Features:**
- Smooth counting animation
- Support prefix/suffix
- Decimal places control
- CounterRow untuk multiple counters
- AnimatedPercentage dengan circular indicator

**Example:**
```dart
// Single counter
CountUpAnimation(
  begin: 0,
  end: 1500,
  duration: Duration(seconds: 1),
  suffix: ' cal',
  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
)

// Multiple counters
CounterRow(
  counters: [
    CounterData(value: 1500, label: 'Calories', suffix: ' cal'),
    CounterData(value: 75, label: 'Protein', suffix: 'g'),
    CounterData(value: 200, label: 'Carbs', suffix: 'g'),
  ],
)

// Percentage with circular progress
AnimatedPercentage(
  percentage: 75.5,
  size: 120,
  strokeWidth: 12,
  color: AppColors.success,
)
```

## 🎯 Use Cases

### Dashboard Screen
```dart
// Ring chart untuk kalori
AnimatedRingChart(consumed: dailyCalories, target: targetCalories)

// Progress bars untuk makronutrien
AnimatedProgressBar(value: protein / targetProtein)
AnimatedProgressBar(value: carbs / targetCarbs)
AnimatedProgressBar(value: fats / targetFats)

// Count up untuk statistik
CountUpAnimation(end: dailyCalories, suffix: ' cal')
```

### Food List
```dart
// Loading state
isLoading 
  ? ShimmerList(
      itemCount: 5,
      itemBuilder: (_, __) => ShimmerFoodCard(),
    )
  : ListView.builder(...)

// Staggered animation saat muncul
StaggeredListAnimation(
  children: foods.map((food) => FoodCard(food)).toList(),
)
```

### Interactive Buttons
```dart
// Add food button dengan pop effect
PopAnimation(
  onTap: () => addFood(),
  child: FloatingActionButton(
    child: Icon(Icons.add),
  ),
)

// Active indicator
PulseAnimation(
  child: Icon(Icons.sync),
)
```

## 📝 Best Practices

1. **Performance**: Gunakan `const` constructors dimana memungkinkan
2. **Lifecycle**: Semua AnimationControllers sudah properly disposed
3. **Consistency**: Gunakan durasi default (500ms-1s) untuk consistency
4. **Accessibility**: Pertimbangkan reduced motion preferences
5. **Testing**: Test dengan real devices untuk memastikan smooth animations

## 🔧 Customization

Semua widgets sudah menggunakan:
- `AppColors` dari `lib/constants/app_colors.dart`
- `AppDimensions` dari `lib/constants/app_dimensions.dart`

Untuk custom styling, pass custom colors/dimensions sebagai parameters.

## 📱 Demo

Lihat `example_animations_demo.dart` untuk comprehensive demo semua animations.

Run demo:
```dart
Navigator.push(
  context,
  MaterialPageRoute(builder: (_) => AnimationsDemoScreen()),
)
```

## ⚡ Performance Tips

1. Avoid creating new AnimationControllers dalam build method
2. Reuse animation widgets with different values instead of recreating
3. Use `const` constructors untuk child widgets yang tidak berubah
4. Consider using `RepaintBoundary` untuk complex animations
5. Profile dengan Flutter DevTools untuk identify bottlenecks

## 🐛 Troubleshooting

**Animation tidak smooth?**
- Check device performance
- Reduce animation complexity
- Use `shouldRepaint` optimization di CustomPainter

**AnimationController error?**
- Pastikan widget properly disposed
- Check lifecycle methods (initState, dispose, didUpdateWidget)

**Shimmer tidak muncul?**
- Verify shimmer package sudah installed
- Check container memiliki proper dimensions (width/height)

## 📚 References

- [Flutter Animations Documentation](https://docs.flutter.dev/development/ui/animations)
- [Material Design Motion](https://material.io/design/motion)
- [Flutter Performance Best Practices](https://docs.flutter.dev/perf/best-practices)
