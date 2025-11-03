import 'package:flutter_test/flutter_test.dart';
import 'package:tech_task/features/posts/data/models/post_model.dart';
import 'package:tech_task/features/posts/domain/entities/post.dart';

void main() {
  group('PostModel', () {
    test('should be a subclass of Post entity', () {
      // Create a PostModel instance
      const postModel = PostModel(
        id: 1,
        userId: 1,
        title: 'Test Title',
        body: 'Test Body',
      );

      // PostModel should extend Post entity
      expect(postModel, isA<Post>());
    });

    test('should create PostModel from JSON', () {
      // Sample JSON data
      final jsonMap = {
        'userId': 1,
        'id': 1,
        'title': 'Test Title',
        'body': 'Test Body'
      };

      // Create PostModel from JSON
      final result = PostModel.fromJson(jsonMap);

      // Verify properties
      expect(result.id, 1);
      expect(result.userId, 1);
      expect(result.title, 'Test Title');
      expect(result.body, 'Test Body');
    });
  });
}
