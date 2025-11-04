// Get comments use case
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/comment.dart';
import '../repositories/post_repository.dart';

/// Use case for getting comments for a specific post
///
/// Takes a post ID as parameter and returns a list of comments
/// or a failure if the operation fails
class GetCommentsUseCase implements UseCase<List<Comment>, GetCommentsParams> {
  final PostRepository repository;

  GetCommentsUseCase(this.repository);

  @override
  Future<Either<Failure, List<Comment>>> call(GetCommentsParams params) async {
    return await repository.getComments(params.postId);
  }
}

/// Parameters for GetCommentsUseCase containing the post ID
class GetCommentsParams {
  final int postId;

  GetCommentsParams({required this.postId});
}
