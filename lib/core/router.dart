import 'package:go_router/go_router.dart';

import '../providers/app_auth.dart';
import '../screens/announcements/announcements_screen.dart';
import '../screens/rsvp/my_rsvps_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/events/event_detail_screen.dart';
import '../screens/events/event_list_screen.dart';
import '../screens/home_screen.dart';
import '../screens/organiser/event_form_screen.dart';

GoRouter createRouter(AppAuth auth) {
  return GoRouter(
    refreshListenable: auth,
    redirect: (context, state) {
      final onAuthPage = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register';
      if (!auth.isLoggedIn) return onAuthPage ? null : '/login';
      return onAuthPage ? '/' : null;
    },
    routes: [
      GoRoute(path: '/my-rsvps', name: 'myRsvps', builder: (c, s) => const MyRsvpsScreen()),
      GoRoute(path: '/announcements', name: 'announcements', builder: (c, s) => const AnnouncementsScreen()),
      GoRoute(path: '/', name: 'events', builder: (c, s) => const EventListScreen()),
      GoRoute(path: '/profile', name: 'profile', builder: (c, s) => const HomeScreen()),
      GoRoute(path: '/login', name: 'login', builder: (c, s) => const LoginScreen()),
      GoRoute(path: '/register', name: 'register', builder: (c, s) => const RegisterScreen()),
      GoRoute(path: '/new-event', name: 'newEvent', builder: (c, s) => const EventFormScreen()),
      GoRoute(
        path: '/events/:id',
        name: 'eventDetail',
        builder: (c, s) => EventDetailScreen(id: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/events/:id/edit',
        name: 'editEvent',
        builder: (c, s) => EventFormScreen(id: s.pathParameters['id']),
      ),
    ],
  );
}
