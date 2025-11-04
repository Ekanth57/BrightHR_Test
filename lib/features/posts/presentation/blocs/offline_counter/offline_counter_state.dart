part of 'offline_counter_bloc.dart';

/// State for OfflineCounterBloc containing the count and optional error
class OfflineCounterState extends Equatable {
  final int count;
  final String? error;

  const OfflineCounterState({
    required this.count,
    this.error,
  });

  OfflineCounterState copyWith({
    int? count,
    String? error,
  }) {
    return OfflineCounterState(
      count: count ?? this.count,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [count, error];
}
