import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/post.dart';
import '../entities/comment.dart';

// Repository interface for posts - defines what operations are available
abstract class PostRepository {
  // Get all posts from API
  Future<Either<Failure, List<Post>>> getPosts();

  // Get single post by ID
  Future<Either<Failure, Post>> getPost(int id);

  // Get comments for a specific post
  Future<Either<Failure, List<Comment>>> getComments(int postId);

  // Save post for offline reading
  Future<Either<Failure, void>> savePostOffline(Post post);

  // Remove post from offline storage
  Future<Either<Failure, void>> removePostOffline(int postId);

  // Get all offline saved posts
  Future<Either<Failure, List<Post>>> getOfflinePosts();

  // Check if post is saved offline
  Future<Either<Failure, bool>> isPostSavedOffline(int postId);

  // Get count of offline posts for badge
  Future<Either<Failure, int>> getOfflinePostsCount();
}
