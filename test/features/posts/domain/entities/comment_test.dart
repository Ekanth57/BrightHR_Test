import 'package:flutter_test/flutter_test.dart';
import 'package:tech_task/features/posts/domain/entities/comment.dart';

void main() {
  group('Comment', () {
    test('should create comment with all fields', () {
      // Create a comment with sample data
      const comment = Comment(
        id: 1,
        postId: 5,
        name: 'John Doe',
        email: 'john@test.com',
        body: 'Great post!',
      );

      // Verify all comment properties
      expect(comment.id, 1);
      expect(comment.postId, 5);
      expect(comment.name, 'John Doe');
      expect(comment.email, 'john@test.com');
      expect(comment.body, 'Great post!');
    });

    test('comments with same data should be equal', () {
      // Create two identical comments
      const comment1 = Comment(
          id: 1, postId: 5, name: 'John', email: 'john@test.com', body: 'Nice');
      const comment2 = Comment(
          id: 1, postId: 5, name: 'John', email: 'john@test.com', body: 'Nice');

      // Should be equal because of Equatable
      expect(comment1, comment2);
    });
  });
}
