import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:youtube_lite/screens/auth/login_screen.dart';
import 'package:youtube_lite/screens/channel/channel_screen.dart';
import 'package:youtube_lite/screens/home/home_screen.dart';
import 'package:youtube_lite/screens/profile/history_screen.dart';
import 'package:youtube_lite/screens/profile/profile_screen.dart';
import 'package:youtube_lite/screens/video/video_player_screen.dart';

final router = GoRouter(
  initialLocation: '/login',

  redirect: (context, state) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('accessToken');

    final isLoggedIn = token != null && token.isNotEmpty;
    final isOnLogin = state.matchedLocation == '/login';

    if (!isLoggedIn && !isOnLogin) return '/login';
    if (isLoggedIn && isOnLogin) return '/home';

    return null; // koi redirect nahi
  },

  routes: [
    GoRoute(path: '/', redirect: (context, state) => '/login'),
    GoRoute(
      path: '/login',
      name: 'login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/home',
      name: 'home',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/video/:videoId',
      name: 'video',

      builder: (context, state) {
        final videoId = state.pathParameters['videoId']!;
        return VideoPlayerScreen(videoId: videoId);
      },
    ),
    GoRoute(
      path: '/history',
      name: 'history',
      builder: (context, state) {
        return const HistoryScreen();
      },
    ),
    GoRoute(
      path: '/profile',
      name: 'profile',
      builder: (context, state) => const ProfileScreen(),
    ),
    GoRoute(
      path: '/channel/:username',
      name: 'channel',
      builder: (context, state) {
        final username = state.pathParameters['username']!;
        return ChannelScreen(username: username);
      },
    ),
  ],
);
