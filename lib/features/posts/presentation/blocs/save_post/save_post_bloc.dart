// Save Post BLoC - State management for saving/unsaving posts offline
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:tech_task/core/error/failures.dart';
import 'package:tech_task/features/posts/domain/entities/post.dart';
import 'package:tech_task/features/posts/domain/usecases/toggle_save_post.dart';
import 'package:tech_task/features/posts/domain/usecases/check_post_saved.dart';

part 'save_post_event.dart';
part 'save_post_state.dart';

/// BLoC for managing save/unsave operations for posts
///
/// Handles toggling save state and manages loading, success, and error states
class SavePostBloc extends Bloc<SavePostEvent, SavePostState> {
  final ToggleSavePostUseCase toggleSavePostUseCase;
  final CheckPostSavedUseCase checkPostSavedUseCase;

  SavePostBloc({
    required this.toggleSavePostUseCase,
    required this.checkPostSavedUseCase,
  }) : super(SavePostInitial()) {
    on<ToggleSavePostEvent>(_onToggleSavePost);
    on<CheckPostSavedEvent>(_onCheckPostSaved);
  }

  /// Handles the ToggleSavePostEvent by calling the ToggleSavePostUseCase
  ///
  /// Emits [SavePostLoading] while processing, then either
  /// [SavePostSaved]/[SavePostUnsaved] on success or [SavePostError] on failure
  Future<void> _onToggleSavePost(
    ToggleSavePostEvent event,
    Emitter<SavePostState> emit,
  ) async {
    emit(SavePostLoading());

    final result = await toggleSavePostUseCase(
      ToggleSavePostParams(post: event.post),
    );

    result.fold(
      (failure) => emit(SavePostError(
        message: _mapFailureToMessage(failure),
        post: event.post,
      )),
      (isSaved) => emit(
        isSaved
            ? SavePostSaved(post: event.post)
            : SavePostUnsaved(post: event.post),
      ),
    );
  }

  /// Handles the CheckPostSavedEvent by checking if the post is saved offline
  ///
  /// Emits [SavePostChecked] with the current saved status or [SavePostError] on failure
  Future<void> _onCheckPostSaved(
    CheckPostSavedEvent event,
    Emitter<SavePostState> emit,
  ) async {
    final result = await checkPostSavedUseCase(
      CheckPostSavedParams(post: event.post),
    );

    result.fold(
      (failure) => emit(SavePostError(
        message: _mapFailureToMessage(failure),
        post: event.post,
      )),
      (isSaved) => emit(SavePostChecked(
        post: event.post,
        isSaved: isSaved,
      )),
    );
  }

  /// Maps different failure types to user-friendly error messages
  String _mapFailureToMessage(Failure failure) {
    if (failure is NetworkFailure) return failure.message;
    if (failure is ServerFailure) return failure.message;
    if (failure is CacheFailure) return failure.message;
    return 'An unexpected error occurred';
  }
}
