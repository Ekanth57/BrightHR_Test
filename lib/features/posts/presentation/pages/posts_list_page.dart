// Posts list page - Displays list of posts with modern UI
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tech_task/features/posts/domain/entities/post.dart';
import 'package:tech_task/features/posts/presentation/blocs/post_list/post_list_bloc.dart';
import 'package:tech_task/features/posts/presentation/blocs/comments/comments_bloc.dart';
import 'package:tech_task/features/posts/presentation/blocs/save_post/save_post_bloc.dart';
import 'package:tech_task/features/posts/presentation/blocs/saved_posts/saved_posts_bloc.dart';
import 'package:tech_task/features/posts/presentation/blocs/saved_posts/saved_posts_state.dart';
import 'package:tech_task/features/posts/presentation/blocs/saved_posts/saved_posts_event.dart';
import 'package:tech_task/features/posts/presentation/blocs/offline_counter/offline_counter_bloc.dart';
import 'package:tech_task/features/posts/presentation/pages/post_detail_page.dart';
import 'package:tech_task/core/localization/l10n.dart';

/// Main posts list page showing all posts from JSONPlaceholder API
///
/// Features:
/// - Pull-to-refresh functionality
/// - Loading states with shimmer effect
/// - Error handling with retry option
/// - Modern Material Design 3 UI
/// - Navigation to post details
class PostsListPage extends StatefulWidget {
  final bool showAppBar;

  const PostsListPage({super.key, this.showAppBar = true});

  @override
  State<PostsListPage> createState() => _PostsListPageState();
}

class _PostsListPageState extends State<PostsListPage> {
  @override
  void initState() {
    super.initState();
    // Load posts when page initializes
    context.read<PostListBloc>().add(LoadPostsEvent());
    // Load saved posts to determine saved status
    context.read<SavedPostsBloc>().add(LoadSavedPostsEvent());
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<SavePostBloc, SavePostState>(
          listener: (context, state) {
            // Update offline counter when posts are saved/unsaved
            if (state is SavePostSaved) {
              context
                  .read<OfflineCounterBloc>()
                  .add(IncrementOfflineCountEvent());
              // Refresh saved posts list to update UI
              context.read<SavedPostsBloc>().add(RefreshSavedPostsEvent());
            } else if (state is SavePostUnsaved) {
              context
                  .read<OfflineCounterBloc>()
                  .add(DecrementOfflineCountEvent());
              // Refresh saved posts list to update UI
              context.read<SavedPostsBloc>().add(RefreshSavedPostsEvent());
            }
          },
        ),
        BlocListener<PostListBloc, PostListState>(
          listener: (context, state) {
            // No special handling needed for post loading
          },
        ),
      ],
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: widget.showAppBar
            ? AppBar(
                title: Text(
                  context.l10n.postsTitle,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                backgroundColor: Theme.of(context).colorScheme.surface,
                elevation: 0,
                centerTitle: false,
                actions: [
                  IconButton(
                    onPressed: () => _refreshPosts(),
                    icon: const Icon(Icons.refresh_rounded),
                    tooltip: context.l10n.refreshPosts,
                  ),
                ],
              )
            : null,
        body: BlocBuilder<PostListBloc, PostListState>(
          builder: (context, state) {
            return RefreshIndicator(
              onRefresh: _refreshPosts,
              child: _buildBody(state),
            );
          },
        ),
      ),
    );
  }

  /// Builds the main body content based on current state
  Widget _buildBody(PostListState state) {
    if (state is PostListLoading) {
      return _buildLoadingState();
    } else if (state is PostListLoaded) {
      return _buildLoadedState(state.posts);
    } else if (state is PostListError) {
      return _buildErrorState(state.message);
    } else {
      return _buildInitialState();
    }
  }

  /// Loading state with shimmer effect
  Widget _buildLoadingState() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 6,
      itemBuilder: (context, index) => _buildShimmerCard(),
    );
  }

  /// Successfully loaded posts list
  Widget _buildLoadedState(List<Post> posts) {
    if (posts.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: posts.length,
      itemBuilder: (context, index) {
        final post = posts[index];
        return _buildPostCard(post);
      },
    );
  }

  /// Error state with retry option
  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 64,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              context.l10n.errorSomethingWrong,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _refreshPosts,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(context.l10n.tryAgain),
            ),
          ],
        ),
      ),
    );
  }

  /// Initial state
  Widget _buildInitialState() {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }

  /// Empty state when no posts are available
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              context.l10n.noPostsFound,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.pullToRefresh,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  /// Individual post card widget
  Widget _buildPostCard(Post post) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outlineVariant,
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: () => _navigateToPostDetail(post),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Post header with user ID and save button
              Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor:
                        Theme.of(context).colorScheme.primaryContainer,
                    child: Text(
                      '${post.userId}',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      context.l10n.userLabel(post.userId),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ),
                  // Save/Unsave button - Use SavedPostsBloc to determine saved state
                  BlocBuilder<SavedPostsBloc, SavedPostsState>(
                    builder: (context, savedPostsState) {
                      bool isSaved = false;

                      // Check if this post is in the saved posts list
                      if (savedPostsState is SavedPostsLoaded) {
                        isSaved = savedPostsState.posts
                            .any((savedPost) => savedPost.id == post.id);
                      }

                      return IconButton(
                        onPressed: () => _toggleSavePost(post),
                        icon: Icon(
                          isSaved
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          color: isSaved
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        tooltip: isSaved
                            ? context.l10n.unsavePost
                            : context.l10n.savePost,
                        visualDensity: VisualDensity.compact,
                      );
                    },
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: 12),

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
            ],
          ),
        ),
      ),
    );
  }

  /// Shimmer loading card for loading state
  Widget _buildShimmerCard() {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outlineVariant,
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor:
                      Theme.of(context).colorScheme.surfaceContainerHighest,
                ),
                const SizedBox(width: 12),
                Container(
                  width: 60,
                  height: 12,
                  decoration: BoxDecoration(
                    color:
                        Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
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
              width: MediaQuery.of(context).size.width * 0.7,
              height: 16,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              height: 12,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: MediaQuery.of(context).size.width * 0.8,
              height: 12,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Toggle save/unsave state of a post
  void _toggleSavePost(Post post) {
    context.read<SavePostBloc>().add(ToggleSavePostEvent(post: post));
  }

  /// Refresh posts by dispatching LoadPostsEvent
  Future<void> _refreshPosts() async {
    context.read<PostListBloc>().add(LoadPostsEvent());
  }

  /// Navigate to post detail page
  void _navigateToPostDetail(Post post) {
    // Get the existing BLoCs from the parent context
    final savePostBloc = context.read<SavePostBloc>();
    final offlineCounterBloc = context.read<OfflineCounterBloc>();
    final commentsBloc = context.read<CommentsBloc>();

    // Trigger comments loading for the specific post
    commentsBloc.add(LoadCommentsEvent(postId: post.id));

    Navigator.of(context).push(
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
    );
  }
}
