// Get saved posts use case
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/post.dart';
import '../repositories/post_repository.dart';

/// Use case for getting all saved posts for offline viewing
class GetSavedPostsUseCase implements UseCase<List<Post>, NoParams> {
  final PostRepository repository;

  GetSavedPostsUseCase(this.repository);

  @override
  Future<Either<Failure, List<Post>>> call(NoParams params) async {
    return await repository.getOfflinePosts();
  }
}
