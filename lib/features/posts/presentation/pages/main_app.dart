import 'package:tech_task/features/posts/presentation/blocs/offline_counter/offline_counter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:badges/badges.dart' as badges;
import 'package:tech_task/features/posts/presentation/blocs/post_list/post_list_bloc.dart';
import 'package:tech_task/features/posts/presentation/blocs/saved_posts/saved_posts_bloc.dart';
import 'package:tech_task/features/posts/presentation/blocs/saved_posts/saved_posts_event.dart';
import 'package:tech_task/features/posts/presentation/pages/posts_list_page.dart';
import 'package:tech_task/features/posts/presentation/pages/saved_posts_page.dart';
import 'package:tech_task/features/posts/presentation/pages/profile_page.dart';
import 'package:tech_task/core/localization/l10n.dart';
import 'package:tech_task/core/localization/language_selector.dart';

/// Main app with bottom navigation
///
/// Features:
/// - Bottom tab navigation with badges
/// - Modern Material Design 3 theming
/// - Posts tab with dynamic badge counter
/// - Placeholder tabs for future features
/// - Manual language switching
class MainApp extends StatefulWidget {
  final ValueChanged<Locale>? onLocaleChanged;
  final Locale? currentLocale;

  const MainApp({
    super.key,
    this.onLocaleChanged,
    this.currentLocale,
  });

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  int _currentIndex = 0;

  List<NavigationItem> _getNavigationItems(BuildContext context) => [
        NavigationItem(
          icon: Icons.article_outlined,
          activeIcon: Icons.article_rounded,
          label: context.l10n.tabPosts,
        ),
        NavigationItem(
          icon: Icons.favorite_border_rounded,
          activeIcon: Icons.favorite_rounded,
          label: context.l10n.tabFavorites,
        ),
        NavigationItem(
          icon: Icons.bookmark_border_rounded,
          activeIcon: Icons.bookmark_rounded,
          label: context.l10n.tabSaved,
        ),
        NavigationItem(
          icon: Icons.person_outline_rounded,
          activeIcon: Icons.person_rounded,
          label: context.l10n.tabProfile,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          const PostsListPage(showAppBar: false), // Posts tab
          _buildPlaceholderPage(
              context.l10n.tabFavorites, Icons.favorite_rounded),
          SavedPostsPage(
            onNavigateToPostsTab: () {
              setState(() {
                _currentIndex = 0; // Switch to Posts tab
              });
            },
            showAppBar: false,
          ), // Saved posts tab
          const ProfilePage(showAppBar: false),
        ],
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  /// Build app bar with language selector
  PreferredSizeWidget? _buildAppBar(BuildContext context) {
    // Only show app bar if we have a locale change callback
    if (widget.onLocaleChanged == null) return null;

    return AppBar(
      backgroundColor: Theme.of(context).colorScheme.surface,
      elevation: 0,
      title: Text(
        _getPageTitle(context),
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      centerTitle: false,
      actions: [
        // Add refresh button for posts and saved posts tabs
        if (_currentIndex == 0 || _currentIndex == 2)
          IconButton(
            onPressed: _refreshCurrentPage,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: _currentIndex == 0
                ? context.l10n.refreshPosts
                : context.l10n.refreshSavedPosts,
          ),
        if (widget.onLocaleChanged != null && widget.currentLocale != null)
          LanguageSelector(
            onLocaleChanged: widget.onLocaleChanged!,
            currentLocale: widget.currentLocale!,
          ),
        const SizedBox(width: 8),
      ],
    );
  }

  /// Get page title based on current index
  String _getPageTitle(BuildContext context) {
    final navigationItems = _getNavigationItems(context);
    return navigationItems[_currentIndex].label;
  }

  /// Refresh current page content
  void _refreshCurrentPage() {
    if (_currentIndex == 0) {
      // Refresh posts
      context.read<PostListBloc>().add(LoadPostsEvent());
    } else if (_currentIndex == 2) {
      // Refresh saved posts
      context.read<SavedPostsBloc>().add(RefreshSavedPostsEvent());
    }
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
        destinations: _getNavigationItems(context).asMap().entries.map((entry) {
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
                '$title ${context.l10n.featureComingSoon}',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                context.l10n.featureUnderDevelopment,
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
                      content: Text('$title ${context.l10n.featureComingSoon}'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                icon: const Icon(Icons.notifications_outlined),
                label: Text(context.l10n.notifyMe),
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
