// Use case for checking if a post is saved offline
import 'package:fpdart/fpdart.dart';
import 'package:tech_task/core/error/failures.dart';
import 'package:tech_task/core/usecase/usecase.dart';
import '../entities/post.dart';
import '../repositories/post_repository.dart';

/// Use case for checking if a post is saved offline
///
/// Returns true if the post is saved offline, false otherwise
class CheckPostSavedUseCase implements UseCase<bool, CheckPostSavedParams> {
  final PostRepository repository;

  CheckPostSavedUseCase(this.repository);

  @override
  Future<Either<Failure, bool>> call(CheckPostSavedParams params) async {
    return await repository.isPostSavedOffline(params.post.id);
  }
}

/// Parameters for checking if a post is saved
class CheckPostSavedParams {
  final Post post;

  CheckPostSavedParams({required this.post});
}
