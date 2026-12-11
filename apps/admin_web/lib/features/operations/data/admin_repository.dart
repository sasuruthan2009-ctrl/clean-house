import 'package:clean_house_core/clean_house_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminDashboardStats {
  const AdminDashboardStats({
    required this.totalBookings,
    required this.pendingBookings,
    required this.activeJobs,
    required this.completedJobs,
    required this.availableWorkers,
    required this.openSupportIssues,
  });

  const AdminDashboardStats.empty()
      : totalBookings = 0,
        pendingBookings = 0,
        activeJobs = 0,
        completedJobs = 0,
        availableWorkers = 0,
        openSupportIssues = 0;

  final int totalBookings;
  final int pendingBookings;
  final int activeJobs;
  final int completedJobs;
  final int availableWorkers;
  final int openSupportIssues;
}

abstract interface class AdminRepository {
  Future<AdminDashboardStats> fetchDashboardStats();
  Future<List<WorkerSummary>> fetchWorkers();
  Future<void> setWorkerApproval(String workerId, bool approved);
  Future<void> recordAuditLog({
    required String action,
    required String targetType,
    required String targetId,
  });
}

class SupabaseAdminRepository implements AdminRepository {
  SupabaseAdminRepository(this._config);

  final SupabaseConfig _config;

  @override
  Future<AdminDashboardStats> fetchDashboardStats() async {
    if (!_config.isConfigured) return const AdminDashboardStats.empty();

    try {
      final client = Supabase.instance.client;
      final bookings = await client.from('bookings').select('status');
      final workers = await client
          .from('workers')
          .select('id')
          .eq('is_approved', true)
          .eq('is_available', true);
      final support = await client
          .from('support_tickets')
          .select('id')
          .neq('status', 'Closed');

      final bookingRows = bookings as List<dynamic>;
      var pending = 0;
      var active = 0;
      var completed = 0;
      for (final raw in bookingRows) {
        final status = (raw as Map<String, dynamic>)['status']?.toString();
        if (status == 'pending') pending++;
        if (status == 'in_progress' ||
            status == 'en_route' ||
            status == 'assigned') {
          active++;
        }
        if (status == 'completed') completed++;
      }

      return AdminDashboardStats(
        totalBookings: bookingRows.length,
        pendingBookings: pending,
        activeJobs: active,
        completedJobs: completed,
        availableWorkers: (workers as List<dynamic>).length,
        openSupportIssues: (support as List<dynamic>).length,
      );
    } catch (e, st) {
      AppLogger.error('Failed to fetch admin stats', error: e, stackTrace: st);
      return const AdminDashboardStats.empty();
    }
  }

  @override
  Future<List<WorkerSummary>> fetchWorkers() async {
    if (!_config.isConfigured) return const [];
    final rows = await Supabase.instance.client
        .from('workers')
        .select('id, full_name, is_approved, is_available, service_area, service_categories')
        .order('created_at', ascending: false);

    return (rows as List<dynamic>).map((raw) {
      final m = raw as Map<String, dynamic>;
      return WorkerSummary(
        id: m['id']?.toString() ?? '',
        fullName: m['full_name']?.toString() ?? 'Worker',
        isApproved: m['is_approved'] == true,
        isAvailable: m['is_available'] == true,
        serviceArea: m['service_area']?.toString() ?? '',
        serviceCategories: (m['service_categories'] as List<dynamic>? ?? [])
            .map((e) => e.toString())
            .toList(),
      );
    }).toList();
  }

  @override
  Future<void> setWorkerApproval(String workerId, bool approved) async {
    if (!_config.isConfigured) {
      throw const ConfigurationFailure('Supabase configuration required.');
    }
    await Supabase.instance.client
        .from('workers')
        .update({'is_approved': approved})
        .eq('id', workerId);

    await recordAuditLog(
      action: approved ? 'approve_worker' : 'revoke_worker',
      targetType: 'worker',
      targetId: workerId,
    );
  }

  @override
  Future<void> recordAuditLog({
    required String action,
    required String targetType,
    required String targetId,
  }) async {
    if (!_config.isConfigured) return;
    final actor = Supabase.instance.client.auth.currentUser;
    await Supabase.instance.client.from('admin_audit_logs').insert({
      'actor_user_id': actor?.id,
      'action': action,
      'target_type': targetType,
      'target_id': targetId,
    });
  }
}
