import 'package:fpdart/fpdart.dart';
import '../error/failures.dart';

// Base use case class that all use cases will extend
abstract class UseCase<Type, Params> {
  Future<Either<Failure, Type>> call(Params params);
}

// For use cases that don't need parameters
class NoParams {
  const NoParams();
}
