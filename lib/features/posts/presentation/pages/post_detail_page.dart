// Post detail page - Shows full post content and comments
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tech_task/features/posts/domain/entities/post.dart';
import 'package:tech_task/features/posts/domain/entities/comment.dart';
import 'package:tech_task/features/posts/presentation/blocs/comments/comments_bloc.dart';
import 'package:tech_task/features/posts/presentation/blocs/save_post/save_post_bloc.dart';
import 'package:tech_task/features/posts/presentation/blocs/offline_counter/offline_counter_bloc.dart';
import 'package:tech_task/core/localization/l10n.dart';

/// Detailed view of a specific post
///
/// Features:
/// - Full post content display
/// - Modern Material Design 3 UI
/// - Real comments with BlocBuilder integration
/// - Share functionality
/// - Beautiful typography and spacing
class PostDetailPage extends StatefulWidget {
  final Post post;

  const PostDetailPage({
    super.key,
    required this.post,
  });

  @override
  State<PostDetailPage> createState() => _PostDetailPageState();
}

class _PostDetailPageState extends State<PostDetailPage> {
  @override
  void initState() {
    super.initState();
    // Check if post is saved offline
    context.read<SavePostBloc>().add(CheckPostSavedEvent(post: widget.post));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SavePostBloc, SavePostState>(
      listener: (context, state) {
        if (state is SavePostSaved) {
          // Update offline counter when post is saved
          context.read<OfflineCounterBloc>().add(IncrementOfflineCountEvent());
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.postSavedOffline),
              backgroundColor: Theme.of(context).colorScheme.primary,
              behavior: SnackBarBehavior.floating,
            ),
          );
        } else if (state is SavePostUnsaved) {
          // Update offline counter when post is unsaved
          context.read<OfflineCounterBloc>().add(DecrementOfflineCountEvent());
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.postRemovedFromSaved),
              behavior: SnackBarBehavior.floating,
            ),
          );
        } else if (state is SavePostError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Theme.of(context).colorScheme.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        // SavePostChecked state is ignored here - no snackbar for initial checks
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: AppBar(
          backgroundColor: Theme.of(context).colorScheme.surface,
          elevation: 0,
          leading: IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          actions: [
            IconButton(
              onPressed: () => _sharePost(context),
              icon: const Icon(Icons.share_rounded),
              tooltip: context.l10n.sharePost,
            ),
            IconButton(
              onPressed: () => _showMoreOptions(context),
              icon: const Icon(Icons.more_vert_rounded),
              tooltip: context.l10n.moreOptions,
            ),
          ],
        ),
        body: SingleChildScrollView(
          child: Column(
            children: [
              _buildPostContent(context),
              _buildCommentsSection(context),
            ],
          ),
        ),
      ),
    );
  }

  /// Main post content section
  Widget _buildPostContent(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Author info
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Text(
                  '${widget.post.userId}',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.userLabel(widget.post.userId),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    Text(
                      context.l10n.postNumber(widget.post.id),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Post title
          Text(
            widget.post.title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
          ),
          const SizedBox(height: 16),

          // Post body
          Text(
            widget.post.body,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  height: 1.6,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 24),

          // Post actions
          Row(
            children: [
              _buildActionChip(
                context,
                icon: Icons.favorite_border_rounded,
                label: context.l10n.like,
                onTap: () => _showFeatureComingSoon(context, context.l10n.like),
              ),
              const SizedBox(width: 12),
              BlocBuilder<SavePostBloc, SavePostState>(
                builder: (context, state) {
                  bool isSaved = state is SavePostSaved ||
                      (state is SavePostChecked && state.isSaved);
                  bool isLoading = state is SavePostLoading;

                  return _buildActionChip(
                    context,
                    icon: isSaved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    label: isSaved ? context.l10n.saved : context.l10n.save,
                    onTap: isLoading ? null : () => _toggleSavePost(context),
                    isLoading: isLoading,
                  );
                },
              ),
              const SizedBox(width: 12),
              _buildActionChip(
                context,
                icon: Icons.share_rounded,
                label: context.l10n.share,
                onTap: () => _sharePost(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Comments section placeholder
  Widget _buildCommentsSection(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.comment_rounded,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 12),
              Text(
                context.l10n.comments,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Real comments using BlocBuilder
          BlocBuilder<CommentsBloc, CommentsState>(
            builder: (context, state) {
              if (state is CommentsLoading) {
                return _buildCommentsLoading(context);
              } else if (state is CommentsLoaded) {
                return _buildCommentsLoaded(context, state.comments);
              } else if (state is CommentsError) {
                return _buildCommentsError(context, state.message);
              } else {
                return _buildCommentsEmpty(context);
              }
            },
          ),

          const SizedBox(height: 16),

          // Load more comments
          Center(
            child: TextButton.icon(
              onPressed: () =>
                  _showFeatureComingSoon(context, context.l10n.loadComments),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Load more comments'),
            ),
          ),
        ],
      ),
    );
  }

  /// Build loading state for comments
  Widget _buildCommentsLoading(BuildContext context) {
    return Column(
      children: List.generate(
        3,
        (index) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _buildCommentShimmer(context),
        ),
      ),
    );
  }

  /// Build loaded state for comments
  Widget _buildCommentsLoaded(BuildContext context, List<Comment> comments) {
    if (comments.isEmpty) {
      return _buildCommentsEmpty(context);
    }

    return Column(
      children: comments
          .map(
            (comment) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildRealComment(context, comment),
            ),
          )
          .toList(),
    );
  }

  /// Build error state for comments
  Widget _buildCommentsError(BuildContext context, String message) {
    return Center(
      child: Column(
        children: [
          Icon(
            Icons.error_outline_rounded,
            color: Theme.of(context).colorScheme.error,
            size: 32,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => context.read<CommentsBloc>().add(
                  LoadCommentsEvent(postId: widget.post.id),
                ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  /// Build empty state for comments
  Widget _buildCommentsEmpty(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Icon(
            Icons.chat_bubble_outline_rounded,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            size: 32,
          ),
          const SizedBox(height: 8),
          Text(
            'No comments yet',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'Be the first to comment!',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }

  /// Build shimmer loading for comments
  Widget _buildCommentShimmer(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context)
              .colorScheme
              .outlineVariant
              .withValues(alpha: 0.5),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor:
                    Theme.of(context).colorScheme.surfaceContainerHighest,
              ),
              const SizedBox(width: 8),
              Container(
                width: 60,
                height: 12,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ],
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
            width: MediaQuery.of(context).size.width * 0.7,
            height: 12,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ],
      ),
    );
  }

  /// Build real comment widget
  Widget _buildRealComment(BuildContext context, Comment comment) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context)
              .colorScheme
              .outlineVariant
              .withValues(alpha: 0.5),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor:
                    Theme.of(context).colorScheme.secondaryContainer,
                child: Text(
                  comment.email[0].toUpperCase(),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSecondaryContainer,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      comment.name,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      comment.email,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            comment.body,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  height: 1.4,
                ),
          ),
        ],
      ),
    );
  }

  /// Action chip widget
  Widget _buildActionChip(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback? onTap,
    bool isLoading = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Theme.of(context)
              .colorScheme
              .primaryContainer
              .withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isLoading)
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Theme.of(context).colorScheme.primary,
                ),
              )
            else
              Icon(
                icon,
                size: 18,
                color: Theme.of(context).colorScheme.primary,
              ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Toggle save/unsave post
  void _toggleSavePost(BuildContext context) {
    context.read<SavePostBloc>().add(ToggleSavePostEvent(post: widget.post));
  }

  /// Share post functionality
  void _sharePost(BuildContext context) {
    // In a real app, this would use the share package
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sharing: ${widget.post.title}'),
        action: SnackBarAction(
          label: 'OK',
          onPressed: () {},
        ),
      ),
    );
  }

  /// Show more options
  void _showMoreOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .onSurfaceVariant
                    .withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.report_outlined),
              title: const Text('Report post'),
              onTap: () {
                Navigator.pop(context);
                _showFeatureComingSoon(context, 'Report');
              },
            ),
            ListTile(
              leading: const Icon(Icons.block_outlined),
              title: const Text('Block user'),
              onTap: () {
                Navigator.pop(context);
                _showFeatureComingSoon(context, 'Block User');
              },
            ),
            ListTile(
              leading: const Icon(Icons.copy_outlined),
              title: const Text('Copy link'),
              onTap: () {
                Navigator.pop(context);
                _showFeatureComingSoon(context, 'Copy Link');
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Show feature coming soon dialog
  void _showFeatureComingSoon(BuildContext context, String feature) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(
          Icons.construction_rounded,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: Text('$feature Coming Soon'),
        content: Text(
            'The $feature feature is under development and will be available in a future update.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }
}
