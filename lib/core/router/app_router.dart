import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../presentation/screens/auth_screen.dart';
import '../../presentation/screens/home_shell.dart';
import '../../presentation/screens/dashboard_screen.dart';
import '../../presentation/screens/marketplace_screen.dart';
import '../../presentation/screens/chat_list_screen.dart';
import '../../presentation/screens/chat_screen.dart';
import '../../presentation/screens/add_website_screen.dart';
import '../../presentation/screens/profile_screen.dart';

class AppRouter {
  static final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();
  static final GlobalKey<NavigatorState> shellNavigatorKey = GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/login',
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const AuthScreen(),
      ),
      
      // Bottom navigation shell
      ShellRoute(
        navigatorKey: shellNavigatorKey,
        builder: (context, state, child) {
          return HomeShell(child: child);
        },
        routes: [
          GoRoute(
            path: '/dashboard',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/marketplace',
            builder: (context, state) => const MarketplaceScreen(),
          ),
          GoRoute(
            path: '/chats',
            builder: (context, state) => const ChatListScreen(),
            routes: [
              GoRoute(
                path: ':requestId',
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) {
                  final requestId = state.pathParameters['requestId']!;
                  return ChatScreen(requestId: requestId);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),

      GoRoute(
        path: '/add-website',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const AddWebsiteScreen(),
      ),
    ],
  );
}
