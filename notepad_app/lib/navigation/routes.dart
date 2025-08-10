import 'package:go_router/go_router.dart';
import 'package:notes/features/note.dart';
import 'package:notes/screens/add_note.dart';
import 'package:notes/screens/my_home_page.dart';
import 'package:notes/screens/settings.dart';
import 'package:notes/screens/splash_screen.dart';

final GoRouter router = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
    GoRoute(
      path: '/',
      name: 'home',
      builder: (context, state) => const MyHomePage(),
    ),
    GoRoute(
      path: '/add',
      name: 'add_note',
      builder: (context, state) {
        final Note? note = state.extra as Note?;
        return AddNoteScreen(existingNote: note);
      },
    ),
    GoRoute(
      path: '/settings',
      name: 'settings',
      builder: (context, state) => const Settings(),
    ),
  ],
);
