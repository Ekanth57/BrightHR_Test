part of 'save_post_bloc.dart';

/// Base class for all SavePostBloc events
abstract class SavePostEvent extends Equatable {
  const SavePostEvent();

  @override
  List<Object> get props => [];
}

/// Event to toggle save/unsave state of a post
class ToggleSavePostEvent extends SavePostEvent {
  final Post post;

  const ToggleSavePostEvent({required this.post});

  @override
  List<Object> get props => [post];
}

/// Event to check if a post is saved
class CheckPostSavedEvent extends SavePostEvent {
  final Post post;

  const CheckPostSavedEvent({required this.post});

  @override
  List<Object> get props => [post];
}
