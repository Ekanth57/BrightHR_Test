part of 'post_list_bloc.dart';

/// Base class for all PostListBloc states
abstract class PostListState extends Equatable {
  const PostListState();

  @override
  List<Object> get props => [];
}

/// Initial state when the BLoC is first created
///
/// This is the default state before any events are processed
class PostListInitial extends PostListState {}

/// State indicating that posts are currently being loaded
///
/// UI should show a loading indicator when in this state
class PostListLoading extends PostListState {}

/// State indicating that posts have been successfully loaded
///
/// Contains the list of posts to display in the UI
class PostListLoaded extends PostListState {
  final List<Post> posts;

  const PostListLoaded({required this.posts});

  @override
  List<Object> get props => [posts];
}

/// State indicating that an error occurred while loading posts
///
/// Contains an error message to display to the user
class PostListError extends PostListState {
  final String message;

  const PostListError({required this.message});

  @override
  List<Object> get props => [message];
}
