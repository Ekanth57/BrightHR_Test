import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tech_task/features/posts/domain/entities/post.dart';
import 'package:tech_task/features/posts/presentation/blocs/post_list/post_list_bloc.dart';
import 'package:tech_task/features/posts/presentation/blocs/save_post/save_post_bloc.dart';
import 'package:tech_task/features/posts/presentation/blocs/comments/comments_bloc.dart';
import 'package:tech_task/features/posts/presentation/blocs/offline_counter/offline_counter_bloc.dart';
import 'package:tech_task/features/posts/presentation/blocs/saved_posts/saved_posts_bloc.dart';
import 'package:tech_task/features/posts/presentation/blocs/saved_posts/saved_posts_event.dart';
import 'package:tech_task/features/posts/presentation/blocs/saved_posts/saved_posts_state.dart';
import 'package:tech_task/features/posts/presentation/pages/posts_list_page.dart';
import 'package:tech_task/generated/l10n/app_localizations.dart';

class MockPostListBloc extends Mock implements PostListBloc {}

class MockSavePostBloc extends Mock implements SavePostBloc {}

class MockCommentsBloc extends Mock implements CommentsBloc {}

class MockOfflineCounterBloc extends Mock implements OfflineCounterBloc {}

class MockSavedPostsBloc extends Mock implements SavedPostsBloc {}

// Fake classes for events
class FakePostListEvent extends Fake implements PostListEvent {}

class FakeSavePostEvent extends Fake implements SavePostEvent {}

class FakeToggleSavePostEvent extends Fake implements ToggleSavePostEvent {}

class FakeCheckPostSavedEvent extends Fake implements CheckPostSavedEvent {}

class FakeCommentsEvent extends Fake implements CommentsEvent {}

class FakeOfflineCounterEvent extends Fake implements OfflineCounterEvent {}

class FakeSavedPostsEvent extends Fake implements SavedPostsEvent {}

void main() {
  setUpAll(() {
    registerFallbackValue(FakePostListEvent());
    registerFallbackValue(FakeSavePostEvent());
    registerFallbackValue(FakeToggleSavePostEvent());
    registerFallbackValue(FakeCheckPostSavedEvent());
    registerFallbackValue(FakeCommentsEvent());
    registerFallbackValue(FakeOfflineCounterEvent());
    registerFallbackValue(FakeSavedPostsEvent());
  });

  late MockPostListBloc mockPostListBloc;
  late MockSavePostBloc mockSavePostBloc;
  late MockCommentsBloc mockCommentsBloc;
  late MockOfflineCounterBloc mockOfflineCounterBloc;
  late MockSavedPostsBloc mockSavedPostsBloc;

  const testPosts = [
    Post(
      id: 1,
      userId: 1,
      title: 'Test Post 1',
      body: 'This is the first test post body',
    ),
    Post(
      id: 2,
      userId: 2,
      title: 'Test Post 2',
      body: 'This is the second test post body',
    ),
  ];

  setUp(() {
    mockPostListBloc = MockPostListBloc();
    mockSavePostBloc = MockSavePostBloc();
    mockCommentsBloc = MockCommentsBloc();
    mockOfflineCounterBloc = MockOfflineCounterBloc();
    mockSavedPostsBloc = MockSavedPostsBloc();

    // Set up default states
    when(() => mockPostListBloc.state).thenReturn(PostListInitial());
    when(() => mockSavePostBloc.state).thenReturn(SavePostInitial());
    when(() => mockCommentsBloc.state).thenReturn(CommentsInitial());
    when(() => mockOfflineCounterBloc.state)
        .thenReturn(const OfflineCounterState(count: 0));
    when(() => mockSavedPostsBloc.state).thenReturn(SavedPostsInitial());

    // Set up streams
    when(() => mockPostListBloc.stream)
        .thenAnswer((_) => Stream<PostListState>.empty());
    when(() => mockSavePostBloc.stream)
        .thenAnswer((_) => Stream<SavePostState>.empty());
    when(() => mockCommentsBloc.stream)
        .thenAnswer((_) => Stream<CommentsState>.empty());
    when(() => mockOfflineCounterBloc.stream)
        .thenAnswer((_) => Stream<OfflineCounterState>.empty());
    when(() => mockSavedPostsBloc.stream)
        .thenAnswer((_) => Stream<SavedPostsState>.empty());

    // Set up add method to prevent exceptions
    when(() => mockPostListBloc.add(any())).thenReturn(null);
    when(() => mockSavePostBloc.add(any())).thenReturn(null);
    when(() => mockCommentsBloc.add(any())).thenReturn(null);
    when(() => mockOfflineCounterBloc.add(any())).thenReturn(null);
    when(() => mockSavedPostsBloc.add(any())).thenReturn(null);
  });

  Widget createWidgetUnderTest({bool showAppBar = true}) {
    return MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', ''),
      ],
      home: MultiBlocProvider(
        providers: [
          BlocProvider<PostListBloc>.value(value: mockPostListBloc),
          BlocProvider<SavePostBloc>.value(value: mockSavePostBloc),
          BlocProvider<CommentsBloc>.value(value: mockCommentsBloc),
          BlocProvider<OfflineCounterBloc>.value(value: mockOfflineCounterBloc),
          BlocProvider<SavedPostsBloc>.value(value: mockSavedPostsBloc),
        ],
        child: PostsListPage(showAppBar: showAppBar),
      ),
    );
  }

  group('PostsListPage Save Icon Tests', () {
    testWidgets('should display save icons on post cards when posts are loaded',
        (WidgetTester tester) async {
      // Arrange
      const loadedState = PostListLoaded(posts: testPosts);
      when(() => mockPostListBloc.state).thenReturn(loadedState);
      when(() => mockPostListBloc.stream)
          .thenAnswer((_) => Stream.value(loadedState));

      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pump(); // Allow time for stream to emit

      // Assert
      expect(find.byType(PostsListPage), findsOneWidget);

      // Should find bookmark icons (save buttons) on post cards
      expect(find.byIcon(Icons.bookmark_border_rounded), findsAtLeast(2));

      // Should find tooltips for save action
      final saveButtons = find.byTooltip('Save post');
      expect(saveButtons, findsAtLeast(2));
    });

    testWidgets('should show filled bookmark icon when post is saved',
        (WidgetTester tester) async {
      // Arrange
      const loadedState = PostListLoaded(posts: testPosts);
      final savedPostsState =
          SavedPostsLoaded(posts: [testPosts[0]]); // First post is saved

      when(() => mockPostListBloc.state).thenReturn(loadedState);
      when(() => mockPostListBloc.stream)
          .thenAnswer((_) => Stream.value(loadedState));
      when(() => mockSavedPostsBloc.state).thenReturn(savedPostsState);
      when(() => mockSavedPostsBloc.stream)
          .thenAnswer((_) => Stream.value(savedPostsState));

      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pump(); // Allow time for stream to emit

      // Assert
      // Should find at least one filled bookmark icon (saved state)
      expect(find.byIcon(Icons.bookmark_rounded), findsAtLeast(1));

      // Should find tooltip for unsave action
      expect(find.byTooltip('Unsave post'), findsAtLeast(1));
    });

    testWidgets('should trigger ToggleSavePostEvent when save icon is tapped',
        (WidgetTester tester) async {
      // Arrange
      const loadedState = PostListLoaded(posts: testPosts);
      when(() => mockPostListBloc.state).thenReturn(loadedState);
      when(() => mockPostListBloc.stream)
          .thenAnswer((_) => Stream.value(loadedState));

      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pump(); // Allow time for stream to emit

      // Find the first save button and tap it
      final saveButton = find.byIcon(Icons.bookmark_border_rounded).first;
      await tester.tap(saveButton);
      await tester.pump();

      // Assert - Should trigger ToggleSavePostEvent
      verify(() => mockSavePostBloc.add(any<ToggleSavePostEvent>())).called(1);
    });

    testWidgets('should show correct tooltip text for save and unsave actions',
        (WidgetTester tester) async {
      // Arrange
      const loadedState = PostListLoaded(posts: testPosts);
      final savedPostsState =
          SavedPostsLoaded(posts: [testPosts[0]]); // First post is saved

      when(() => mockPostListBloc.state).thenReturn(loadedState);
      when(() => mockPostListBloc.stream)
          .thenAnswer((_) => Stream.value(loadedState));
      when(() => mockSavedPostsBloc.state).thenReturn(savedPostsState);
      when(() => mockSavedPostsBloc.stream)
          .thenAnswer((_) => Stream.value(savedPostsState));

      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pump(); // Allow time for stream to emit

      // Assert - Should show filled bookmark for saved post
      expect(find.byIcon(Icons.bookmark_rounded), findsAtLeast(1));

      // Should show outline bookmarks for unsaved posts
      expect(find.byIcon(Icons.bookmark_border_rounded), findsAtLeast(1));
    });
  });
}
