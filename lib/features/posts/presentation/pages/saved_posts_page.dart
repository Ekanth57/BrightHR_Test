// Saved posts page - Shows all saved posts for offline reading
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tech_task/features/posts/domain/entities/post.dart';
import 'package:tech_task/features/posts/presentation/blocs/saved_posts/saved_posts_bloc.dart';
import 'package:tech_task/features/posts/presentation/blocs/saved_posts/saved_posts_state.dart';
import 'package:tech_task/features/posts/presentation/blocs/saved_posts/saved_posts_event.dart';
import 'package:tech_task/features/posts/presentation/blocs/comments/comments_bloc.dart';
import 'package:tech_task/features/posts/presentation/blocs/offline_counter/offline_counter_bloc.dart';
import 'package:tech_task/features/posts/presentation/blocs/save_post/save_post_bloc.dart';
import 'package:tech_task/features/posts/presentation/pages/post_detail_page.dart';
import 'package:tech_task/core/localization/l10n.dart';

/// Page displaying all saved posts for offline reading
///
/// Features:
/// - Shows all posts saved for offline reading
/// - Pull-to-refresh functionality
/// - Empty state when no posts are saved
/// - Navigation to post details
/// - Modern Material Design 3 UI
class SavedPostsPage extends StatefulWidget {
  final VoidCallback? onNavigateToPostsTab;
  final bool showAppBar;

  const SavedPostsPage({
    super.key,
    this.onNavigateToPostsTab,
    this.showAppBar = true,
  });

  @override
  State<SavedPostsPage> createState() => _SavedPostsPageState();
}

class _SavedPostsPageState extends State<SavedPostsPage> {
  @override
  void initState() {
    super.initState();
    // Load saved posts when page initializes
    context.read<SavedPostsBloc>().add(LoadSavedPostsEvent());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<OfflineCounterBloc, OfflineCounterState>(
      listener: (context, state) {
        // Refresh saved posts when offline counter changes
        // This happens when posts are saved/unsaved from other pages
        _refreshSavedPosts();
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: widget.showAppBar
            ? AppBar(
                title: Text(
                  context.l10n.savedPostsTitle,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                backgroundColor: Theme.of(context).colorScheme.surface,
                elevation: 0,
                centerTitle: false,
                actions: [
                  IconButton(
                    onPressed: () => _refreshSavedPosts(),
                    icon: const Icon(Icons.refresh_rounded),
                    tooltip: context.l10n.refreshSavedPosts,
                  ),
                ],
              )
            : null,
        body: BlocBuilder<SavedPostsBloc, SavedPostsState>(
          builder: (context, state) {
            if (state is SavedPostsLoading) {
              return _buildLoadingState();
            } else if (state is SavedPostsLoaded) {
              return _buildLoadedState(state.posts);
            } else if (state is SavedPostsEmpty) {
              return _buildEmptyState();
            } else if (state is SavedPostsError) {
              return _buildErrorState(state.message);
            } else {
              return _buildEmptyState();
            }
          },
        ),
      ),
    );
  }

  /// Build loading state with shimmer effect
  Widget _buildLoadingState() {
    return RefreshIndicator(
      onRefresh: () async => _refreshSavedPosts(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 5, // Show 5 shimmer items
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: _buildPostShimmer(),
        ),
      ),
    );
  }

  /// Build loaded state with saved posts
  Widget _buildLoadedState(List<Post> posts) {
    return RefreshIndicator(
      onRefresh: () async => _refreshSavedPosts(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: posts.length,
        itemBuilder: (context, index) {
          final post = posts[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _buildPostCard(post),
          );
        },
      ),
    );
  }

  /// Build empty state
  Widget _buildEmptyState() {
    return RefreshIndicator(
      onRefresh: () async => _refreshSavedPosts(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Container(
          constraints: BoxConstraints(
            minHeight: MediaQuery.of(context).size.height * 0.6,
          ),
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
                  Icons.bookmark_border_rounded,
                  size: 64,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                context.l10n.noSavedPosts,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                context.l10n.noSavedPostsDescription,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton.tonalIcon(
                onPressed: widget.onNavigateToPostsTab,
                icon: const Icon(Icons.article_outlined),
                label: Text(context.l10n.browsePosts),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build error state
  Widget _buildErrorState(String message) {
    return RefreshIndicator(
      onRefresh: () async => _refreshSavedPosts(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Container(
          constraints: BoxConstraints(
            minHeight: MediaQuery.of(context).size.height * 0.6,
          ),
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 64,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 24),
              Text(
                context.l10n.errorLoadingSavedPosts,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => _refreshSavedPosts(),
                icon: const Icon(Icons.refresh_rounded),
                label: Text(context.l10n.tryAgain),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build post card widget
  Widget _buildPostCard(Post post) {
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: () => _navigateToPostDetail(post),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Post header with user info and saved indicator
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor:
                        Theme.of(context).colorScheme.primaryContainer,
                    child: Text(
                      '${post.userId}',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.userLabel(post.userId),
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                        Text(
                          context.l10n.postNumber(post.id),
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  // Saved indicator
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .primaryContainer
                          .withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.bookmark_rounded,
                          size: 16,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          context.l10n.saved,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Post title
              Text(
                post.title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),

              // Post body preview
              Text(
                post.body,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      height: 1.4,
                    ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 16),

              // Post actions
              Row(
                children: [
                  Icon(
                    Icons.offline_bolt_rounded,
                    size: 16,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Available offline',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build shimmer loading effect
  Widget _buildPostShimmer() {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor:
                      Theme.of(context).colorScheme.surfaceContainerHighest,
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 80,
                      height: 14,
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 60,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              height: 16,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: MediaQuery.of(context).size.width * 0.8,
              height: 16,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              height: 14,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(7),
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: MediaQuery.of(context).size.width * 0.6,
              height: 14,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Navigate to post detail page
  void _navigateToPostDetail(Post post) {
    // Get the existing BLoCs from the parent context
    final savePostBloc = context.read<SavePostBloc>();
    final offlineCounterBloc = context.read<OfflineCounterBloc>();
    final commentsBloc = context.read<CommentsBloc>();

    // Trigger comments loading for the specific post
    commentsBloc.add(LoadCommentsEvent(postId: post.id));

    Navigator.of(context)
        .push(
      MaterialPageRoute(
        builder: (context) => MultiBlocProvider(
          providers: [
            // Provide the existing CommentsBloc instance
            BlocProvider<CommentsBloc>.value(
              value: commentsBloc,
            ),
            // Provide the existing SavePostBloc instance
            BlocProvider<SavePostBloc>.value(
              value: savePostBloc,
            ),
            // Provide the existing OfflineCounterBloc instance
            BlocProvider<OfflineCounterBloc>.value(
              value: offlineCounterBloc,
            ),
          ],
          child: PostDetailPage(post: post),
        ),
      ),
    )
        .then((_) {
      // Refresh saved posts when returning from detail page
      // in case the post was unsaved
      _refreshSavedPosts();
    });
  }

  /// Refresh saved posts
  void _refreshSavedPosts() {
    context.read<SavedPostsBloc>().add(RefreshSavedPostsEvent());
  }
}
