import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/food_model.dart';

// ===== Custom Exceptions =====

/// Exception thrown when API key is invalid or missing
class ApiKeyException implements Exception {
  final String message;
  ApiKeyException(this.message);

  @override
  String toString() => 'ApiKeyException: $message';
}

/// Exception thrown when rate limit is exceeded
class RateLimitException implements Exception {
  final String message;
  final Duration retryAfter;

  RateLimitException(this.message, this.retryAfter);

  @override
  String toString() =>
      'RateLimitException: $message (Coba lagi setelah ${retryAfter.inSeconds} detik)';
}

/// Exception thrown for network-related errors
class NetworkException implements Exception {
  final String message;
  final int? statusCode;

  NetworkException(this.message, [this.statusCode]);

  @override
  String toString() {
    if (statusCode != null) {
      return 'NetworkException: $message (Status: $statusCode)';
    }
    return 'NetworkException: $message';
  }
}

// ===== Cache Entry Classes =====

/// Cache entry for storing data with expiration time
class _CacheEntry<T> {
  final T data;
  final DateTime expiry;

  _CacheEntry(this.data, this.expiry);

  bool get isExpired => DateTime.now().isAfter(expiry);
}

/// Simple LRU cache implementation
class _LRUCache<K, V> {
  final int maxSize;
  final Map<K, _CacheEntry<V>> _cache = {};
  final List<K> _accessOrder = [];

  _LRUCache(this.maxSize);

  V? get(K key) {
    final entry = _cache[key];
    if (entry == null) return null;

    if (entry.isExpired) {
      remove(key);
      return null;
    }

    // Update access order (move to end = most recently used)
    _accessOrder.remove(key);
    _accessOrder.add(key);

    return entry.data;
  }

  void put(K key, V value, Duration ttl) {
    // Remove if already exists
    if (_cache.containsKey(key)) {
      _accessOrder.remove(key);
    }

    // Evict oldest entry if cache is full
    if (_cache.length >= maxSize && !_cache.containsKey(key)) {
      final oldestKey = _accessOrder.first;
      _cache.remove(oldestKey);
      _accessOrder.removeAt(0);
    }

    final expiry = DateTime.now().add(ttl);
    _cache[key] = _CacheEntry(value, expiry);
    _accessOrder.add(key);
  }

  void remove(K key) {
    _cache.remove(key);
    _accessOrder.remove(key);
  }

  void clear() {
    _cache.clear();
    _accessOrder.clear();
  }

  int get length => _cache.length;
}

// ===== Basic Food Info for Optimized Search =====

/// Basic food information without detailed nutrition (for search results)
class BasicFoodInfo {
  final int id;
  final String name;
  final String? imageUrl;

  BasicFoodInfo({
    required this.id,
    required this.name,
    this.imageUrl,
  });
}

/// Service for fetching food data from Spoonacular API
class NutritionAPIService {
  /// Private constructor to prevent instantiation
  NutritionAPIService._();

  /// Singleton instance
  static final NutritionAPIService instance = NutritionAPIService._();

  /// Spoonacular API Key - Replace with your actual API key
  /// Get your key from: https://spoonacular.com/food-api/console#Dashboard
  static const String _apiKey = 'c9a6a600c86a46abb43c4d3f3cd24bfa';

  /// Base URL for Spoonacular API
  static const String _baseUrl = 'https://api.spoonacular.com';

  /// Lazy initialization of Dio client
  Dio? _dio;

  // ===== Cache Configuration =====

  /// Cache for search results (5 minutes TTL, max 50 entries)
  final _LRUCache<String, List<Food>> _searchCache =
      _LRUCache<String, List<Food>>(50);

  /// Cache for basic search results (5 minutes TTL, max 50 entries)
  final _LRUCache<String, List<BasicFoodInfo>> _basicSearchCache =
      _LRUCache<String, List<BasicFoodInfo>>(50);

  /// Cache for food details (30 minutes TTL, no limit)
  final _LRUCache<int, Food> _foodDetailCache = _LRUCache<int, Food>(100);

  /// Cache durations
  static const Duration _searchCacheDuration = Duration(minutes: 5);
  static const Duration _foodDetailCacheDuration = Duration(minutes: 30);

  // ===== Rate Limiting =====

  /// Maximum requests per minute (Spoonacular free tier limit)
  static const int _maxRequestsPerMinute = 10;

  /// Request timestamps for rate limiting
  final List<DateTime> _requestTimestamps = [];

  /// Mutex for rate limiting
  bool _isCheckingRateLimit = false;

  /// Get or create the Dio instance
  Dio get _client {
    if (_dio == null) {
      if (_apiKey == 'YOUR_SPOONACULAR_API_KEY') {
        throw ApiKeyException(
          'Silakan set API key Spoonacular Anda di NutritionAPIService._apiKey. '
          'Dapatkan key dari: https://spoonacular.com/food-api/console#Dashboard',
        );
      }

      _dio = Dio(
        BaseOptions(
          baseUrl: _baseUrl,
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
          queryParameters: {'apiKey': _apiKey},
        ),
      );
    }
    return _dio!;
  }

  // ===== Rate Limiting Methods =====

  /// Check and enforce rate limiting
  Future<void> _checkRateLimit() async {
    // Prevent concurrent rate limit checks
    while (_isCheckingRateLimit) {
      await Future.delayed(const Duration(milliseconds: 50));
    }

    _isCheckingRateLimit = true;

    try {
      final now = DateTime.now();
      final oneMinuteAgo = now.subtract(const Duration(minutes: 1));

      // Remove timestamps older than 1 minute
      _requestTimestamps.removeWhere((timestamp) => timestamp.isBefore(oneMinuteAgo));

      // Check if we've exceeded the rate limit
      if (_requestTimestamps.length >= _maxRequestsPerMinute) {
        final oldestRequest = _requestTimestamps.first;
        final retryAfter = oldestRequest.add(const Duration(minutes: 1)).difference(now);

        throw RateLimitException(
          'Batas permintaan API tercapai. Maksimal $_maxRequestsPerMinute permintaan per menit.',
          retryAfter,
        );
      }

      // Record this request
      _requestTimestamps.add(now);
    } finally {
      _isCheckingRateLimit = false;
    }
  }

  // ===== Cache Management Methods =====

  /// Get cached search results
  List<Food>? getCachedSearch(String query) {
    return _searchCache.get(query.toLowerCase());
  }

  /// Cache search results
  void cacheSearchResult(String query, List<Food> results) {
    _searchCache.put(query.toLowerCase(), results, _searchCacheDuration);
  }

  /// Get cached food detail
  Food? getCachedFoodDetail(int foodId) {
    return _foodDetailCache.get(foodId);
  }

  /// Cache food detail
  void cacheFoodDetail(int foodId, Food food) {
    _foodDetailCache.put(foodId, food, _foodDetailCacheDuration);
  }

  /// Clear all caches
  void clearCache() {
    _searchCache.clear();
    _basicSearchCache.clear();
    _foodDetailCache.clear();
    if (kDebugMode) {
      debugPrint('Semua cache dibersihkan');
    }
  }

  /// Clear search cache only
  void clearSearchCache() {
    _searchCache.clear();
    _basicSearchCache.clear();
    if (kDebugMode) {
      debugPrint('Cache pencarian dibersihkan');
    }
  }

  /// Clear food detail cache only
  void clearFoodDetailCache() {
    _foodDetailCache.clear();
    if (kDebugMode) {
      debugPrint('Cache detail makanan dibersihkan');
    }
  }

  // ===== Retry Logic with Exponential Backoff =====

  /// Execute a request with retry logic
  Future<T> _executeWithRetry<T>(
    Future<T> Function() request, {
    int maxRetries = 2,
  }) async {
    int attempt = 0;

    while (attempt <= maxRetries) {
      try {
        return await request();
      } on DioException catch (e) {
        attempt++;

        // Don't retry on client errors (4xx except 429)
        if (e.response?.statusCode != null) {
          final statusCode = e.response!.statusCode!;
          if (statusCode >= 400 && statusCode < 500 && statusCode != 429) {
            rethrow;
          }
        }

        // If this was the last attempt, rethrow
        if (attempt > maxRetries) {
          rethrow;
        }

        // Exponential backoff: wait 1s, then 2s
        final delay = Duration(seconds: attempt);
        if (kDebugMode) {
          debugPrint('Percobaan $attempt gagal, mencoba lagi dalam ${delay.inSeconds} detik...');
        }
        await Future.delayed(delay);
      }
    }

    throw NetworkException('Gagal setelah $maxRetries kali percobaan');
  }

  /// Search for foods by query with full nutrition details
  ///
  /// Returns a list of [Food] items matching the search query with complete nutrition data.
  /// This method fetches detailed nutrition for each result, which uses more API calls.
  /// Results are cached for 5 minutes.
  ///
  /// For a more efficient search that returns basic info only, use [searchFoodBasic].
  ///
  /// Example: searchFood("chicken breast")
  ///
  /// Throws [ApiKeyException] if API key is invalid
  /// Throws [RateLimitException] if rate limit is exceeded
  /// Throws [NetworkException] for network-related errors
  Future<List<Food>> searchFood(String query) async {
    // Check cache first
    final cached = getCachedSearch(query);
    if (cached != null) {
      if (kDebugMode) {
        debugPrint('Menggunakan cache untuk pencarian: $query');
      }
      return cached;
    }

    // Check rate limit
    await _checkRateLimit();

    return _executeWithRetry(() async {
      try {
        final response = await _client.get(
          '/food/ingredients/search',
          queryParameters: {
            'query': query,
            'number': 10, // Limit results to 10 items
            'metaInformation': true,
          },
        );

        if (response.statusCode != 200) {
          throw NetworkException(
            'API mengembalikan status tidak valid',
            response.statusCode,
          );
        }

        final List<dynamic> results = response.data['results'] ?? [];

        // Fetch detailed nutrition for each food item
        final List<Food> foods = [];

        for (final item in results) {
          final int foodId = item['id'];
          final String name = item['name'];

          try {
            final detailedFood = await getFoodDetails(foodId);
            if (detailedFood != null) {
              foods.add(detailedFood);
            }
          } catch (e) {
            // If individual food fails, continue with others
            if (kDebugMode) {
              debugPrint('Gagal mendapatkan detail untuk $name: $e');
            }
            continue;
          }
        }

        // Cache the results
        cacheSearchResult(query, foods);

        return foods;
      } on DioException catch (e) {
        if (e.response?.statusCode == 401) {
          throw ApiKeyException(
            'API key tidak valid. Silakan periksa API key Spoonacular Anda.',
          );
        } else if (e.response?.statusCode == 402) {
          throw ApiKeyException(
            'Kuota API habis. Silakan upgrade paket Spoonacular Anda.',
          );
        } else if (e.response?.statusCode == 429) {
          throw RateLimitException(
            'Terlalu banyak permintaan. Silakan tunggu sebentar.',
            const Duration(minutes: 1),
          );
        }
        throw NetworkException(
          'Gagal mencari makanan: ${e.message ?? "Kesalahan jaringan"}',
          e.response?.statusCode,
        );
      }
    });
  }

  /// Search for foods with basic info only (optimized, fewer API calls)
  ///
  /// Returns a list of [BasicFoodInfo] with only id, name, and image.
  /// Does NOT include nutrition details. Use [getFoodDetails] to fetch
  /// nutrition data when user selects a specific food.
  ///
  /// This method is much more efficient as it only uses 1 API call
  /// instead of 1 + N calls (where N is the number of results).
  ///
  /// Results are cached for 5 minutes.
  ///
  /// Example: searchFoodBasic("chicken breast")
  ///
  /// Throws [ApiKeyException] if API key is invalid
  /// Throws [RateLimitException] if rate limit is exceeded
  /// Throws [NetworkException] for network-related errors
  Future<List<BasicFoodInfo>> searchFoodBasic(String query) async {
    // Check cache first
    final cached = _basicSearchCache.get(query.toLowerCase());
    if (cached != null) {
      if (kDebugMode) {
        debugPrint('Menggunakan cache untuk pencarian basic: $query');
      }
      return cached;
    }

    // Check rate limit
    await _checkRateLimit();

    return _executeWithRetry(() async {
      try {
        final response = await _client.get(
          '/food/ingredients/search',
          queryParameters: {
            'query': query,
            'number': 10,
            'metaInformation': true,
          },
        );

        if (response.statusCode != 200) {
          throw NetworkException(
            'API mengembalikan status tidak valid',
            response.statusCode,
          );
        }

        final List<dynamic> results = response.data['results'] ?? [];

        final List<BasicFoodInfo> foods = results.map((item) {
          final int id = item['id'];
          final String name = item['name'] ?? 'Unknown';
          String? imageUrl;

          if (item['image'] != null) {
            imageUrl =
                'https://spoonacular.com/cdn/ingredients_250x250/${item['image']}';
          }

          return BasicFoodInfo(
            id: id,
            name: name,
            imageUrl: imageUrl,
          );
        }).toList();

        // Cache the results
        _basicSearchCache.put(query.toLowerCase(), foods, _searchCacheDuration);

        return foods;
      } on DioException catch (e) {
        if (e.response?.statusCode == 401) {
          throw ApiKeyException(
            'API key tidak valid. Silakan periksa API key Spoonacular Anda.',
          );
        } else if (e.response?.statusCode == 402) {
          throw ApiKeyException(
            'Kuota API habis. Silakan upgrade paket Spoonacular Anda.',
          );
        } else if (e.response?.statusCode == 429) {
          throw RateLimitException(
            'Terlalu banyak permintaan. Silakan tunggu sebentar.',
            const Duration(minutes: 1),
          );
        }
        throw NetworkException(
          'Gagal mencari makanan: ${e.message ?? "Kesalahan jaringan"}',
          e.response?.statusCode,
        );
      }
    });
  }

  /// Get detailed nutrition information for a specific food by ID
  ///
  /// Returns [Food] with complete nutrition data, or null if not found.
  /// Results are cached for 30 minutes.
  ///
  /// This is the recommended method to fetch nutrition details after using
  /// [searchFoodBasic] to get a list of food IDs.
  ///
  /// Example: getFoodDetails(12345)
  ///
  /// Throws [ApiKeyException] if API key is invalid
  /// Throws [RateLimitException] if rate limit is exceeded
  /// Throws [NetworkException] for network-related errors
  Future<Food?> getFoodDetails(int foodId) async {
    // Check cache first
    final cached = getCachedFoodDetail(foodId);
    if (cached != null) {
      if (kDebugMode) {
        debugPrint('Menggunakan cache untuk food ID: $foodId');
      }
      return cached;
    }

    // Check rate limit
    await _checkRateLimit();

    return _executeWithRetry(() async {
      try {
        final response = await _client.get(
          '/food/ingredients/$foodId/information',
          queryParameters: {
            'amount': 100, // Base nutrition on 100g serving
            'unit': 'grams',
          },
        );

        if (response.statusCode != 200) {
          throw NetworkException(
            'API mengembalikan status tidak valid',
            response.statusCode,
          );
        }

        final data = response.data;

        // Extract nutrition information
        final nutrition = data['nutrition'];
        final nutrients = nutrition['nutrients'] as List<dynamic>;

        // Helper to find nutrient value by name
        double getNutrientValue(String name) {
          try {
            final nutrient = nutrients.firstWhere(
              (n) => n['name'].toString().toLowerCase() == name.toLowerCase(),
              orElse: () => {'amount': 0.0},
            );
            return (nutrient['amount'] as num).toDouble();
          } catch (e) {
            return 0.0;
          }
        }

        final calories = getNutrientValue('Calories');
        final protein = getNutrientValue('Protein');
        final carbs = getNutrientValue('Carbohydrates');
        final fat = getNutrientValue('Fat');

        // Get image URL if available
        String? imageUrl;
        if (data['image'] != null) {
          imageUrl =
              'https://spoonacular.com/cdn/ingredients_250x250/${data['image']}';
        }

        final food = Food(
          id: 'spoonacular_$foodId',
          name: data['name'] ?? 'Unknown',
          calories: calories,
          protein: protein,
          carbs: carbs,
          fat: fat,
          servingSize: '100g',
          imageUrl: imageUrl,
        );

        // Cache the result
        cacheFoodDetail(foodId, food);

        return food;
      } on DioException catch (e) {
        if (e.response?.statusCode == 401) {
          throw ApiKeyException(
            'API key tidak valid. Silakan periksa API key Spoonacular Anda.',
          );
        } else if (e.response?.statusCode == 402) {
          throw ApiKeyException(
            'Kuota API habis. Silakan upgrade paket Spoonacular Anda.',
          );
        } else if (e.response?.statusCode == 404) {
          // Food not found, return null
          if (kDebugMode) {
            debugPrint('Makanan dengan ID $foodId tidak ditemukan');
          }
          return null;
        } else if (e.response?.statusCode == 429) {
          throw RateLimitException(
            'Terlalu banyak permintaan. Silakan tunggu sebentar.',
            const Duration(minutes: 1),
          );
        }
        throw NetworkException(
          'Gagal mendapatkan detail makanan: ${e.message ?? "Kesalahan jaringan"}',
          e.response?.statusCode,
        );
      }
    });
  }
}
