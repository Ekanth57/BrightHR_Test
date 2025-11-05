import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:fpdart/fpdart.dart';
import 'package:tech_task/core/error/failures.dart';
import 'package:tech_task/features/posts/domain/entities/post.dart';
import 'package:tech_task/features/posts/domain/usecases/toggle_save_post.dart';
import 'package:tech_task/features/posts/domain/usecases/check_post_saved.dart';
import 'package:tech_task/features/posts/presentation/blocs/save_post/save_post_bloc.dart';

class MockToggleSavePostUseCase extends Mock implements ToggleSavePostUseCase {}

class MockCheckPostSavedUseCase extends Mock implements CheckPostSavedUseCase {}

void main() {
  late SavePostBloc bloc;
  late MockToggleSavePostUseCase mockToggleSavePostUseCase;
  late MockCheckPostSavedUseCase mockCheckPostSavedUseCase;

  setUpAll(() {
    registerFallbackValue(ToggleSavePostParams(
        post: const Post(id: 1, userId: 1, title: 'Test', body: 'Test')));
    registerFallbackValue(CheckPostSavedParams(
        post: const Post(id: 1, userId: 1, title: 'Test', body: 'Test')));
  });

  setUp(() {
    mockToggleSavePostUseCase = MockToggleSavePostUseCase();
    mockCheckPostSavedUseCase = MockCheckPostSavedUseCase();
    bloc = SavePostBloc(
      toggleSavePostUseCase: mockToggleSavePostUseCase,
      checkPostSavedUseCase: mockCheckPostSavedUseCase,
    );
  });

  tearDown(() {
    bloc.close();
  });

  group('SavePostBloc', () {
    const testPost = Post(
      id: 1,
      userId: 1,
      title: 'Test Post',
      body: 'Test Body',
    );

    test('initial state should be SavePostInitial', () {
      expect(bloc.state, isA<SavePostInitial>());
    });

    test(
        'should emit Loading then Saved when ToggleSavePostEvent succeeds with save',
        () async {
      // Arrange
      when(() => mockToggleSavePostUseCase(any()))
          .thenAnswer((_) async => const Right(true)); // true means saved

      // Act
      bloc.add(ToggleSavePostEvent(post: testPost));

      // Assert
      await expectLater(
        bloc.stream,
        emitsInOrder([
          isA<SavePostLoading>(),
          predicate<SavePostSaved>((state) => state.post == testPost),
        ]),
      );

      verify(() => mockToggleSavePostUseCase(any())).called(1);
    });

    test(
        'should emit Loading then Unsaved when ToggleSavePostEvent succeeds with unsave',
        () async {
      // Arrange
      when(() => mockToggleSavePostUseCase(any()))
          .thenAnswer((_) async => const Right(false)); // false means unsaved

      // Act
      bloc.add(ToggleSavePostEvent(post: testPost));

      // Assert
      await expectLater(
        bloc.stream,
        emitsInOrder([
          isA<SavePostLoading>(),
          predicate<SavePostUnsaved>((state) => state.post == testPost),
        ]),
      );
    });

    test('should emit Loading then Error when ToggleSavePostEvent fails',
        () async {
      // Arrange
      const errorMessage = 'Cache error';
      when(() => mockToggleSavePostUseCase(any()))
          .thenAnswer((_) async => const Left(CacheFailure(errorMessage)));

      // Act
      bloc.add(ToggleSavePostEvent(post: testPost));

      // Assert
      await expectLater(
        bloc.stream,
        emitsInOrder([
          isA<SavePostLoading>(),
          predicate<SavePostError>((state) =>
              state.message == errorMessage && state.post == testPost),
        ]),
      );
    });

    test('should emit Checked when CheckPostSavedEvent finds post is saved',
        () async {
      // Arrange
      when(() => mockCheckPostSavedUseCase(any()))
          .thenAnswer((_) async => const Right(true)); // true means saved

      // Act
      bloc.add(CheckPostSavedEvent(post: testPost));

      // Assert
      await expectLater(
        bloc.stream,
        emitsInOrder([
          predicate<SavePostChecked>(
              (state) => state.post == testPost && state.isSaved == true),
        ]),
      );

      verify(() => mockCheckPostSavedUseCase(any())).called(1);
    });

    test('should emit Checked when CheckPostSavedEvent finds post is not saved',
        () async {
      // Arrange
      when(() => mockCheckPostSavedUseCase(any()))
          .thenAnswer((_) async => const Right(false)); // false means not saved

      // Act
      bloc.add(CheckPostSavedEvent(post: testPost));

      // Assert
      await expectLater(
        bloc.stream,
        emitsInOrder([
          predicate<SavePostChecked>(
              (state) => state.post == testPost && state.isSaved == false),
        ]),
      );
    });

    test('should emit Error when CheckPostSavedEvent fails', () async {
      // Arrange
      const errorMessage = 'Storage error';
      when(() => mockCheckPostSavedUseCase(any()))
          .thenAnswer((_) async => const Left(CacheFailure(errorMessage)));

      // Act
      bloc.add(CheckPostSavedEvent(post: testPost));

      // Assert
      await expectLater(
        bloc.stream,
        emitsInOrder([
          predicate<SavePostError>((state) =>
              state.message == errorMessage && state.post == testPost),
        ]),
      );
    });
  });
}
