// Saved posts events
import 'package:equatable/equatable.dart';

abstract class SavedPostsEvent extends Equatable {
  const SavedPostsEvent();

  @override
  List<Object> get props => [];
}

/// Event to load all saved posts
class LoadSavedPostsEvent extends SavedPostsEvent {}

/// Event to refresh saved posts
class RefreshSavedPostsEvent extends SavedPostsEvent {}
