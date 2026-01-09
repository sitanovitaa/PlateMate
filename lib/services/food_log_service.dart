import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/food_log_model.dart';
import 'supabase_config.dart';

/// Service for managing food log entries
class FoodLogService {
  /// Private constructor to prevent instantiation
  FoodLogService._();

  /// Singleton instance
  static final FoodLogService instance = FoodLogService._();

  /// Get the Supabase client
  SupabaseClient get _client => SupabaseConfig.client;

  /// Table name for food logs
  static const String _tableName = 'food_logs';

  /// Add a new food log entry
  /// 
  /// Throws [PostgrestException] if insertion fails
  Future<void> addFoodLog(FoodLog log) async {
    try {
      await _client
          .from(_tableName)
          .insert(log.toJson());
    } on PostgrestException catch (e) {
      throw PostgrestException(
        message: 'Failed to add food log: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw Exception('An unexpected error occurred while adding food log: $e');
    }
  }

  /// Add multiple food log entries
  /// 
  /// Throws [PostgrestException] if insertion fails
  Future<void> addFoodLogs(List<FoodLog> logs) async {
    if (logs.isEmpty) return;

    try {
      final payload = logs.map((log) => log.toJson()).toList();
      await _client.from(_tableName).insert(payload);
    } on PostgrestException catch (e) {
      throw PostgrestException(
        message: 'Failed to add food logs: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw Exception('An unexpected error occurred while adding food logs: $e');
    }
  }

  /// Get all food logs for a user on a specific date
  /// 
  /// Returns list of [FoodLog] entries for the specified date
  /// Throws [PostgrestException] if query fails
  Future<List<FoodLog>> getFoodLogsByDate(String userId, DateTime date) async {
    try {
      // Get start and end of day
      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

      final response = await _client
          .from(_tableName)
          .select()
          .eq('user_id', userId)
          .gte('logged_at', startOfDay.toIso8601String())
          .lte('logged_at', endOfDay.toIso8601String())
          .order('logged_at', ascending: true);

      return (response as List)
          .map((json) => FoodLog.fromJson(json as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw PostgrestException(
        message: 'Failed to get food logs by date: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw Exception('An unexpected error occurred while getting food logs: $e');
    }
  }

  /// Get all food logs for a user within a date range
  /// 
  /// Returns list of [FoodLog] entries within the specified range
  /// Throws [PostgrestException] if query fails
  Future<List<FoodLog>> getFoodLogsByDateRange(
    String userId,
    DateTime start,
    DateTime end,
  ) async {
    try {
      // Get start of first day and end of last day
      final startOfRange = DateTime(start.year, start.month, start.day);
      final endOfRange = DateTime(end.year, end.month, end.day, 23, 59, 59);

      final response = await _client
          .from(_tableName)
          .select()
          .eq('user_id', userId)
          .gte('logged_at', startOfRange.toIso8601String())
          .lte('logged_at', endOfRange.toIso8601String())
          .order('logged_at', ascending: true);

      return (response as List)
          .map((json) => FoodLog.fromJson(json as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw PostgrestException(
        message: 'Failed to get food logs by date range: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw Exception('An unexpected error occurred while getting food logs: $e');
    }
  }

  /// Delete a food log entry
  /// 
  /// Throws [PostgrestException] if deletion fails
  Future<void> deleteFoodLog(String logId) async {
    try {
      await _client
          .from(_tableName)
          .delete()
          .eq('id', logId);
    } on PostgrestException catch (e) {
      throw PostgrestException(
        message: 'Failed to delete food log: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw Exception('An unexpected error occurred while deleting food log: $e');
    }
  }

  /// Update an existing food log entry
  /// 
  /// Throws [PostgrestException] if update fails
  Future<void> updateFoodLog(FoodLog log) async {
    try {
      await _client
          .from(_tableName)
          .update(log.toJson())
          .eq('id', log.id);
    } on PostgrestException catch (e) {
      throw PostgrestException(
        message: 'Failed to update food log: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw Exception('An unexpected error occurred while updating food log: $e');
    }
  }
}
