part of 'comments_bloc.dart';

/// Base class for all CommentsBloc states
abstract class CommentsState extends Equatable {
  const CommentsState();

  @override
  List<Object> get props => [];
}

/// Initial state when the BLoC is first created
class CommentsInitial extends CommentsState {}

/// State indicating that comments are currently being loaded
class CommentsLoading extends CommentsState {}

/// State indicating that comments have been successfully loaded
class CommentsLoaded extends CommentsState {
  final List<Comment> comments;

  const CommentsLoaded({required this.comments});

  @override
  List<Object> get props => [comments];
}

/// State indicating that an error occurred while loading comments
class CommentsError extends CommentsState {
  final String message;

  const CommentsError({required this.message});

  @override
  List<Object> get props => [message];
}
