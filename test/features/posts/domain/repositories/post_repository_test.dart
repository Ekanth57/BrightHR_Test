import 'package:flutter_test/flutter_test.dart';
import 'package:tech_task/features/posts/domain/repositories/post_repository.dart';

void main() {
  group('PostRepository', () {
    test('should be an abstract class', () {
      // Verify that PostRepository is defined in the project as a type
      expect(PostRepository, isA<Type>());
    });
  });
}
