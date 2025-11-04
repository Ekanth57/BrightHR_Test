import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:fpdart/fpdart.dart';
import 'package:tech_task/core/error/failures.dart';
import 'package:tech_task/features/posts/domain/entities/post.dart';
import 'package:tech_task/features/posts/domain/usecases/get_posts.dart';
import 'package:tech_task/features/posts/presentation/blocs/post_list/post_list_bloc.dart';
import 'package:tech_task/core/usecase/usecase.dart';

class MockGetPostsUseCase extends Mock implements GetPostsUseCase {}

void main() {
  late PostListBloc bloc;
  late MockGetPostsUseCase mockGetPostsUseCase;

  setUpAll(() {
    registerFallbackValue(NoParams());
  });

  setUp(() {
    mockGetPostsUseCase = MockGetPostsUseCase();
    bloc = PostListBloc(getPostsUseCase: mockGetPostsUseCase);
  });

  tearDown(() {
    bloc.close();
  });

  group('PostListBloc', () {
    const testPosts = [
      Post(id: 1, userId: 1, title: 'Test Post 1', body: 'Body 1'),
      Post(id: 2, userId: 1, title: 'Test Post 2', body: 'Body 2'),
    ];

    test('initial state should be PostListInitial', () {
      expect(bloc.state, isA<PostListInitial>());
    });

    test('should emit Loading then Loaded when GetPosts succeeds', () async {
      // Arrange
      when(() => mockGetPostsUseCase(any()))
          .thenAnswer((_) async => const Right(testPosts));

      // Act
      bloc.add(LoadPostsEvent());

      // Assert
      await expectLater(
        bloc.stream,
        emitsInOrder([
          isA<PostListLoading>(),
          predicate<PostListLoaded>((state) => state.posts == testPosts),
        ]),
      );

      verify(() => mockGetPostsUseCase(any())).called(1);
    });

    test('should emit Loading then Error when GetPosts fails', () async {
      // Arrange
      const errorMessage = 'Network error';
      when(() => mockGetPostsUseCase(any()))
          .thenAnswer((_) async => const Left(NetworkFailure(errorMessage)));

      // Act
      bloc.add(LoadPostsEvent());

      // Assert
      await expectLater(
        bloc.stream,
        emitsInOrder([
          isA<PostListLoading>(),
          predicate<PostListError>((state) => state.message == errorMessage),
        ]),
      );
    });
  });
}
