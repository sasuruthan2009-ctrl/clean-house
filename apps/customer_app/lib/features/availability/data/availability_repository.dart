import 'package:clean_house_core/clean_house_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class AvailabilityRepository {
  Future<List<WorkerSummary>> fetchAvailableWorkers({
    String? area,
    String? category,
  });
}

class SupabaseAvailabilityRepository implements AvailabilityRepository {
  SupabaseAvailabilityRepository(this._config);

  final SupabaseConfig _config;

  @override
  Future<List<WorkerSummary>> fetchAvailableWorkers({
    String? area,
    String? category,
  }) async {
    if (!_config.isConfigured) {
      // Never fabricate availability when backend is not connected.
      return const [];
    }

    try {
      var query = Supabase.instance.client
          .from('workers')
          .select('id, full_name, is_approved, is_available, service_area, service_categories')
          .eq('is_approved', true)
          .eq('is_available', true);

      if (area != null && area.trim().isNotEmpty) {
        query = query.ilike('service_area', '%${area.trim()}%');
      }

      final rows = await query.limit(20);
      return (rows as List<dynamic>).map((raw) {
        final map = raw as Map<String, dynamic>;
        final cats = (map['service_categories'] as List<dynamic>? ?? [])
            .map((e) => e.toString())
            .toList();
        return WorkerSummary(
          id: map['id']?.toString() ?? '',
          fullName: map['full_name']?.toString() ?? 'Verified Specialist',
          isApproved: map['is_approved'] == true,
          isAvailable: map['is_available'] == true,
          serviceArea: map['service_area']?.toString() ?? '',
          serviceCategories: cats,
        );
      }).toList();
    } catch (e, st) {
      AppLogger.error('Failed to fetch worker availability', error: e, stackTrace: st);
      throw const NetworkFailure('Unable to check worker availability.');
    }
  }
}
