/// Validated worker job lifecycle statuses.
enum WorkerJobStatus {
  assigned('assigned', 'Assigned'),
  accepted('accepted', 'Accepted'),
  onTheWay('on_the_way', 'On the way'),
  arrived('arrived', 'Arrived'),
  serviceStarted('service_started', 'Service started'),
  serviceCompleted('service_completed', 'Service completed');

  const WorkerJobStatus(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static WorkerJobStatus fromDb(String? value) {
    return WorkerJobStatus.values.firstWhere(
      (s) => s.dbValue == value,
      orElse: () => WorkerJobStatus.assigned,
    );
  }

  /// Returns the next valid lifecycle step, or `null` if completed.
  WorkerJobStatus? get nextStatus {
    return switch (this) {
      WorkerJobStatus.assigned => WorkerJobStatus.accepted,
      WorkerJobStatus.accepted => WorkerJobStatus.onTheWay,
      WorkerJobStatus.onTheWay => WorkerJobStatus.arrived,
      WorkerJobStatus.arrived => WorkerJobStatus.serviceStarted,
      WorkerJobStatus.serviceStarted => WorkerJobStatus.serviceCompleted,
      WorkerJobStatus.serviceCompleted => null,
    };
  }

  bool canTransitionTo(WorkerJobStatus target) => nextStatus == target;
}

class WorkerSummary {
  const WorkerSummary({
    required this.id,
    required this.fullName,
    required this.isApproved,
    required this.isAvailable,
    required this.serviceArea,
    required this.serviceCategories,
  });

  final String id;
  final String fullName;
  final bool isApproved;
  final bool isAvailable;
  final String serviceArea;
  final List<String> serviceCategories;
}

class WorkerAssignment {
  const WorkerAssignment({
    required this.id,
    required this.bookingId,
    required this.bookingCode,
    required this.serviceTitle,
    required this.addressLabel,
    required this.scheduledAt,
    required this.status,
    this.latitude,
    this.longitude,
  });

  final String id;
  final String bookingId;
  final String bookingCode;
  final String serviceTitle;
  final String addressLabel;
  final DateTime scheduledAt;
  final WorkerJobStatus status;
  final double? latitude;
  final double? longitude;

  WorkerAssignment copyWith({WorkerJobStatus? status}) {
    return WorkerAssignment(
      id: id,
      bookingId: bookingId,
      bookingCode: bookingCode,
      serviceTitle: serviceTitle,
      addressLabel: addressLabel,
      scheduledAt: scheduledAt,
      status: status ?? this.status,
      latitude: latitude,
      longitude: longitude,
    );
  }
}
