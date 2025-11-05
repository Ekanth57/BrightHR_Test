// Toggle save post offline use case
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/post.dart';
import '../repositories/post_repository.dart';

/// Use case for toggling save/unsave state of a post for offline viewing
///
/// Checks if post is already saved, then either saves or removes it
/// Returns true if post was saved, false if it was unsaved
class ToggleSavePostUseCase implements UseCase<bool, ToggleSavePostParams> {
  final PostRepository repository;

  ToggleSavePostUseCase(this.repository);

  @override
  Future<Either<Failure, bool>> call(ToggleSavePostParams params) async {
    // Check if post is already saved
    final isAlreadySavedResult =
        await repository.isPostSavedOffline(params.post.id);

    return isAlreadySavedResult.fold(
      (failure) => Left(failure),
      (isAlreadySaved) async {
        if (isAlreadySaved) {
          // Post is saved, so unsave it
          final removeResult =
              await repository.removePostOffline(params.post.id);
          return removeResult.fold(
            (failure) => Left(failure),
            (_) => const Right(false), // false means unsaved
          );
        } else {
          // Post is not saved, so save it
          final saveResult = await repository.savePostOffline(params.post);
          return saveResult.fold(
            (failure) => Left(failure),
            (_) => const Right(true), // true means saved
          );
        }
      },
    );
  }
}

/// Parameters for ToggleSavePostUseCase containing the post to toggle
class ToggleSavePostParams {
  final Post post;

  ToggleSavePostParams({required this.post});
}
