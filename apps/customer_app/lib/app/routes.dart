/// Centralized route definitions for the Clean House customer & worker app.
abstract final class AppRoutes {
  static const String loading = '/loading';
  static const String accessDenied = '/access-denied';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String home = '/home';
  static const String services = '/services';
  static const String serviceDetails = '/service-details/:id';
  static const String search = '/search';
  static const String cart = '/cart';
  static const String booking = '/booking';
  static const String payment = '/payment';
  static const String tracking = '/tracking/:bookingId';
  static const String inbox = '/inbox';
  static const String conversation = '/inbox/:conversationId';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String policy = '/policy';
  static const String support = '/support';
  static const String supportChat = '/support/chat';
  static const String supportCreateTicket = '/support/tickets/new';
  static const String supportTicketDetail = '/support/tickets/:ticketId';

  // Worker routes
  static const String workerHome = '/worker';
  static const String workerJobs = '/worker/jobs';
  static const String workerSchedule = '/worker/schedule';
  static const String workerAvailability = '/worker/availability';
  static const String workerJob = '/worker/job/:assignmentId';
  static const String workerInbox = '/worker/inbox';
  static const String workerProfile = '/worker/profile';
  static const String workerSupport = '/worker/support';
  static const String workerNotifications = '/worker/notifications';

  static String serviceDetailsPath(String id) => '/service-details/$id';
  static String trackingPath(String bookingId) => '/tracking/$bookingId';
  static String conversationPath(String id) => '/inbox/$id';
  static String workerJobPath(String id) => '/worker/job/$id';
  static String supportTicketDetailPath(String ticketId) =>
      '/support/tickets/$ticketId';
}
