import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:go_router/go_router.dart';
import 'firebase_options.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/dashboards/admin_dash.dart';
import 'screens/student_profile_screen.dart';
import 'services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const ProviderScope(child: MyApp()));
}

// A ChangeNotifier that listens to Firebase auth state changes so GoRouter
// can rebuild/redirect whenever the user signs in or out.
class _AuthNotifier extends ChangeNotifier {
  _AuthNotifier() {
    AuthService().authStateChanges.listen((_) => notifyListeners());
  }
}

final _authNotifier = _AuthNotifier();

final _router = GoRouter(
  initialLocation: '/splash',
  refreshListenable: _authNotifier,
  redirect: (context, state) {
    final loc = state.matchedLocation;

    // ─── Public routes — NEVER redirect ──────────────────────────────
    // /student/:id must always be accessible without login (QR scans).
    if (loc.startsWith('/student')) return null;
    if (loc == '/login')           return null;
    if (loc == '/splash')          return null;

    // ─── Protected routes — require auth ─────────────────────────────
    final user = AuthService().currentUser;
    if (user == null) return '/login';

    return null; // authenticated user, allow through
  },
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/admin',
      builder: (context, state) => const AdminDashboard(),
    ),
    // Public QR Read-only Profile Page Route — NO auth required
    GoRoute(
      path: '/student/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return StudentProfileScreen(studentId: id);
      },
    ),
  ],
);

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'छात्र प्रमाणाधार',
      theme: AppTheme.lightTheme,
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}
