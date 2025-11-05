part of 'save_post_bloc.dart';

/// Base class for all SavePostBloc states
abstract class SavePostState extends Equatable {
  const SavePostState();

  @override
  List<Object> get props => [];
}

/// Initial state when the BLoC is first created
class SavePostInitial extends SavePostState {}

/// State indicating that save/unsave operation is in progress
class SavePostLoading extends SavePostState {}

/// State indicating that a post has been successfully saved
class SavePostSaved extends SavePostState {
  final Post post;

  const SavePostSaved({required this.post});

  @override
  List<Object> get props => [post];
}

/// State indicating that a post has been successfully unsaved
class SavePostUnsaved extends SavePostState {
  final Post post;

  const SavePostUnsaved({required this.post});

  @override
  List<Object> get props => [post];
}

/// State indicating the initial check result without user action
class SavePostChecked extends SavePostState {
  final Post post;
  final bool isSaved;

  const SavePostChecked({required this.post, required this.isSaved});

  @override
  List<Object> get props => [post, isSaved];
}

/// State indicating that an error occurred during save/unsave operation
class SavePostError extends SavePostState {
  final String message;
  final Post post;

  const SavePostError({required this.message, required this.post});

  @override
  List<Object> get props => [message, post];
}
