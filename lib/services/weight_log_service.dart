import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/weight_log_model.dart';
import 'supabase_config.dart';

/// Service for managing weight log entries
class WeightLogService {
  WeightLogService._();

  static final WeightLogService instance = WeightLogService._();

  SupabaseClient get _client => SupabaseConfig.client;

  static const String _tableName = 'weight_logs';

  /// Get weight log for a specific date
  Future<WeightLog?> getWeightLogByDate(String userId, DateTime date) async {
    try {
      final response = await _client
          .from(_tableName)
          .select()
          .eq('user_id', userId)
          .eq('log_date', _formatDate(date))
          .maybeSingle();

      if (response == null) {
        return null;
      }

      return WeightLog.fromJson(response);
    } on PostgrestException catch (e) {
      throw PostgrestException(
        message: 'Failed to get weight log: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw Exception('An unexpected error occurred while getting weight log: $e');
    }
  }

  /// Get weight logs within a date range (inclusive)
  Future<List<WeightLog>> getWeightLogsByDateRange(
    String userId,
    DateTime start,
    DateTime end,
  ) async {
    try {
      final response = await _client
          .from(_tableName)
          .select()
          .eq('user_id', userId)
          .gte('log_date', _formatDate(start))
          .lte('log_date', _formatDate(end))
          .order('log_date', ascending: true);

      return (response as List)
          .map((json) => WeightLog.fromJson(json as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw PostgrestException(
        message: 'Failed to get weight logs: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw Exception('An unexpected error occurred while getting weight logs: $e');
    }
  }

  /// Get latest weight log for the user
  Future<WeightLog?> getLatestWeightLog(String userId) async {
    try {
      final response = await _client
          .from(_tableName)
          .select()
          .eq('user_id', userId)
          .order('log_date', ascending: false)
          .limit(1)
          .maybeSingle();

      if (response == null) {
        return null;
      }

      return WeightLog.fromJson(response);
    } on PostgrestException catch (e) {
      throw PostgrestException(
        message: 'Failed to get latest weight log: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw Exception('An unexpected error occurred while getting latest weight log: $e');
    }
  }

  /// Create or update a weight log for a date (1 per day)
  Future<void> upsertWeightLog(WeightLog log) async {
    try {
      final payload = Map<String, dynamic>.from(log.toJson());

      if (log.id.isNotEmpty) {
        payload.remove('id');
        await _client.from(_tableName).update(payload).eq('id', log.id);
        return;
      }

      final existing = await getWeightLogByDate(log.userId, log.logDate);
      payload.remove('id');

      if (existing == null) {
        await _client.from(_tableName).insert(payload);
      } else {
        await _client.from(_tableName).update(payload).eq('id', existing.id);
      }
    } on PostgrestException catch (e) {
      throw PostgrestException(
        message: 'Failed to upsert weight log: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw Exception('An unexpected error occurred while upserting weight log: $e');
    }
  }

  /// Delete a weight log entry
  Future<void> deleteWeightLog(String id) async {
    try {
      await _client.from(_tableName).delete().eq('id', id);
    } on PostgrestException catch (e) {
      throw PostgrestException(
        message: 'Failed to delete weight log: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw Exception('An unexpected error occurred while deleting weight log: $e');
    }
  }
}

String _formatDate(DateTime date) {
  final local = DateTime(date.year, date.month, date.day);
  return local.toIso8601String().split('T').first;
}
