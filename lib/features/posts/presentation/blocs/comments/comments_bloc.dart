// Comments BLoC - State management for post comments
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:tech_task/core/error/failures.dart';
import 'package:tech_task/features/posts/domain/entities/comment.dart';
import 'package:tech_task/features/posts/domain/usecases/get_comments.dart';

part 'comments_event.dart';
part 'comments_state.dart';

/// BLoC for managing comments state and events
///
/// Handles loading comments for a specific post and managing
/// loading, success, and error states for the UI
class CommentsBloc extends Bloc<CommentsEvent, CommentsState> {
  final GetCommentsUseCase getCommentsUseCase;

  CommentsBloc({required this.getCommentsUseCase}) : super(CommentsInitial()) {
    on<LoadCommentsEvent>(_onLoadComments);
  }

  /// Handles the LoadCommentsEvent by calling the GetCommentsUseCase
  ///
  /// Emits [CommentsLoading] while loading, then either
  /// [CommentsLoaded] on success or [CommentsError] on failure
  Future<void> _onLoadComments(
    LoadCommentsEvent event,
    Emitter<CommentsState> emit,
  ) async {
    emit(CommentsLoading());

    final result =
        await getCommentsUseCase(GetCommentsParams(postId: event.postId));

    result.fold(
      (failure) => emit(CommentsError(message: _mapFailureToMessage(failure))),
      (comments) => emit(CommentsLoaded(comments: comments)),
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
