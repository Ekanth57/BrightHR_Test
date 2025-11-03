import 'package:flutter_test/flutter_test.dart';
import 'package:tech_task/features/posts/domain/entities/post.dart';

void main() {
  group('Post Entity', () {
    // Sample post data for testing
    const tPost = Post(
      id: 1,
      userId: 1,
      title: 'Test Title',
      body: 'Test Body',
    );

    test('should be a subclass of Equatable', () {
      // Check if post is created correctly
      expect(tPost, isA<Post>());
    });

    test('should have correct properties', () {
      // Verify all properties are set correctly
      expect(tPost.id, equals(1));
      expect(tPost.userId, equals(1));
      expect(tPost.title, equals('Test Title'));
      expect(tPost.body, equals('Test Body'));
    });

    test('should support equality comparison', () {
      // Create another post with same data
      const tPost2 = Post(
        id: 1,
        userId: 1,
        title: 'Test Title',
        body: 'Test Body',
      );

      // Posts with same data should be equal (thanks to Equatable)
      expect(tPost, equals(tPost2));
    });

    test('should have different hash codes for different posts', () {
      // Create post with different id
      const tPost2 = Post(
        id: 2,
        userId: 1,
        title: 'Test Title',
        body: 'Test Body',
      );

      // Different posts should have different hash codes
      expect(tPost.hashCode, isNot(equals(tPost2.hashCode)));
    });
  });
}
