import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:fpdart/fpdart.dart';
import 'package:tech_task/core/error/failures.dart';
import 'package:tech_task/features/posts/domain/entities/comment.dart';
import 'package:tech_task/features/posts/domain/usecases/get_comments.dart';
import 'package:tech_task/features/posts/presentation/blocs/comments/comments_bloc.dart';

class MockGetCommentsUseCase extends Mock implements GetCommentsUseCase {}

void main() {
  late CommentsBloc bloc;
  late MockGetCommentsUseCase mockGetCommentsUseCase;

  setUpAll(() {
    registerFallbackValue(GetCommentsParams(postId: 1));
  });

  setUp(() {
    mockGetCommentsUseCase = MockGetCommentsUseCase();
    bloc = CommentsBloc(getCommentsUseCase: mockGetCommentsUseCase);
  });

  tearDown(() {
    bloc.close();
  });

  group('CommentsBloc', () {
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

    test('initial state should be CommentsInitial', () {
      expect(bloc.state, isA<CommentsInitial>());
    });

    test('should emit Loading then Loaded when LoadCommentsEvent succeeds',
        () async {
      // Arrange
      when(() => mockGetCommentsUseCase(any()))
          .thenAnswer((_) async => const Right(testComments));

      // Act
      bloc.add(LoadCommentsEvent(postId: testPostId));

      // Assert
      await expectLater(
        bloc.stream,
        emitsInOrder([
          isA<CommentsLoading>(),
          predicate<CommentsLoaded>((state) => state.comments == testComments),
        ]),
      );

      verify(() => mockGetCommentsUseCase(any())).called(1);
    });

    test('should emit Loading then Error when LoadCommentsEvent fails',
        () async {
      // Arrange
      const errorMessage = 'Network error';
      when(() => mockGetCommentsUseCase(any()))
          .thenAnswer((_) async => const Left(NetworkFailure(errorMessage)));

      // Act
      bloc.add(LoadCommentsEvent(postId: testPostId));

      // Assert
      await expectLater(
        bloc.stream,
        emitsInOrder([
          isA<CommentsLoading>(),
          predicate<CommentsError>((state) => state.message == errorMessage),
        ]),
      );
    });
  });
}
