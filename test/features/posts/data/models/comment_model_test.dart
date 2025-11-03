import 'package:flutter_test/flutter_test.dart';
import 'package:tech_task/features/posts/data/models/comment_model.dart';
import 'package:tech_task/features/posts/domain/entities/comment.dart';

void main() {
  group('CommentModel', () {
    test('should be a subclass of Comment entity', () {
      // Create a CommentModel instance
      const commentModel = CommentModel(
        id: 1,
        postId: 5,
        name: 'John Doe',
        email: 'john@example.com',
        body: 'Great post!',
      );

      // CommentModel should extend Comment entity
      expect(commentModel, isA<Comment>());
    });

    test('should create CommentModel from JSON', () {
      // Sample JSON data from API
      final jsonMap = {
        'postId': 5,
        'id': 1,
        'name': 'John Doe',
        'email': 'john@example.com',
        'body': 'Great post!'
      };

      // Create CommentModel from JSON
      final result = CommentModel.fromJson(jsonMap);

      // Verify all properties
      expect(result.id, 1);
      expect(result.postId, 5);
      expect(result.name, 'John Doe');
      expect(result.email, 'john@example.com');
      expect(result.body, 'Great post!');
    });
  });
}
