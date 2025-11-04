import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/post.dart';
import '../../domain/entities/comment.dart';
import '../../domain/repositories/post_repository.dart';
import '../datasources/remote/post_remote_datasource.dart';
import '../datasources/local/post_local_datasource.dart';
import '../models/post_model.dart';
import '../models/comment_model.dart';

// Implementation of PostRepository that combines remote and local data sources
class PostRepositoryImpl implements PostRepository {
  final PostRemoteDataSource remoteDataSource;
  final PostLocalDataSource localDataSource;

  PostRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, List<Post>>> getPosts() async {
    try {
      // Fetch posts from remote API
      final remotePosts = await remoteDataSource.getPosts();
      return Right(remotePosts);
    } catch (e) {
      // Return network failure if API call fails
      return Left(NetworkFailure('Failed to fetch posts: $e'));
    }
  }

  @override
  Future<Either<Failure, Post>> getPost(int id) async {
    try {
      // Fetch single post from remote API
      final post = await remoteDataSource.getPost(id);
      return Right(post);
    } catch (e) {
      // Return network failure if API call fails
      return Left(NetworkFailure('Failed to fetch post: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Comment>>> getComments(int postId) async {
    try {
      // Fetch comments from remote API
      final comments = await remoteDataSource.getComments(postId);
      return Right(comments);
    } catch (e) {
      // Return network failure if API call fails
      return Left(NetworkFailure('Failed to fetch comments: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> savePostOffline(Post post) async {
    try {
      // Convert Post entity to PostModel for storage
      final postModel = PostModel.fromEntity(post);
      await localDataSource.savePost(postModel);
      return const Right(null);
    } catch (e) {
      // Return cache failure if save fails
      return Left(CacheFailure('Failed to save post offline: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> removePostOffline(int postId) async {
    try {
      // Remove post from local storage
      await localDataSource.removePost(postId);
      return const Right(null);
    } catch (e) {
      // Return cache failure if removal fails
      return Left(CacheFailure('Failed to remove offline post: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Post>>> getOfflinePosts() async {
    try {
      // Get offline posts from local storage
      final offlinePosts = await localDataSource.getOfflinePosts();
      return Right(offlinePosts);
    } catch (e) {
      // Return cache failure if retrieval fails
      return Left(CacheFailure('Failed to get offline posts: $e'));
    }
  }

  @override
  Future<Either<Failure, bool>> isPostSavedOffline(int postId) async {
    try {
      // Check if post is saved locally
      final isSaved = await localDataSource.isPostSaved(postId);
      return Right(isSaved);
    } catch (e) {
      // Return cache failure if check fails
      return Left(CacheFailure('Failed to check if post is saved: $e'));
    }
  }

  @override
  Future<Either<Failure, int>> getOfflinePostsCount() async {
    try {
      // Get count of offline posts for badge
      final count = await localDataSource.getOfflinePostsCount();
      return Right(count);
    } catch (e) {
      // Return cache failure if count fails
      return Left(CacheFailure('Failed to get offline posts count: $e'));
    }
  }
}
