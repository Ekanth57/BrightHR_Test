part of 'offline_counter_bloc.dart';

/// Base class for all OfflineCounterBloc events
abstract class OfflineCounterEvent extends Equatable {
  const OfflineCounterEvent();

  @override
  List<Object> get props => [];
}

/// Event to load the current offline posts count
class LoadOfflineCountEvent extends OfflineCounterEvent {}

/// Event to increment the offline posts count (when a post is saved)
class IncrementOfflineCountEvent extends OfflineCounterEvent {}

/// Event to decrement the offline posts count (when a post is removed)
class DecrementOfflineCountEvent extends OfflineCounterEvent {}
