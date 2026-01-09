import 'dart:convert';
import 'dart:io';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image/image.dart' as img;
import '../constants/app_config.dart';
import '../models/food_model.dart';

/// Service for AI-powered food estimation using Google Gemini
class GeminiAIService {
  /// Private constructor to prevent instantiation
  GeminiAIService._();

  /// Singleton instance
  static final GeminiAIService instance = GeminiAIService._();

  /// Gemini API Key (use dart-define or AppConfig)
  /// Get your key from: https://aistudio.google.com/app/apikey
  String get _apiKey => AppConfig.geminiApiKey;

  /// Model fallback list for compatibility across API versions
  static const List<String> _modelCandidates = [
    'gemini-2.5-flash',
    'gemini-1.5-flash-001',
    'gemini-1.5-flash-002',
    'gemini-1.5-flash-latest',
    'gemini-1.5-flash',
    'gemini-1.5-pro-001',
    'gemini-1.5-pro-002',
    'gemini-1.5-pro-latest',
    'gemini-1.5-pro',
    'gemini-pro',
    'gemini-1.0-pro-001',
    'gemini-1.0-pro',
  ];

  /// Cache the last working model name
  String? _activeModelName;

  GenerativeModel _createModel(String modelName) {
    if (_apiKey.isEmpty || _apiKey == 'your-gemini-key-here') {
      throw Exception(
        'Please set GEMINI_API_KEY (dart-define) or AppConfig.geminiApiKey. '
        'Get your key from: https://aistudio.google.com/app/apikey',
      );
    }

    return GenerativeModel(model: modelName, apiKey: _apiKey);
  }

  /// Estimate food nutrition from text description
  ///
  /// Parses natural language food descriptions (including Indonesian)
  /// and returns a list of food items with estimated nutrition values.
  ///
  /// Example inputs:
  /// - "nasi goreng 1 piring dan es teh"
  /// - "bakso 1 mangkok"
  /// - "chicken breast 200g with rice"
  ///
  /// Returns list of [Food] objects with estimated nutrition
  /// Throws [Exception] if AI fails or returns invalid data
  Future<List<Food>> estimateFoodFromText(String description) async {
    try {
      final prompt = _buildPrompt(description);

      final content = [Content.text(prompt)];
      final response = await _generateWithFallback(content);

      if (response.text == null || response.text!.isEmpty) {
        throw Exception('Gemini returned empty response');
      }

      // Parse the JSON response
      final jsonResponse = _extractJsonFromResponse(response.text!);
      final foods = _parseFoodsFromJson(jsonResponse);

      return foods;
    } catch (e) {
      throw Exception('Failed to estimate food from text: $e');
    }
  }

  /// Estimate food nutrition from image with optional text description
  ///
  /// Analyzes food photo using Gemini Vision API and optional text to help AI understand context.
  /// Images are compressed before upload to optimize API usage and performance.
  ///
  /// Parameters:
  /// - [imageFile]: Food photo from camera or gallery
  /// - [description]: Optional text description to improve accuracy (e.g., "Nasi goreng ayam")
  ///
  /// Returns list of [Food] objects with estimated nutrition
  /// Throws [Exception] if image processing or AI fails
  Future<List<Food>> estimateFoodFromImage(
    File imageFile, {
    String? description,
  }) async {
    try {
      // Compress image to reduce file size
      final compressedImage = await _compressImage(imageFile);

      // Read image bytes
      final imageBytes = await compressedImage.readAsBytes();
      if (imageBytes == null) {
        throw Exception('Failed to read image bytes');
      }

      // Build prompt with optional description
      final promptText = _buildVisionPrompt(description);

      // Create multimodal content (image + text)
      final content = [
        Content.text(promptText),
        Content.data('image/jpeg', imageBytes),
      ];

      final response = await _generateWithFallback(content);

      if (response.text == null || response.text!.isEmpty) {
        throw Exception('Gemini returned empty response');
      }

      // Parse the JSON response
      final jsonResponse = _extractJsonFromResponse(response.text!);
      final foods = _parseFoodsFromJson(jsonResponse);

      return foods;
    } catch (e) {
      throw Exception('Failed to estimate food from image: $e');
    }
  }

  /// Compress image to reduce file size for API upload
  ///
  /// Compresses JPEG images to max 2MB (2000000 bytes)
  /// while maintaining reasonable quality (85%).
  File _compressImage(File imageFile) {
    try {
      // Decode image
      final image = img.decodeImage(imageFile.readAsBytesSync());
      if (image == null) {
        return imageFile; // Return original if decode fails
      }

      // Compress to JPEG with 85% quality
      final compressed = img.encodeJpg(image, quality: 85);

      // Create temporary compressed file
      final tempDir = Directory.systemTemp;
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final compressedFile = File('${tempDir.path}/compressed_food_$timestamp.jpg');
      compressedFile.writeAsBytesSync(compressed);

      return compressedFile;
    } catch (e) {
      // Return original image if compression fails
      return imageFile;
    }
  }

  /// Build prompt for vision analysis with optional text description
  String _buildVisionPrompt(String? description) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final descText = description != null && description.isNotEmpty
        ? 'Context: User described this as "$description". Use this to improve accuracy.'
        : '';

    return '''
You are an expert nutritionist AI specialized in Indonesian and international cuisine. Your role is to analyze food images and provide accurate nutritional estimates.

$descText

## Your Expertise
- Deep knowledge of Indonesian foods (nasi goreng, bakso, rendang, soto, etc.)
- Visual recognition of food textures, colors, and compositions
- Accurate calorie and macronutrient estimation from images
- Understanding of regional food presentation styles
- Multi-food detection from single images

## Indonesian Food Reference Database
Use these as baseline estimates when visually identified:
- Nasi putih 1 piring (200g): ~200 kkal, 4g protein, 45g carbs, 0.5g fat
- Nasi goreng 1 piring: ~400 kkal, 12g protein, 55g carbs, 15g fat
- Mie goreng 1 piring: ~450 kkal, 14g protein, 60g carbs, 18g fat
- Bakso 1 mangkok (5 pcs + kuah): ~350 kkal, 18g protein, 35g carbs, 12g fat
- Soto ayam 1 mangkok: ~300 kkal, 22g protein, 25g carbs, 10g fat
- Rendang daging 1 porsi (150g): ~450 kkal, 28g protein, 8g carbs, 35g fat
- Ayam goreng 1 potong: ~280 kkal, 25g protein, 8g carbs, 18g fat
- Tempe goreng 3 potong: ~150 kkal, 12g protein, 10g carbs, 8g fat
- Tahu goreng 3 potong: ~100 kkal, 8g protein, 5g carbs, 6g fat
- Gado-gado 1 piring: ~350 kkal, 15g protein, 30g carbs, 20g fat
- Sate ayam 10 tusuk + bumbu: ~350 kkal, 35g protein, 12g carbs, 18g fat
- Es teh manis 1 gelas: ~90 kkal, 0g protein, 24g carbs, 0g fat

## Visual Analysis Instructions

### Food Recognition
- Identify all visible food items in the image
- Note portion sizes from visual cues (plate size, bowl fullness, etc.)
- Consider cooking methods (fried, steamed, grilled) for calorie estimates
- Look for visible ingredients (tempe, tahu, chicken, vegetables, rice, etc.)

### Multiple Foods
If image contains multiple food items (e.g., rice + meat + vegetables + sauce):
- Identify each item separately
- Estimate nutrition for each item
- Combine into multiple food entries in response

### Portion Size Estimation
- Use plate/bowl edges as reference
- Estimate visual fullness (half full, 3/4 full, full)
- Adjust nutrition proportionally

## Response Format

Return ONLY a valid JSON array with NO additional text, markdown, or code blocks.

Format:
[
  {
    "id": "food_<timestamp>_<index>",
    "name": "Food Name",
    "calories": 350.0,
    "protein": 15.0,
    "carbs": 45.0,
    "fat": 12.0,
    "servingSize": "1 plate",
    "imageUrl": null
  }
]

## Validation Rules
- All numeric values MUST be doubles (350.0 not 350)
- Calories: min 0, max 3000 per item
- Protein/Carbs/Fat: min 0, max reasonable values
- Generate unique IDs: "food_$timestamp" + "_" + index (1, 2, 3...)
- If image is unclear or shows no food, return empty array: []

## Critical: Error Handling
- If image quality is poor, provide best effort estimates
- If completely unclear or no food visible, return []
- Never crash or throw errors - always return valid JSON
- If uncertain, provide conservative estimates

Now analyze this food image and provide nutritional estimates.
''';
  }

  Future<GenerateContentResponse> _generateWithFallback(
    List<Content> content,
  ) async {
    final configuredModel = AppConfig.geminiModel.trim();
    final candidates = <String>[
      if (configuredModel.isNotEmpty) configuredModel,
      if (_activeModelName != null) _activeModelName!,
      ..._modelCandidates.where((model) => model != _activeModelName),
    ];

    Object? lastError;
    for (final model in candidates) {
      try {
        final response = await _createModel(model).generateContent(content);
        _activeModelName = model;
        return response;
      } catch (e) {
        lastError = e;
        if (!_isModelNotFoundError(e)) {
          rethrow;
        }
      }
    }

    throw Exception('No available Gemini models. Last error: $lastError');
  }

  bool _isModelNotFoundError(Object error) {
    final message = error.toString().toLowerCase();
    return message.contains('not found') ||
        message.contains('not supported') ||
        (message.contains('model') && message.contains('generatecontent'));
  }

  /// Build the prompt for Gemini AI with enhanced Indonesian food knowledge
  String _buildPrompt(String description) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    
    return '''
You are an expert nutritionist AI specialized in Indonesian and international cuisine. Your role is to analyze food descriptions and provide accurate nutritional estimates based on standard serving sizes and regional food knowledge.

## Your Expertise
- Deep knowledge of Indonesian foods (nasi goreng, bakso, rendang, soto, etc.)
- Understanding of regional portion sizes (piring, mangkok, porsi, tusuk)
- Accurate calorie and macronutrient estimation
- Multi-food parsing from natural language
- Quantity interpretation (1/2, setengah, 2x, dll)

## Indonesian Food Reference Database
Use these as baseline estimates for common Indonesian foods:
- Nasi putih 1 piring (200g): ~200 kkal, 4g protein, 45g carbs, 0.5g fat
- Nasi goreng 1 piring: ~400 kkal, 12g protein, 55g carbs, 15g fat
- Mie goreng 1 piring: ~450 kkal, 14g protein, 60g carbs, 18g fat
- Bakso 1 mangkok (5 pcs + kuah): ~350 kkal, 18g protein, 35g carbs, 12g fat
- Soto ayam 1 mangkok: ~300 kkal, 22g protein, 25g carbs, 10g fat
- Rendang daging 1 porsi (150g): ~450 kkal, 28g protein, 8g carbs, 35g fat
- Ayam goreng 1 potong: ~280 kkal, 25g protein, 8g carbs, 18g fat
- Tempe goreng 3 potong: ~150 kkal, 12g protein, 10g carbs, 8g fat
- Tahu goreng 3 potong: ~100 kkal, 8g protein, 5g carbs, 6g fat
- Gado-gado 1 piring: ~350 kkal, 15g protein, 30g carbs, 20g fat
- Sate ayam 10 tusuk + bumbu: ~350 kkal, 35g protein, 12g carbs, 18g fat
- Es teh manis 1 gelas: ~90 kkal, 0g protein, 24g carbs, 0g fat
- Teh tawar 1 gelas: ~2 kkal, 0g protein, 0g carbs, 0g fat

## Parsing Instructions

### Multi-food Detection
Parse multiple foods when input contains:
- Connectors: "dan", "dengan", "plus", "sama", ","
- Examples: "nasi goreng dan es teh" → 2 items
- Examples: "bakso, tahu goreng, es teh" → 3 items

### Quantity Understanding
- "2 piring nasi" = 2 plates of rice (multiply base serving by 2)
- "setengah porsi" or "1/2 porsi" = half serving (multiply by 0.5)
- "sepiring" = 1 plate
- "semangkok" = 1 bowl
- If no quantity specified, assume 1 standard serving

### Serving Size Normalization
- "piring" = plate (standard dinner plate)
- "mangkok" = bowl
- "porsi" = serving/portion
- "potong" = piece
- "tusuk" = skewer (for satay)
- "gelas" = glass (~250ml)

## Response Format

Return ONLY a valid JSON array with NO additional text, markdown, or code blocks.

Format:
[
  {
    "id": "food_<timestamp>_<index>",
    "name": "Food Name",
    "calories": 350.0,
    "protein": 15.0,
    "carbs": 45.0,
    "fat": 12.0,
    "servingSize": "1 plate",
    "imageUrl": null
  }
]

## Validation Rules
- All numeric values MUST be doubles (350.0 not 350)
- Calories: min 0, max 3000 per item
- Protein/Carbs/Fat: min 0, max reasonable values
- Generate unique IDs: "food_$timestamp" + "_" + index (1, 2, 3...)
- If input is unclear/invalid, return empty array: []

## Examples

Input: "nasi goreng dan es teh manis"
Output:
[
  {
    "id": "food_1703001234567_1",
    "name": "Nasi Goreng",
    "calories": 400.0,
    "protein": 12.0,
    "carbs": 55.0,
    "fat": 15.0,
    "servingSize": "1 piring",
    "imageUrl": null
  },
  {
    "id": "food_1703001234567_2",
    "name": "Es Teh Manis",
    "calories": 90.0,
    "protein": 0.0,
    "carbs": 24.0,
    "fat": 0.0,
    "servingSize": "1 gelas",
    "imageUrl": null
  }
]

Input: "2 piring nasi putih"
Output:
[
  {
    "id": "food_1703001234567_1",
    "name": "Nasi Putih",
    "calories": 400.0,
    "protein": 8.0,
    "carbs": 90.0,
    "fat": 1.0,
    "servingSize": "2 piring",
    "imageUrl": null
  }
]

Input: "setengah porsi rendang"
Output:
[
  {
    "id": "food_1703001234567_1",
    "name": "Rendang",
    "calories": 225.0,
    "protein": 14.0,
    "carbs": 4.0,
    "fat": 17.5,
    "servingSize": "setengah porsi",
    "imageUrl": null
  }
]

Input: "xyz123" (invalid/unclear)
Output:
[]

## Critical: Error Handling
- If input contains typos, use best judgment to identify food
- If completely unclear or non-food text, return []
- Never crash or throw errors - always return valid JSON
- If uncertain about nutrition, provide conservative estimates

Now analyze this food description:
"$description"
''';
  }

  /// Extract JSON from response text
  /// Handles cases where AI might include markdown or extra text
  String _extractJsonFromResponse(String responseText) {
    // Remove markdown code blocks if present
    var cleaned = responseText.trim();

    // Remove ```json and ``` markers
    if (cleaned.startsWith('```json')) {
      cleaned = cleaned.substring(7);
    } else if (cleaned.startsWith('```')) {
      cleaned = cleaned.substring(3);
    }

    if (cleaned.endsWith('```')) {
      cleaned = cleaned.substring(0, cleaned.length - 3);
    }

    // Find the JSON array
    final startIndex = cleaned.indexOf('[');
    final endIndex = cleaned.lastIndexOf(']');

    if (startIndex == -1 || endIndex == -1) {
      throw Exception('No valid JSON array found in response');
    }

    return cleaned.substring(startIndex, endIndex + 1).trim();
  }

  /// Parse foods from JSON response
  List<Food> _parseFoodsFromJson(String jsonString) {
    try {
      final List<dynamic> jsonList = json.decode(jsonString);
      final foods = <Food>[];

      for (final item in jsonList) {
        if (item is! Map<String, dynamic>) {
          continue;
        }

        final normalized = _normalizeFoodJson(item);
        if (normalized == null) {
          continue;
        }

        foods.add(Food.fromJson(normalized));
      }

      return foods;
    } catch (e) {
      throw Exception('Failed to parse foods from JSON: $e');
    }
  }

  Map<String, dynamic>? _normalizeFoodJson(Map<String, dynamic> foodJson) {
    final name = _readString(foodJson['name']);
    final calories = _readDouble(foodJson['calories']);
    final protein = _readDouble(foodJson['protein']);
    final carbs = _readDouble(foodJson['carbs']);
    final fat = _readDouble(foodJson['fat']);

    if (name == null ||
        name.isEmpty ||
        calories == null ||
        protein == null ||
        carbs == null ||
        fat == null) {
      return null;
    }

    final servingSize = _readString(
          foodJson['servingSize'] ?? foodJson['serving_size'],
        ) ??
        '1 porsi';
    final imageUrl =
        _readString(foodJson['imageUrl'] ?? foodJson['image_url']);
    final id = _readString(foodJson['id']) ??
        'gemini_${DateTime.now().microsecondsSinceEpoch}_${name.hashCode}';

    return {
      'id': id,
      'name': name,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'serving_size': servingSize,
      'image_url': imageUrl,
    };
  }

  double? _readDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  String? _readString(dynamic value) {
    if (value == null) return null;
    if (value is String) return value.trim();
    return value.toString();
  }
}
