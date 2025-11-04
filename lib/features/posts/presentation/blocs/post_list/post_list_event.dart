part of 'post_list_bloc.dart';

/// Base class for all PostListBloc events
abstract class PostListEvent extends Equatable {
  const PostListEvent();

  @override
  List<Object> get props => [];
}

/// Event to trigger loading of posts from the repository
///
/// When this event is dispatched, the BLoC will call the GetPostsUseCase
/// to fetch posts and update the state accordingly
class LoadPostsEvent extends PostListEvent {}
