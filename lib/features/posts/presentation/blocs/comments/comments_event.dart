part of 'comments_bloc.dart';

/// Base class for all CommentsBloc events
abstract class CommentsEvent extends Equatable {
  const CommentsEvent();

  @override
  List<Object> get props => [];
}

/// Event to trigger loading of comments for a specific post
class LoadCommentsEvent extends CommentsEvent {
  final int postId;

  const LoadCommentsEvent({required this.postId});

  @override
  List<Object> get props => [postId];
}
