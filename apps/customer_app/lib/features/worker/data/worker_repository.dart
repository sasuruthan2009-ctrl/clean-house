import 'package:clean_house_core/clean_house_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class WorkerRepository {
  Future<WorkerSummary?> fetchMyWorkerProfile();
  Future<List<WorkerAssignment>> fetchMyAssignments();
  Future<void> setAvailability(bool isAvailable);
  Future<WorkerAssignment> advanceJobStatus({
    required WorkerAssignment assignment,
    required WorkerJobStatus nextStatus,
  });
}

class SupabaseWorkerRepository implements WorkerRepository {
  SupabaseWorkerRepository(this._config);

  final SupabaseConfig _config;

  @override
  Future<WorkerSummary?> fetchMyWorkerProfile() async {
    if (!_config.isConfigured) return null;
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return null;

    final row = await Supabase.instance.client
        .from('workers')
        .select('id, full_name, is_approved, is_available, service_area, service_categories')
        .eq('user_id', user.id)
        .maybeSingle();

    if (row == null) return null;
    final cats = (row['service_categories'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList();
    return WorkerSummary(
      id: row['id']?.toString() ?? '',
      fullName: row['full_name']?.toString() ?? 'Worker',
      isApproved: row['is_approved'] == true,
      isAvailable: row['is_available'] == true,
      serviceArea: row['service_area']?.toString() ?? '',
      serviceCategories: cats,
    );
  }

  @override
  Future<List<WorkerAssignment>> fetchMyAssignments() async {
    if (!_config.isConfigured) return const [];
    final worker = await fetchMyWorkerProfile();
    if (worker == null) return const [];

    final rows = await Supabase.instance.client
        .from('booking_assignments')
        .select(
          'id, booking_id, status, operational_lat, operational_lng, '
          'bookings(booking_code, service_title, ephemeral_address, scheduled_at)',
        )
        .eq('worker_id', worker.id)
        .order('updated_at', ascending: false);

    return (rows as List<dynamic>).map((raw) {
      final m = raw as Map<String, dynamic>;
      final b = (m['bookings'] as Map<String, dynamic>?) ?? const {};
      final addr = (b['ephemeral_address'] as Map<String, dynamic>?) ?? const {};
      final addrParts = [
        addr['line1']?.toString() ?? '',
        addr['address_note']?.toString() ?? '',
        addr['area']?.toString() ?? '',
        addr['city_line']?.toString() ?? '',
      ].map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      return WorkerAssignment(
        id: m['id']?.toString() ?? '',
        bookingId: m['booking_id']?.toString() ?? '',
        bookingCode: b['booking_code']?.toString() ?? 'BOOKING',
        serviceTitle: b['service_title']?.toString() ?? 'Cleaning Visit',
        addressLabel: addrParts.isEmpty
            ? 'Assigned Service Address'
            : addrParts.join(', '),
        scheduledAt:
            DateTime.tryParse(b['scheduled_at']?.toString() ?? '') ??
                DateTime.now(),
        status: WorkerJobStatus.fromDb(m['status']?.toString()),
        latitude: (m['operational_lat'] as num?)?.toDouble(),
        longitude: (m['operational_lng'] as num?)?.toDouble(),
      );
    }).toList();
  }

  @override
  Future<void> setAvailability(bool isAvailable) async {
    if (!_config.isConfigured) {
      throw const ConfigurationFailure(
        'Worker availability requires Supabase configuration.',
      );
    }
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      throw const UnauthorizedFailure('Worker authentication required.');
    }

    await Supabase.instance.client
        .from('workers')
        .update({'is_available': isAvailable})
        .eq('user_id', user.id)
        .eq('is_approved', true);
  }

  @override
  Future<WorkerAssignment> advanceJobStatus({
    required WorkerAssignment assignment,
    required WorkerJobStatus nextStatus,
  }) async {
    if (!assignment.status.canTransitionTo(nextStatus)) {
      throw ValidationFailure(
        'Invalid status transition from ${assignment.status.label} to ${nextStatus.label}.',
      );
    }
    if (!_config.isConfigured) {
      throw const ConfigurationFailure(
        'Job status updates require Supabase configuration.',
      );
    }
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      throw const UnauthorizedFailure('Worker authentication required.');
    }

    await Supabase.instance.client
        .from('booking_assignments')
        .update({
          'status': nextStatus.dbValue,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', assignment.id);

    await Supabase.instance.client.from('booking_status_history').insert({
      'assignment_id': assignment.id,
      'from_status': assignment.status.dbValue,
      'to_status': nextStatus.dbValue,
      'changed_by': user.id,
    });

    return assignment.copyWith(status: nextStatus);
  }
}
