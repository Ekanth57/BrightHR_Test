import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:fpdart/fpdart.dart';
import 'package:tech_task/core/error/failures.dart';
import 'package:tech_task/core/usecase/usecase.dart';
import 'package:tech_task/features/posts/domain/repositories/post_repository.dart';
import 'package:tech_task/features/posts/domain/usecases/get_offline_count.dart';

class MockPostRepository extends Mock implements PostRepository {}

void main() {
  late GetOfflineCountUseCase useCase;
  late MockPostRepository mockRepository;

  setUp(() {
    mockRepository = MockPostRepository();
    useCase = GetOfflineCountUseCase(mockRepository);
  });

  group('GetOfflineCountUseCase', () {
    test('should get offline posts count from the repository', () async {
      // Arrange
      const expectedCount = 5;
      when(() => mockRepository.getOfflinePostsCount())
          .thenAnswer((_) async => const Right(expectedCount));

      // Act
      final result = await useCase(NoParams());

      // Assert
      expect(result, const Right(expectedCount));
      verify(() => mockRepository.getOfflinePostsCount()).called(1);
    });

    test('should return failure when repository fails', () async {
      // Arrange
      const failure = CacheFailure('Cache error');
      when(() => mockRepository.getOfflinePostsCount())
          .thenAnswer((_) async => const Left(failure));

      // Act
      final result = await useCase(NoParams());

      // Assert
      expect(result, const Left(failure));
      verify(() => mockRepository.getOfflinePostsCount()).called(1);
    });

    test('should return zero when no offline posts', () async {
      // Arrange
      when(() => mockRepository.getOfflinePostsCount())
          .thenAnswer((_) async => const Right(0));

      // Act
      final result = await useCase(NoParams());

      // Assert
      expect(result, const Right(0));
      verify(() => mockRepository.getOfflinePostsCount()).called(1);
    });
  });
}
