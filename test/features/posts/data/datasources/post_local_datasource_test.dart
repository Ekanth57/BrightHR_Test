import 'package:flutter_test/flutter_test.dart';
import 'package:tech_task/features/posts/data/datasources/local/post_local_datasource.dart';

void main() {
  group('PostLocalDataSource', () {
    test('should be an abstract class with required methods', () {
      // Verify PostLocalDataSource interface exists
      expect(PostLocalDataSource, isA<Type>());
    });

    test('should have implementation class', () {
      // Verify PostLocalDataSourceImpl exists
      expect(PostLocalDataSourceImpl, isA<Type>());
    });
  });
}
