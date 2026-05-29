import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';

class HomeShell extends StatelessWidget {
  final Widget child;

  const HomeShell({
    Key? key,
    required this.child,
  }) : super(key: key);

  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/dashboard')) return 0;
    if (location.startsWith('/marketplace')) return 1;
    if (location.startsWith('/chats')) return 2;
    if (location.startsWith('/profile')) return 3;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/dashboard');
        break;
      case 1:
        context.go('/marketplace');
        break;
      case 2:
        context.go('/chats');
        break;
      case 3:
        context.go('/profile');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _calculateSelectedIndex(context);
    
    // Suppress bottom bar for chat details (sub-routes of chats)
    final String location = GoRouterState.of(context).uri.path;
    final bool showBottomBar = !location.startsWith('/chats/');

    return Scaffold(
      body: child,
      bottomNavigationBar: showBottomBar
          ? Container(
              decoration: const BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    offset: Offset(0, -1),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
                child: BottomNavigationBar(
                  currentIndex: selectedIndex,
                  onTap: (index) => _onItemTapped(index, context),
                  backgroundColor: AppTheme.surface,
                  type: BottomNavigationBarType.fixed,
                  selectedItemColor: AppTheme.brandPurple,
                  unselectedItemColor: AppTheme.secondaryText,
                  selectedLabelStyle: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                  unselectedLabelStyle: const TextStyle(
                    fontSize: 11,
                  ),
                  elevation: 0,
                  items: const [
                    BottomNavigationBarItem(
                      icon: Icon(Icons.grid_view),
                      activeIcon: Icon(Icons.grid_view, color: AppTheme.brandPurple),
                      label: 'Home',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.storefront),
                      activeIcon: Icon(Icons.storefront, color: AppTheme.brandPurple),
                      label: 'Market',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.forum_outlined),
                      activeIcon: Icon(Icons.forum, color: AppTheme.brandPurple),
                      label: 'Chat',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.person_outline),
                      activeIcon: Icon(Icons.person, color: AppTheme.brandPurple),
                      label: 'Profile',
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }
}
