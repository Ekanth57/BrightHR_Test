// Saved posts states
import 'package:equatable/equatable.dart';
import '../../../domain/entities/post.dart';

abstract class SavedPostsState extends Equatable {
  const SavedPostsState();

  @override
  List<Object> get props => [];
}

/// Initial state
class SavedPostsInitial extends SavedPostsState {}

/// Loading state
class SavedPostsLoading extends SavedPostsState {}

/// Loaded state with posts
class SavedPostsLoaded extends SavedPostsState {
  final List<Post> posts;

  const SavedPostsLoaded({required this.posts});

  @override
  List<Object> get props => [posts];
}

/// Error state
class SavedPostsError extends SavedPostsState {
  final String message;

  const SavedPostsError({required this.message});

  @override
  List<Object> get props => [message];
}

/// Empty state (no saved posts)
class SavedPostsEmpty extends SavedPostsState {}
