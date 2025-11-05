import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:tech_task/core/theme/app_theme.dart';
import 'package:tech_task/core/localization/l10n.dart';
import 'package:tech_task/generated/l10n/app_localizations.dart';
import 'package:tech_task/features/posts/presentation/blocs/post_list/post_list_bloc.dart';
import 'package:tech_task/features/posts/presentation/blocs/offline_counter/offline_counter_bloc.dart';
import 'package:tech_task/features/posts/presentation/blocs/save_post/save_post_bloc.dart';
import 'package:tech_task/features/posts/presentation/blocs/comments/comments_bloc.dart';
import 'package:tech_task/features/posts/presentation/pages/main_app.dart';
import 'package:tech_task/features/posts/domain/usecases/get_posts.dart';
import 'package:tech_task/features/posts/domain/usecases/get_offline_count.dart';
import 'package:tech_task/features/posts/domain/usecases/toggle_save_post.dart';
import 'package:tech_task/features/posts/domain/usecases/check_post_saved.dart';
import 'package:tech_task/features/posts/domain/usecases/get_comments.dart';
import 'package:tech_task/features/posts/domain/usecases/get_saved_posts.dart';
import 'package:tech_task/features/posts/presentation/blocs/saved_posts/saved_posts_bloc.dart';
import 'package:tech_task/features/posts/data/repositories/post_repository_impl.dart';
import 'package:tech_task/features/posts/data/datasources/remote/post_remote_datasource.dart';
import 'package:tech_task/features/posts/data/datasources/local/post_local_datasource.dart';
import 'package:dio/dio.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive for local storage
  await Hive.initFlutter();

  // Initialize local datasource
  final localDataSource = PostLocalDataSourceImpl();
  await localDataSource.init();

  runApp(MyApp(localDataSource: localDataSource));
}

class MyApp extends StatefulWidget {
  final PostLocalDataSourceImpl localDataSource;

  const MyApp({super.key, required this.localDataSource});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Locale _currentLocale = AppLocales.fallbackLocale;

  void _changeLocale(Locale locale) {
    setState(() {
      _currentLocale = locale;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Create Dio instance with base URL configuration
    final dio = Dio(BaseOptions(
      baseUrl: 'https://jsonplaceholder.typicode.com',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'User-Agent': 'Tech-Task-Flutter-App/1.0.0 (Mobile; Flutter)',
        'Accept-Language': 'en-US,en;q=0.9',
        'Accept-Encoding': 'gzip, deflate',
        'Cache-Control': 'no-cache',
      },
    ));

    return MaterialApp(
      title: 'Tech Task',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocales.supportedLocales,
      locale: _currentLocale,
      home: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => PostListBloc(
              getPostsUseCase: GetPostsUseCase(
                PostRepositoryImpl(
                  remoteDataSource: PostRemoteDataSourceImpl(dio),
                  localDataSource: widget.localDataSource,
                ),
              ),
            ),
          ),
          BlocProvider(
            create: (context) => OfflineCounterBloc(
              getOfflineCountUseCase: GetOfflineCountUseCase(
                PostRepositoryImpl(
                  remoteDataSource: PostRemoteDataSourceImpl(dio),
                  localDataSource: widget.localDataSource,
                ),
              ),
            )..add(LoadOfflineCountEvent()),
          ),
          BlocProvider(
            create: (context) => SavePostBloc(
              toggleSavePostUseCase: ToggleSavePostUseCase(
                PostRepositoryImpl(
                  remoteDataSource: PostRemoteDataSourceImpl(dio),
                  localDataSource: widget.localDataSource,
                ),
              ),
              checkPostSavedUseCase: CheckPostSavedUseCase(
                PostRepositoryImpl(
                  remoteDataSource: PostRemoteDataSourceImpl(dio),
                  localDataSource: widget.localDataSource,
                ),
              ),
            ),
          ),
          BlocProvider(
            create: (context) => CommentsBloc(
              getCommentsUseCase: GetCommentsUseCase(
                PostRepositoryImpl(
                  remoteDataSource: PostRemoteDataSourceImpl(dio),
                  localDataSource: widget.localDataSource,
                ),
              ),
            ),
          ),
          BlocProvider(
            create: (context) => SavedPostsBloc(
              getSavedPostsUseCase: GetSavedPostsUseCase(
                PostRepositoryImpl(
                  remoteDataSource: PostRemoteDataSourceImpl(dio),
                  localDataSource: widget.localDataSource,
                ),
              ),
            ),
          ),
        ],
        child: MainApp(
          onLocaleChanged: _changeLocale,
          currentLocale: _currentLocale,
        ),
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}
