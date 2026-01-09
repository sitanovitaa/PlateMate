# Navigation Example for Food Detail Screen

## How to Navigate to Food Detail Screen

The Food Detail Screen expects a `Food` object to be passed via the `extra` parameter in GoRouter.

### Example Usage:

```dart
import 'package:go_router/go_router.dart';
import '../../models/food_model.dart';
import '../../router/route_names.dart';

// Example Food object
final food = Food(
  id: '123',
  name: 'Nasi Goreng',
  calories: 450,
  protein: 12.5,
  carbs: 65.0,
  fat: 15.0,
  servingSize: '1 porsi',
  imageUrl: 'https://example.com/nasigoreng.jpg',
);

// Navigate to food detail screen
context.push(
  '${RouteNames.foodDetail}/${food.id}',
  extra: food,
);
```

### Example in a List Item:

```dart
ListTile(
  title: Text(food.name),
  subtitle: Text('${food.calories} kkal'),
  onTap: () {
    context.push(
      '${RouteNames.foodDetail}/${food.id}',
      extra: food,
    );
  },
)
```

### Important Notes:

1. The `Food` object MUST be passed via the `extra` parameter
2. The route path still requires the food ID in the URL: `${RouteNames.foodDetail}/${food.id}`
3. If no Food object is passed, the screen will show an error
4. The Hero animation tag is automatically set to `'food_${food.id}'` - make sure the source widget uses the same tag

### Hero Animation Setup:

In your food list item, wrap the image with Hero:

```dart
Hero(
  tag: 'food_${food.id}',
  child: Image.network(
    food.imageUrl ?? '',
    width: 80,
    height: 80,
    fit: BoxFit.cover,
  ),
)
```
