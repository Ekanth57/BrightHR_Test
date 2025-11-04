import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:fpdart/fpdart.dart';
import 'package:tech_task/core/error/failures.dart';
import 'package:tech_task/features/posts/domain/entities/comment.dart';
import 'package:tech_task/features/posts/domain/repositories/post_repository.dart';
import 'package:tech_task/features/posts/domain/usecases/get_comments.dart';

class MockPostRepository extends Mock implements PostRepository {}

void main() {
  late GetCommentsUseCase useCase;
  late MockPostRepository mockRepository;

  setUp(() {
    mockRepository = MockPostRepository();
    useCase = GetCommentsUseCase(mockRepository);
  });

  group('GetCommentsUseCase', () {
    const testPostId = 1;
    const testComments = [
      Comment(
        id: 1,
        postId: 1,
        name: 'Test Comment 1',
        email: 'test1@example.com',
        body: 'This is test comment 1',
      ),
      Comment(
        id: 2,
        postId: 1,
        name: 'Test Comment 2',
        email: 'test2@example.com',
        body: 'This is test comment 2',
      ),
    ];

    test('should get comments from the repository', () async {
      // Arrange
      when(() => mockRepository.getComments(testPostId))
          .thenAnswer((_) async => const Right(testComments));

      // Act
      final result = await useCase(GetCommentsParams(postId: testPostId));

      // Assert
      expect(result, const Right(testComments));
      verify(() => mockRepository.getComments(testPostId)).called(1);
    });

    test('should return failure when repository fails', () async {
      // Arrange
      const failure = NetworkFailure('Network error');
      when(() => mockRepository.getComments(testPostId))
          .thenAnswer((_) async => const Left(failure));

      // Act
      final result = await useCase(GetCommentsParams(postId: testPostId));

      // Assert
      expect(result, const Left(failure));
      verify(() => mockRepository.getComments(testPostId)).called(1);
    });
  });

  group('GetCommentsParams', () {
    test('should create params with correct post ID', () {
      // Arrange & Act
      final params = GetCommentsParams(postId: 1);

      // Assert
      expect(params.postId, 1);
    });
  });
}
