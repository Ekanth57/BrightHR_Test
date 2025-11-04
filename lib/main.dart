import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tech_task/core/theme/app_theme.dart';
import 'package:tech_task/features/posts/presentation/blocs/post_list/post_list_bloc.dart';
import 'package:tech_task/features/posts/presentation/blocs/offline_counter/offline_counter_bloc.dart';
import 'package:tech_task/features/posts/presentation/pages/main_app.dart';
import 'package:tech_task/features/posts/domain/usecases/get_posts.dart';
import 'package:tech_task/features/posts/domain/usecases/get_offline_count.dart';
import 'package:tech_task/features/posts/data/repositories/post_repository_impl.dart';
import 'package:tech_task/features/posts/data/datasources/remote/post_remote_datasource.dart';
import 'package:tech_task/features/posts/data/datasources/local/post_local_datasource.dart';
import 'package:dio/dio.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive for local storage
  await Hive.initFlutter();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Create Dio instance with base URL configuration
    final dio = Dio(BaseOptions(
      baseUrl: 'https://jsonplaceholder.typicode.com',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'Content-Type': 'application/json',
      },
    ));

    return MaterialApp(
      title: 'Tech Task - Clean Architecture',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => PostListBloc(
              getPostsUseCase: GetPostsUseCase(
                PostRepositoryImpl(
                  remoteDataSource: PostRemoteDataSourceImpl(dio),
                  localDataSource: PostLocalDataSourceImpl(),
                ),
              ),
            ),
          ),
          BlocProvider(
            create: (context) => OfflineCounterBloc(
              getOfflineCountUseCase: GetOfflineCountUseCase(
                PostRepositoryImpl(
                  remoteDataSource: PostRemoteDataSourceImpl(dio),
                  localDataSource: PostLocalDataSourceImpl(),
                ),
              ),
            )..add(LoadOfflineCountEvent()),
          ),
        ],
        child: const MainApp(),
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}
