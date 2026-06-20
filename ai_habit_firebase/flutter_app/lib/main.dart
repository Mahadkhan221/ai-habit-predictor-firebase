// ─────────────────────────────────────────────────────────────────────────────
//  main.dart — App entry point
//
//  What this file does:
//    1. Initialises Firebase before the widget tree starts
//    2. Wraps everything in ProviderScope (Riverpod)
//    3. Sets up GoRouter with auth-based redirects:
//         - Not logged in  → /login
//         - Logged in      → / (dashboard)
//    4. Listens to Firebase Auth state so navigation updates automatically
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:go_router/go_router.dart';


import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/habits/add_habit_screen.dart';
import 'screens/logs/daily_log_screen.dart';
import 'screens/insights/insights_screen.dart';
import 'models/habit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase only on supported platforms (Android, iOS, Web)
  // Skip Linux desktop since Firebase doesn't support it
  try {
    // Check if running on Linux desktop
     
    // if (!Platform.isLinux) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      print('✅ Firebase initialized for web');
    // } else {
    //   print('⚠️ Skipping Firebase initialization on Linux desktop');
    // }
  } catch (e) {
    print('❌ Firebase initialization error: $e');
    print('⚠️ Running without Firebase - auth features will not work');
  }

  runApp(
    // ProviderScope makes all Riverpod providers available to the entire tree
    const ProviderScope(child: MyApp()),
  );
}

// ── Router ────────────────────────────────────────────────────────────────────

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = GoRouter(
      initialLocation: '/login',
      // refreshListenable triggers redirect whenever auth state changes
      refreshListenable: RouterNotifier(ref),
      redirect: (context, state) {
        final authState = ref.read(authStateProvider);
        final isLoggedIn = authState.valueOrNull != null;
        final isLoading = authState.isLoading;
        final onAuthScreen =
            state.uri.path == '/login' || state.uri.path == '/signup';

        if (isLoading) return null; // wait — don't redirect yet
        if (!isLoggedIn && !onAuthScreen) return '/login';
        if (isLoggedIn && onAuthScreen) return '/';
        return null;
      },
      routes: [
        GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
        GoRoute(path: '/signup', builder: (_, __) => const SignupScreen()),
        GoRoute(path: '/', builder: (_, __) => const DashboardScreen()),
        GoRoute(
          path: '/add-habit',
          builder: (_, __) => const AddHabitScreen(),
        ),
        GoRoute(
          path: '/log/:habitId',
          builder: (context, state) {
            final habit = state.extra as Habit;
            return DailyLogScreen(habit: habit);
          },
        ),
        GoRoute(
          path: '/insights/:habitId',
          builder: (context, state) {
            final habit = state.extra as Habit;
            return InsightsScreen(habit: habit);
          },
        ),
      ],
    );
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'AI Habit Predictor',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(),
      routerConfig: _router,
    );
  }

  ThemeData _buildTheme() {
    const seed = Color(0xFF7C4DFF);
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: seed,
        brightness: Brightness.dark,
      ),
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFF0F0C29),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF1A1640),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: Colors.white.withOpacity(0.07),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: seed,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withOpacity(0.07),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: seed, width: 1.5),
        ),
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
      ),
    );
  }
}

// ── RouterNotifier: bridges Riverpod → GoRouter refreshListenable ────────────

class RouterNotifier extends ChangeNotifier {
  RouterNotifier(WidgetRef ref) {
    // Use addPostFrameCallback to avoid build-time listen issues
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Listen to auth state changes and trigger refresh
      ref.listen(authStateProvider, (_, __) {
        notifyListeners();
      });
    });
  }
}
