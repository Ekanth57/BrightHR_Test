import 'package:equatable/equatable.dart';

// Base failure class for error handling
abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object> get props => [message];
}

// Network related failures
class NetworkFailure extends Failure {
  const NetworkFailure(String message) : super(message);
}

// Server related failures
class ServerFailure extends Failure {
  const ServerFailure(String message) : super(message);
}

// Local storage failures
class CacheFailure extends Failure {
  const CacheFailure(String message) : super(message);
}
