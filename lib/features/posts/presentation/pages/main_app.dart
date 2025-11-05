import 'package:tech_task/features/posts/presentation/blocs/offline_counter/offline_counter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:badges/badges.dart' as badges;
import 'package:tech_task/features/posts/presentation/blocs/post_list/post_list_bloc.dart';
import 'package:tech_task/features/posts/presentation/pages/posts_list_page.dart';
import 'package:tech_task/features/posts/presentation/pages/saved_posts_page.dart';

/// Main app with bottom navigation
///
/// Features:
/// - Bottom tab navigation with badges
/// - Modern Material Design 3 theming
/// - Posts tab with dynamic badge counter
/// - Placeholder tabs for future features
class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  int _currentIndex = 0;

  final List<NavigationItem> _navigationItems = [
    NavigationItem(
      icon: Icons.article_outlined,
      activeIcon: Icons.article_rounded,
      label: 'Posts',
    ),
    NavigationItem(
      icon: Icons.favorite_border_rounded,
      activeIcon: Icons.favorite_rounded,
      label: 'Favorites',
    ),
    NavigationItem(
      icon: Icons.bookmark_border_rounded,
      activeIcon: Icons.bookmark_rounded,
      label: 'Saved',
    ),
    NavigationItem(
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      label: 'Profile',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          const PostsListPage(), // Posts tab
          _buildPlaceholderPage('Favorites', Icons.favorite_rounded),
          SavedPostsPage(
            onNavigateToPostsTab: () {
              setState(() {
                _currentIndex = 0; // Switch to Posts tab
              });
            },
          ), // Saved posts tab
          _buildPlaceholderPage('Profile', Icons.person_rounded),
        ],
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  /// Build bottom navigation bar with badges
  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Theme.of(context)
                .colorScheme
                .outlineVariant
                .withValues(alpha: 0.5),
            width: 0.5,
          ),
        ),
      ),
      child: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        backgroundColor: Theme.of(context).colorScheme.surface,
        indicatorColor: Theme.of(context).colorScheme.primaryContainer,
        destinations: _navigationItems.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;

          return NavigationDestination(
            icon: _buildNavigationIcon(item, index, false),
            selectedIcon: _buildNavigationIcon(item, index, true),
            label: item.label,
          );
        }).toList(),
      ),
    );
  }

  /// Build navigation icon with optional badge
  Widget _buildNavigationIcon(NavigationItem item, int index, bool isSelected) {
    Widget icon = Icon(
      isSelected ? item.activeIcon : item.icon,
    );

    // Add badge to Posts tab
    if (index == 0) {
      return BlocBuilder<PostListBloc, PostListState>(
        builder: (context, state) {
          int badgeCount = 0;

          if (state is PostListLoaded) {
            badgeCount = state.posts.length;
          }

          if (badgeCount == 0) {
            return icon;
          }

          return badges.Badge(
            badgeContent: Text(
              badgeCount > 99 ? '99+' : badgeCount.toString(),
              style: TextStyle(
                color: Theme.of(context).colorScheme.onPrimary,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
            badgeStyle: badges.BadgeStyle(
              badgeColor: Theme.of(context).colorScheme.primary,
              elevation: 0,
              borderSide: BorderSide(
                color: Theme.of(context).colorScheme.surface,
                width: 1,
              ),
            ),
            position: badges.BadgePosition.topEnd(top: -8, end: -8),
            child: icon,
          );
        },
      );
    }

    // Add badge to Saved tab for offline posts count
    if (index == 2) {
      return BlocBuilder<OfflineCounterBloc, OfflineCounterState>(
        builder: (context, state) {
          if (state.count == 0) {
            return icon;
          }

          return badges.Badge(
            badgeContent: Text(
              state.count > 99 ? '99+' : state.count.toString(),
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSecondary,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
            badgeStyle: badges.BadgeStyle(
              badgeColor: Theme.of(context).colorScheme.secondary,
              elevation: 0,
              borderSide: BorderSide(
                color: Theme.of(context).colorScheme.surface,
                width: 1,
              ),
            ),
            position: badges.BadgePosition.topEnd(top: -8, end: -8),
            child: icon,
          );
        },
      );
    }

    return icon;
  }

  /// Build placeholder page for non-implemented tabs
  Widget _buildPlaceholderPage(String title, IconData icon) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        centerTitle: false,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .primaryContainer
                      .withValues(alpha: 0.3),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 64,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                '$title Coming Soon',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'This feature is under development and will be available in a future update.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton.tonalIcon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('$title feature coming soon!'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                icon: const Icon(Icons.notifications_outlined),
                label: const Text('Notify me'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Navigation item data class
class NavigationItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  NavigationItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}
