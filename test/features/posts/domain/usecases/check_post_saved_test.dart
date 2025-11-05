// Tests for CheckPostSavedUseCase - Following TDD approach
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:fpdart/fpdart.dart';
import 'package:tech_task/core/error/failures.dart';
import 'package:tech_task/features/posts/domain/entities/post.dart';
import 'package:tech_task/features/posts/domain/repositories/post_repository.dart';
import 'package:tech_task/features/posts/domain/usecases/check_post_saved.dart';

class MockPostRepository extends Mock implements PostRepository {}

void main() {
  late CheckPostSavedUseCase useCase;
  late MockPostRepository mockRepository;

  setUp(() {
    mockRepository = MockPostRepository();
    useCase = CheckPostSavedUseCase(mockRepository);
  });

  group('CheckPostSavedUseCase', () {
    const testPost = Post(
      id: 1,
      userId: 1,
      title: 'Test Post',
      body: 'Test Body',
    );

    test('should return true when post is saved offline', () async {
      // Arrange
      when(() => mockRepository.isPostSavedOffline(testPost.id))
          .thenAnswer((_) async => const Right(true));

      // Act
      final result = await useCase(CheckPostSavedParams(post: testPost));

      // Assert
      expect(result, const Right(true));
      verify(() => mockRepository.isPostSavedOffline(testPost.id)).called(1);
    });

    test('should return false when post is not saved offline', () async {
      // Arrange
      when(() => mockRepository.isPostSavedOffline(testPost.id))
          .thenAnswer((_) async => const Right(false));

      // Act
      final result = await useCase(CheckPostSavedParams(post: testPost));

      // Assert
      expect(result, const Right(false));
      verify(() => mockRepository.isPostSavedOffline(testPost.id)).called(1);
    });

    test('should return failure when repository throws an exception', () async {
      // Arrange
      const errorMessage = 'Storage access failed';
      when(() => mockRepository.isPostSavedOffline(testPost.id))
          .thenAnswer((_) async => const Left(CacheFailure(errorMessage)));

      // Act
      final result = await useCase(CheckPostSavedParams(post: testPost));

      // Assert
      expect(result, const Left(CacheFailure(errorMessage)));
      verify(() => mockRepository.isPostSavedOffline(testPost.id)).called(1);
    });

    test('should pass correct post id to repository', () async {
      // Arrange
      const differentPost = Post(
        id: 999,
        userId: 1,
        title: 'Different Post',
        body: 'Different Body',
      );
      when(() => mockRepository.isPostSavedOffline(differentPost.id))
          .thenAnswer((_) async => const Right(false));

      // Act
      await useCase(CheckPostSavedParams(post: differentPost));

      // Assert
      verify(() => mockRepository.isPostSavedOffline(999)).called(1);
      verifyNever(() => mockRepository.isPostSavedOffline(1));
    });
  });
}
