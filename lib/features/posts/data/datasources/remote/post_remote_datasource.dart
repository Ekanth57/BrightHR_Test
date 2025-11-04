import 'package:dio/dio.dart';
import '../../models/post_model.dart';
import '../../models/comment_model.dart';

// Abstract interface for remote data source
abstract class PostRemoteDataSource {
  Future<List<PostModel>> getPosts();
  Future<PostModel> getPost(int id);
  Future<List<CommentModel>> getComments(int postId);
}

// Implementation of remote data source using Dio HTTP client
class PostRemoteDataSourceImpl implements PostRemoteDataSource {
  final Dio dio;

  PostRemoteDataSourceImpl(this.dio);

  @override
  Future<List<PostModel>> getPosts() async {
    try {
      final response = await dio.get('/posts');
      final List<dynamic> data = response.data;
      return data.map((json) => PostModel.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to fetch posts: $e');
    }
  }

  @override
  Future<PostModel> getPost(int id) async {
    try {
      final response = await dio.get('/posts/$id');
      return PostModel.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to fetch post: $e');
    }
  }

  @override
  Future<List<CommentModel>> getComments(int postId) async {
    try {
      final response = await dio.get('/posts/$postId/comments');
      final List<dynamic> data = response.data;
      return data.map((json) => CommentModel.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to fetch comments: $e');
    }
  }
}
