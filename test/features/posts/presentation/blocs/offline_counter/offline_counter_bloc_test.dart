import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:fpdart/fpdart.dart';
import 'package:tech_task/core/error/failures.dart';
import 'package:tech_task/core/usecase/usecase.dart';
import 'package:tech_task/features/posts/domain/usecases/get_offline_count.dart';
import 'package:tech_task/features/posts/presentation/blocs/offline_counter/offline_counter_bloc.dart';

class MockGetOfflineCountUseCase extends Mock
    implements GetOfflineCountUseCase {}

void main() {
  late OfflineCounterBloc bloc;
  late MockGetOfflineCountUseCase mockGetOfflineCountUseCase;

  setUpAll(() {
    registerFallbackValue(NoParams());
  });

  setUp(() {
    mockGetOfflineCountUseCase = MockGetOfflineCountUseCase();
    bloc =
        OfflineCounterBloc(getOfflineCountUseCase: mockGetOfflineCountUseCase);
  });

  tearDown(() {
    bloc.close();
  });

  group('OfflineCounterBloc', () {
    test('initial state should have count 0', () {
      expect(bloc.state, const OfflineCounterState(count: 0));
    });

    test('should emit state with count when LoadOfflineCountEvent succeeds',
        () async {
      // Arrange
      const expectedCount = 3;
      when(() => mockGetOfflineCountUseCase(any()))
          .thenAnswer((_) async => const Right(expectedCount));

      // Act
      bloc.add(LoadOfflineCountEvent());

      // Assert
      await expectLater(
        bloc.stream,
        emitsInOrder([
          const OfflineCounterState(count: expectedCount),
        ]),
      );

      verify(() => mockGetOfflineCountUseCase(any())).called(1);
    });

    test('should emit state with error when LoadOfflineCountEvent fails',
        () async {
      // Arrange
      const errorMessage = 'Cache error';
      when(() => mockGetOfflineCountUseCase(any()))
          .thenAnswer((_) async => const Left(CacheFailure(errorMessage)));

      // Act
      bloc.add(LoadOfflineCountEvent());

      // Assert
      await expectLater(
        bloc.stream,
        emitsInOrder([
          predicate<OfflineCounterState>(
              (state) => state.count == 0 && state.error == errorMessage),
        ]),
      );
    });

    test('should increment count when IncrementOfflineCountEvent is added',
        () async {
      // Act
      bloc.add(IncrementOfflineCountEvent());

      // Assert
      await expectLater(
        bloc.stream,
        emitsInOrder([
          const OfflineCounterState(count: 1),
        ]),
      );
    });

    test('should decrement count when DecrementOfflineCountEvent is added',
        () async {
      // Arrange - Set initial count to 2
      bloc.add(IncrementOfflineCountEvent());
      bloc.add(IncrementOfflineCountEvent());
      await Future.delayed(Duration.zero); // Let events process

      // Act
      bloc.add(DecrementOfflineCountEvent());

      // Assert
      await expectLater(
        bloc.stream,
        emitsInOrder([
          const OfflineCounterState(count: 1),
          const OfflineCounterState(count: 2),
          const OfflineCounterState(count: 1),
        ]),
      );
    });

    test('should not decrement below 0', () async {
      // Act
      bloc.add(DecrementOfflineCountEvent());

      // Assert
      await expectLater(
        bloc.stream,
        emitsInOrder([
          const OfflineCounterState(count: 0),
        ]),
      );
    });
  });
}
