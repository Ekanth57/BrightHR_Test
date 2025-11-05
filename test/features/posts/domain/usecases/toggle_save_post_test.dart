import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:fpdart/fpdart.dart';
import 'package:tech_task/core/error/failures.dart';
import 'package:tech_task/features/posts/domain/entities/post.dart';
import 'package:tech_task/features/posts/domain/usecases/toggle_save_post.dart';
import 'package:tech_task/features/posts/domain/repositories/post_repository.dart';

class MockPostRepository extends Mock implements PostRepository {}

void main() {
  late ToggleSavePostUseCase useCase;
  late MockPostRepository mockRepository;

  setUp(() {
    mockRepository = MockPostRepository();
    useCase = ToggleSavePostUseCase(mockRepository);
  });

  group('ToggleSavePostUseCase', () {
    const testPost = Post(
      id: 1,
      userId: 1,
      title: 'Test Post',
      body: 'Test Body',
    );

    test('should save post when not already saved', () async {
      // Arrange
      when(() => mockRepository.isPostSavedOffline(testPost.id))
          .thenAnswer((_) async => const Right(false));
      when(() => mockRepository.savePostOffline(testPost))
          .thenAnswer((_) async => const Right(null));

      // Act
      final result = await useCase(ToggleSavePostParams(post: testPost));

      // Assert
      expect(result, const Right(true)); // true means saved
      verify(() => mockRepository.isPostSavedOffline(testPost.id)).called(1);
      verify(() => mockRepository.savePostOffline(testPost)).called(1);
    });

    test('should unsave post when already saved', () async {
      // Arrange
      when(() => mockRepository.isPostSavedOffline(testPost.id))
          .thenAnswer((_) async => const Right(true));
      when(() => mockRepository.removePostOffline(testPost.id))
          .thenAnswer((_) async => const Right(null));

      // Act
      final result = await useCase(ToggleSavePostParams(post: testPost));

      // Assert
      expect(result, const Right(false)); // false means unsaved
      verify(() => mockRepository.isPostSavedOffline(testPost.id)).called(1);
      verify(() => mockRepository.removePostOffline(testPost.id)).called(1);
    });

    test('should return failure when check fails', () async {
      // Arrange
      const failure = CacheFailure('Check failed');
      when(() => mockRepository.isPostSavedOffline(testPost.id))
          .thenAnswer((_) async => const Left(failure));

      // Act
      final result = await useCase(ToggleSavePostParams(post: testPost));

      // Assert
      expect(result, const Left(failure));
    });
  });
}
