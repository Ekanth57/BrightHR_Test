import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tech_task/features/posts/data/datasources/remote/post_remote_datasource.dart';

void main() {
  late PostRemoteDataSourceImpl dataSource;
  late Dio dio;

  setUp(() {
    dio = Dio(BaseOptions(
      baseUrl: 'https://jsonplaceholder.typicode.com',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'Content-Type': 'application/json',
      },
    ));
    dataSource = PostRemoteDataSourceImpl(dio);
  });

  group('PostRemoteDataSource', () {
    test('should fetch comments for a post successfully', () async {
      // Act
      final result = await dataSource.getComments(1);

      // Assert
      expect(result, isNotEmpty);
      expect(result.first.postId, equals(1));
      expect(result.first.id, isNotNull);
      expect(result.first.name, isNotNull);
      expect(result.first.email, isNotNull);
      expect(result.first.body, isNotNull);
    });

    test('should return empty list for invalid post ID comments', () async {
      // Act
      final result = await dataSource.getComments(99999);

      // Assert
      expect(result, isEmpty);
    });

    test('should fetch posts successfully', () async {
      // Act
      final result = await dataSource.getPosts();

      // Assert
      expect(result, isNotEmpty);
      expect(result.length, equals(100));
    });
  });
}
