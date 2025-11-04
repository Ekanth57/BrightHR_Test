// Get offline posts count use case
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/post_repository.dart';

/// Use case for getting the count of offline saved posts
///
/// This is used for the badge counter in the navigation
/// Returns the number of posts saved for offline viewing
class GetOfflineCountUseCase implements UseCase<int, NoParams> {
  final PostRepository repository;

  GetOfflineCountUseCase(this.repository);

  @override
  Future<Either<Failure, int>> call(NoParams params) async {
    return await repository.getOfflinePostsCount();
  }
}
