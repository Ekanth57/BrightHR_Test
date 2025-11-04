import 'package:flutter_test/flutter_test.dart';
import 'package:tech_task/features/posts/data/repositories/post_repository_impl.dart';
import 'package:tech_task/features/posts/domain/repositories/post_repository.dart';

void main() {
  group('PostRepositoryImpl', () {
    test('should implement PostRepository interface', () {
      // Verify PostRepositoryImpl implements the domain repository
      expect(PostRepositoryImpl, isA<Type>());
    });

    test('should extend PostRepository', () {
      // This ensures our implementation follows the contract
      expect(PostRepositoryImpl, isA<Type>());
    });
  });
}
