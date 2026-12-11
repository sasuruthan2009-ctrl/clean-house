import 'package:clean_house_core/clean_house_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/authentication/domain/auth_models.dart';
import '../features/authentication/domain/auth_provider.dart';
import '../features/authentication/presentation/access_denied_page.dart';
import '../features/authentication/presentation/auth_loading_page.dart';
import '../features/authentication/presentation/forgot_password_page.dart';
import '../features/authentication/presentation/login_page.dart';
import '../features/authentication/presentation/register_page.dart';
import '../features/booking/presentation/booking_page.dart';
import '../features/booking_tracking/presentation/booking_tracking_page.dart';
import '../features/cart/presentation/cart_page.dart';
import '../features/chatbot/presentation/chatbot_page.dart';
import '../features/home/presentation/home_page.dart';
import '../features/inbox/presentation/conversation_page.dart';
import '../features/inbox/presentation/inbox_page.dart';
import '../features/payment/presentation/payment_page.dart';
import '../features/policy/presentation/policy_page.dart';
import '../features/profile/presentation/profile_page.dart';
import '../features/search/presentation/search_page.dart';
import '../features/service_details/presentation/service_details_page.dart';
import '../features/services/presentation/services_page.dart';
import '../features/settings/presentation/settings_page.dart';
import '../features/support/domain/support_models.dart';
import '../features/support/presentation/create_ticket_page.dart';
import '../features/support/presentation/support_page.dart';
import '../features/support/presentation/ticket_detail_page.dart';
import '../features/worker/presentation/worker_availability_page.dart';
import '../features/worker/presentation/worker_home_page.dart';
import '../features/worker/presentation/worker_inbox_page.dart';
import '../features/worker/presentation/worker_job_detail_page.dart';
import '../features/worker/presentation/worker_jobs_page.dart';
import '../features/worker/presentation/worker_notifications_page.dart';
import '../features/worker/presentation/worker_profile_page.dart';
import '../features/worker/presentation/worker_schedule_page.dart';
import '../features/worker/presentation/worker_support_page.dart';
import '../shared/widgets/route_error_page.dart';
import 'routes.dart';

class _AuthRefreshNotifier extends ChangeNotifier {
  void trigger() => notifyListeners();
}

const _unauthenticatedRoutes = <String>{
  AppRoutes.login,
  AppRoutes.register,
  AppRoutes.forgotPassword,
};

bool _isGuestAllowed(String path) {
  if (_unauthenticatedRoutes.contains(path)) return true;
  if (path == AppRoutes.home ||
      path == AppRoutes.services ||
      path.startsWith('/service-details/') ||
      path == AppRoutes.search ||
      path == AppRoutes.cart ||
      path == AppRoutes.booking ||
      path == AppRoutes.payment ||
      path.startsWith('/tracking/') ||
      path == AppRoutes.profile ||
      path == AppRoutes.settings ||
      path == AppRoutes.policy ||
      path == AppRoutes.support ||
      path == AppRoutes.supportChat) {
    return true;
  }
  return false;
}

final customerRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _AuthRefreshNotifier();
  ref.listen<AuthSessionState>(authSessionProvider, (_, _) {
    refreshNotifier.trigger();
  });
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: AppRoutes.login,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final auth = ref.read(authSessionProvider);
      final path = state.uri.path;

      switch (auth.status) {
        case AuthStatus.loading:
          return path == AppRoutes.loading ? null : AppRoutes.loading;

        case AuthStatus.accessDenied:
          return path == AppRoutes.accessDenied ? null : AppRoutes.accessDenied;

        case AuthStatus.unauthenticated:
          return _unauthenticatedRoutes.contains(path) ? null : AppRoutes.login;

        case AuthStatus.guest:
          if (path == AppRoutes.loading || path == AppRoutes.accessDenied) {
            return AppRoutes.home;
          }
          // Guests cannot enter worker panel or authenticated inbox threads.
          return _isGuestAllowed(path) ? null : AppRoutes.login;

        case AuthStatus.authenticated:
          if (auth.role == AppRole.worker) {
            return path.startsWith('/worker') ? null : AppRoutes.workerHome;
          }
          if (auth.role == AppRole.admin) {
            return AppRoutes.accessDenied;
          }
          if (auth.role == AppRole.client) {
            if (_unauthenticatedRoutes.contains(path) ||
                path == AppRoutes.loading ||
                path == AppRoutes.accessDenied ||
                path.startsWith('/worker')) {
              return AppRoutes.home;
            }
            return null;
          }
          return AppRoutes.accessDenied;
      }
    },
    routes: [
      GoRoute(
        path: AppRoutes.loading,
        name: 'loading',
        builder: (context, state) => const AuthLoadingPage(),
      ),
      GoRoute(
        path: AppRoutes.accessDenied,
        name: 'accessDenied',
        builder: (context, state) => const AccessDeniedPage(),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: 'register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        name: 'forgotPassword',
        builder: (context, state) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: AppRoutes.home,
        name: 'home',
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: AppRoutes.services,
        name: 'services',
        builder: (context, state) => const ServicesPage(),
      ),
      GoRoute(
        path: AppRoutes.serviceDetails,
        name: 'serviceDetails',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'deep-cleaning';
          return ServiceDetailsPage(serviceId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.search,
        name: 'search',
        builder: (context, state) => const SearchPage(),
      ),
      GoRoute(
        path: AppRoutes.cart,
        name: 'cart',
        builder: (context, state) => const CartPage(),
      ),
      GoRoute(
        path: AppRoutes.booking,
        name: 'booking',
        builder: (context, state) => const BookingPage(),
      ),
      GoRoute(
        path: AppRoutes.payment,
        name: 'payment',
        builder: (context, state) => const PaymentPage(),
      ),
      GoRoute(
        path: AppRoutes.tracking,
        name: 'tracking',
        builder: (context, state) {
          final bookingId = state.pathParameters['bookingId'] ?? '';
          return BookingTrackingPage(bookingId: bookingId);
        },
      ),
      GoRoute(
        path: AppRoutes.inbox,
        name: 'inbox',
        builder: (context, state) => const InboxPage(),
      ),
      GoRoute(
        path: AppRoutes.conversation,
        name: 'conversation',
        builder: (context, state) {
          final id = state.pathParameters['conversationId'] ?? '';
          return ConversationPage(conversationId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.profile,
        name: 'profile',
        builder: (context, state) => const ProfilePage(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        name: 'settings',
        builder: (context, state) => const SettingsPage(),
      ),
      GoRoute(
        path: AppRoutes.policy,
        name: 'policy',
        builder: (context, state) => const PolicyPage(),
      ),
      GoRoute(
        path: AppRoutes.support,
        name: 'support',
        builder: (context, state) => const SupportPage(),
      ),
      GoRoute(
        path: AppRoutes.supportChat,
        name: 'supportChat',
        builder: (context, state) => const ChatbotPage(),
      ),
      GoRoute(
        path: AppRoutes.supportCreateTicket,
        name: 'supportCreateTicket',
        builder: (context, state) => const CreateTicketPage(),
      ),
      GoRoute(
        path: AppRoutes.supportTicketDetail,
        name: 'supportTicketDetail',
        builder: (context, state) {
          final ticketId = state.pathParameters['ticketId'] ?? '';
          final extra = state.extra;
          return TicketDetailPage(
            ticketId: ticketId,
            initialTicket: extra is SupportTicket ? extra : null,
          );
        },
      ),
      // Worker routes (role-guarded)
      GoRoute(
        path: AppRoutes.workerHome,
        name: 'workerHome',
        builder: (context, state) => const WorkerHomePage(),
      ),
      GoRoute(
        path: AppRoutes.workerJobs,
        name: 'workerJobs',
        builder: (context, state) => const WorkerJobsPage(),
      ),
      GoRoute(
        path: AppRoutes.workerSchedule,
        name: 'workerSchedule',
        builder: (context, state) => const WorkerSchedulePage(),
      ),
      GoRoute(
        path: AppRoutes.workerAvailability,
        name: 'workerAvailability',
        builder: (context, state) => const WorkerAvailabilityPage(),
      ),
      GoRoute(
        path: AppRoutes.workerJob,
        name: 'workerJob',
        builder: (context, state) {
          final id = state.pathParameters['assignmentId'] ?? '';
          return WorkerJobDetailPage(assignmentId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.workerInbox,
        name: 'workerInbox',
        builder: (context, state) => const WorkerInboxPage(),
      ),
      GoRoute(
        path: AppRoutes.workerProfile,
        name: 'workerProfile',
        builder: (context, state) => const WorkerProfilePage(),
      ),
      GoRoute(
        path: AppRoutes.workerSupport,
        name: 'workerSupport',
        builder: (context, state) => const WorkerSupportPage(),
      ),
      GoRoute(
        path: AppRoutes.workerNotifications,
        name: 'workerNotifications',
        builder: (context, state) => const WorkerNotificationsPage(),
      ),
    ],
    errorBuilder: (context, state) => RouteErrorPage(
      location: state.uri.toString(),
      error: state.error?.toString(),
    ),
  );
});
