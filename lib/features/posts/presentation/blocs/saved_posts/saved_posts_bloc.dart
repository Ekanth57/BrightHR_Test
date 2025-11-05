// Saved posts BLoC
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/usecases/get_saved_posts.dart';
import 'saved_posts_event.dart';
import 'saved_posts_state.dart';

/// BLoC to manage saved posts state
class SavedPostsBloc extends Bloc<SavedPostsEvent, SavedPostsState> {
  final GetSavedPostsUseCase getSavedPostsUseCase;

  SavedPostsBloc({
    required this.getSavedPostsUseCase,
  }) : super(SavedPostsInitial()) {
    on<LoadSavedPostsEvent>(_onLoadSavedPosts);
    on<RefreshSavedPostsEvent>(_onRefreshSavedPosts);
  }

  /// Handle loading saved posts
  Future<void> _onLoadSavedPosts(
    LoadSavedPostsEvent event,
    Emitter<SavedPostsState> emit,
  ) async {
    emit(SavedPostsLoading());

    final result = await getSavedPostsUseCase(NoParams());

    result.fold(
      (failure) => emit(SavedPostsError(message: failure.message)),
      (posts) {
        if (posts.isEmpty) {
          emit(SavedPostsEmpty());
        } else {
          emit(SavedPostsLoaded(posts: posts));
        }
      },
    );
  }

  /// Handle refreshing saved posts
  Future<void> _onRefreshSavedPosts(
    RefreshSavedPostsEvent event,
    Emitter<SavedPostsState> emit,
  ) async {
    // Don't emit loading state for refresh to avoid flickering
    final result = await getSavedPostsUseCase(NoParams());

    result.fold(
      (failure) => emit(SavedPostsError(message: failure.message)),
      (posts) {
        if (posts.isEmpty) {
          emit(SavedPostsEmpty());
        } else {
          emit(SavedPostsLoaded(posts: posts));
        }
      },
    );
  }
}
