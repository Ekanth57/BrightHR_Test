// Offline counter BLoC - State management for offline posts count
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:tech_task/core/error/failures.dart';
import 'package:tech_task/core/usecase/usecase.dart';
import 'package:tech_task/features/posts/domain/usecases/get_offline_count.dart';

part 'offline_counter_event.dart';
part 'offline_counter_state.dart';

/// BLoC for managing offline posts count for badge display
///
/// Handles loading the count of saved offline posts and updating
/// the badge counter in the navigation
class OfflineCounterBloc
    extends Bloc<OfflineCounterEvent, OfflineCounterState> {
  final GetOfflineCountUseCase getOfflineCountUseCase;

  OfflineCounterBloc({required this.getOfflineCountUseCase})
      : super(const OfflineCounterState(count: 0)) {
    on<LoadOfflineCountEvent>(_onLoadOfflineCount);
    on<IncrementOfflineCountEvent>(_onIncrementOfflineCount);
    on<DecrementOfflineCountEvent>(_onDecrementOfflineCount);
  }

  /// Handles loading the offline posts count from storage
  Future<void> _onLoadOfflineCount(
    LoadOfflineCountEvent event,
    Emitter<OfflineCounterState> emit,
  ) async {
    final result = await getOfflineCountUseCase(NoParams());

    result.fold(
      (failure) => emit(state.copyWith(error: _mapFailureToMessage(failure))),
      (count) => emit(OfflineCounterState(count: count)),
    );
  }

  /// Handles incrementing the counter when a post is saved offline
  Future<void> _onIncrementOfflineCount(
    IncrementOfflineCountEvent event,
    Emitter<OfflineCounterState> emit,
  ) async {
    emit(state.copyWith(count: state.count + 1));
  }

  /// Handles decrementing the counter when a post is removed from offline
  Future<void> _onDecrementOfflineCount(
    DecrementOfflineCountEvent event,
    Emitter<OfflineCounterState> emit,
  ) async {
    final newCount = state.count > 0 ? state.count - 1 : 0;
    emit(state.copyWith(count: newCount));
  }

  /// Maps different failure types to user-friendly error messages
  String _mapFailureToMessage(Failure failure) {
    if (failure is CacheFailure) return failure.message;
    return 'Failed to load offline count';
  }
}
