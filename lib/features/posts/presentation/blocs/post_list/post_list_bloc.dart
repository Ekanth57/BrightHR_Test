// Post list BLoC - State management for posts list
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:tech_task/core/error/failures.dart';
import 'package:tech_task/core/usecase/usecase.dart';
import 'package:tech_task/features/posts/domain/entities/post.dart';
import 'package:tech_task/features/posts/domain/usecases/get_posts.dart';

part 'post_list_event.dart';
part 'post_list_state.dart';

/// BLoC for managing the posts list state and events
///
/// Handles loading posts from the repository and managing
/// loading, success, and error states for the UI
class PostListBloc extends Bloc<PostListEvent, PostListState> {
  final GetPostsUseCase getPostsUseCase;

  PostListBloc({required this.getPostsUseCase}) : super(PostListInitial()) {
    on<LoadPostsEvent>(_onLoadPosts);
  }

  /// Handles the LoadPostsEvent by calling the GetPostsUseCase
  ///
  /// Emits [PostListLoading] while loading, then either
  /// [PostListLoaded] on success or [PostListError] on failure
  Future<void> _onLoadPosts(
    LoadPostsEvent event,
    Emitter<PostListState> emit,
  ) async {
    emit(PostListLoading());

    final result = await getPostsUseCase(NoParams());

    result.fold(
      (failure) => emit(PostListError(message: _mapFailureToMessage(failure))),
      (posts) => emit(PostListLoaded(posts: posts)),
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
