import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../features/landing/landing_screen.dart';
import '../../features/auth/auth_page.dart';
import '../../features/admin/admin_shell.dart';
import '../../features/voter/voter_shell.dart';

class AppRouter {
  static GoRouter router(AuthProvider auth) => GoRouter(
        initialLocation: '/',
        refreshListenable: auth,
        redirect: (context, state) {
          final loggedIn = auth.isLoggedIn;
          final loc = state.uri.path;

          // Allow login/register pages always
          if (loc.startsWith('/login')) return null;

          // Not logged in — only allow landing
          if (!loggedIn) {
            if (loc == '/admin' || loc == '/voter') return '/';
            return null;
          }

          // Logged in as admin
          if (auth.isAdmin) {
            if (loc == '/') return '/admin';
            if (loc.startsWith('/voter')) return '/admin';
            return null;
          }

          // Logged in as voter
          if (auth.isVoter) {
            if (loc == '/') return '/voter';
            if (loc.startsWith('/admin')) return '/voter';
            return null;
          }

          return null;
        },
        routes: [
          GoRoute(
            path: '/',
            name: 'landing',
            builder: (_, __) => const LandingScreen(),
          ),
          GoRoute(
            path: '/login/:role',
            name: 'login',
            builder: (_, state) => AuthPage(
              role: state.pathParameters['role'] ?? 'voter',
            ),
          ),
          GoRoute(
            path: '/admin',
            name: 'admin',
            builder: (_, __) => const AdminShell(),
          ),
          GoRoute(
            path: '/voter',
            name: 'voter',
            builder: (_, __) => const VoterShell(),
          ),
        ],
      );
}