import 'package:hive_flutter/hive_flutter.dart';
import '../../models/post_model.dart';

// Abstract interface for local data source (offline storage)
abstract class PostLocalDataSource {
  Future<void> savePost(PostModel post);
  Future<void> removePost(int postId);
  Future<List<PostModel>> getOfflinePosts();
  Future<bool> isPostSaved(int postId);
  Future<int> getOfflinePostsCount();
  Future<void> clearAllPosts();
}

// Implementation of local data source using Hive for offline storage
class PostLocalDataSourceImpl implements PostLocalDataSource {
  static const String _boxName = 'offline_posts';
  late Box<Map<dynamic, dynamic>> _box;

  // Initialize Hive box for offline posts
  Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox<Map<dynamic, dynamic>>(_boxName);
  }

  @override
  Future<void> savePost(PostModel post) async {
    try {
      // Save post as JSON map with post ID as key
      await _box.put(post.id.toString(), post.toJson());
    } catch (e) {
      throw Exception('Failed to save post offline: $e');
    }
  }

  @override
  Future<void> removePost(int postId) async {
    try {
      await _box.delete(postId.toString());
    } catch (e) {
      throw Exception('Failed to remove offline post: $e');
    }
  }

  @override
  Future<List<PostModel>> getOfflinePosts() async {
    try {
      final posts = <PostModel>[];
      for (final entry in _box.values) {
        // Convert dynamic map to Map<String, dynamic>
        final jsonMap = Map<String, dynamic>.from(entry);
        posts.add(PostModel.fromJson(jsonMap));
      }
      return posts;
    } catch (e) {
      throw Exception('Failed to get offline posts: $e');
    }
  }

  @override
  Future<bool> isPostSaved(int postId) async {
    try {
      return _box.containsKey(postId.toString());
    } catch (e) {
      throw Exception('Failed to check if post is saved: $e');
    }
  }

  @override
  Future<int> getOfflinePostsCount() async {
    try {
      return _box.length;
    } catch (e) {
      throw Exception('Failed to get offline posts count: $e');
    }
  }

  @override
  Future<void> clearAllPosts() async {
    try {
      await _box.clear();
    } catch (e) {
      throw Exception('Failed to clear offline posts: $e');
    }
  }
}
