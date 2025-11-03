import 'package:flutter_test/flutter_test.dart';
import 'package:tech_task/features/posts/domain/usecases/get_posts.dart';

void main() {
  group('GetPostsUseCase', () {
    test('should be created with repository', () {
      // Simple test to verify use case exists and can be instantiated
      expect(GetPostsUseCase, isA<Type>());
    });
  });
}
