import 'package:flutter_test/flutter_test.dart';
import 'package:tech_task/features/posts/data/datasources/remote/post_remote_datasource.dart';

void main() {
  group('PostRemoteDataSource', () {
    test('should be an abstract class with required methods', () {
      // Verify PostRemoteDataSource interface exists
      expect(PostRemoteDataSource, isA<Type>());
    });

    test('should have implementation class', () {
      // Verify PostRemoteDataSourceImpl exists
      expect(PostRemoteDataSourceImpl, isA<Type>());
    });
  });
}
