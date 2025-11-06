import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tech_task/features/posts/domain/entities/post.dart';
import 'package:tech_task/features/posts/presentation/blocs/saved_posts/saved_posts_bloc.dart';
import 'package:tech_task/features/posts/presentation/blocs/saved_posts/saved_posts_state.dart';
import 'package:tech_task/features/posts/presentation/blocs/saved_posts/saved_posts_event.dart';
import 'package:tech_task/features/posts/presentation/blocs/offline_counter/offline_counter_bloc.dart';
import 'package:tech_task/features/posts/presentation/blocs/save_post/save_post_bloc.dart';
import 'package:tech_task/features/posts/presentation/blocs/comments/comments_bloc.dart';
import 'package:tech_task/features/posts/presentation/pages/saved_posts_page.dart';
import 'package:tech_task/generated/l10n/app_localizations.dart';

class MockSavedPostsBloc extends Mock implements SavedPostsBloc {}

class MockOfflineCounterBloc extends Mock implements OfflineCounterBloc {}

class MockSavePostBloc extends Mock implements SavePostBloc {}

class MockCommentsBloc extends Mock implements CommentsBloc {}

// Fake classes for events
class FakeSavedPostsEvent extends Fake implements SavedPostsEvent {}

class FakeOfflineCounterEvent extends Fake implements OfflineCounterEvent {}

class FakeSavePostEvent extends Fake implements SavePostEvent {}

class FakeCommentsEvent extends Fake implements CommentsEvent {}

class FakeLoadSavedPostsEvent extends Fake implements LoadSavedPostsEvent {}

class FakeRefreshSavedPostsEvent extends Fake
    implements RefreshSavedPostsEvent {}

void main() {
  setUpAll(() {
    // Register fallback values for mocktail
    registerFallbackValue(FakeSavedPostsEvent());
    registerFallbackValue(FakeOfflineCounterEvent());
    registerFallbackValue(FakeSavePostEvent());
    registerFallbackValue(FakeCommentsEvent());
    registerFallbackValue(FakeLoadSavedPostsEvent());
    registerFallbackValue(FakeRefreshSavedPostsEvent());
  });

  late MockSavedPostsBloc mockSavedPostsBloc;
  late MockOfflineCounterBloc mockOfflineCounterBloc;
  late MockSavePostBloc mockSavePostBloc;
  late MockCommentsBloc mockCommentsBloc;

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
    mockSavedPostsBloc = MockSavedPostsBloc();
    mockOfflineCounterBloc = MockOfflineCounterBloc();
    mockSavePostBloc = MockSavePostBloc();
    mockCommentsBloc = MockCommentsBloc();

    // Set up default states
    when(() => mockSavedPostsBloc.state).thenReturn(SavedPostsInitial());
    when(() => mockOfflineCounterBloc.state)
        .thenReturn(const OfflineCounterState(count: 0));
    when(() => mockSavePostBloc.state).thenReturn(SavePostInitial());
    when(() => mockCommentsBloc.state).thenReturn(CommentsInitial());

    // Set up streams with proper types
    when(() => mockSavedPostsBloc.stream)
        .thenAnswer((_) => Stream<SavedPostsState>.empty());
    when(() => mockOfflineCounterBloc.stream)
        .thenAnswer((_) => Stream<OfflineCounterState>.empty());
    when(() => mockSavePostBloc.stream)
        .thenAnswer((_) => Stream<SavePostState>.empty());
    when(() => mockCommentsBloc.stream)
        .thenAnswer((_) => Stream<CommentsState>.empty());

    // Set up add method to prevent exceptions
    when(() => mockSavedPostsBloc.add(any())).thenReturn(null);
    when(() => mockOfflineCounterBloc.add(any())).thenReturn(null);
    when(() => mockSavePostBloc.add(any())).thenReturn(null);
    when(() => mockCommentsBloc.add(any())).thenReturn(null);
  });

  Widget createWidgetUnderTest({
    VoidCallback? onNavigateToPostsTab,
    bool showAppBar = true,
  }) {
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
          BlocProvider<SavedPostsBloc>.value(value: mockSavedPostsBloc),
          BlocProvider<OfflineCounterBloc>.value(value: mockOfflineCounterBloc),
          BlocProvider<SavePostBloc>.value(value: mockSavePostBloc),
          BlocProvider<CommentsBloc>.value(value: mockCommentsBloc),
        ],
        child: SavedPostsPage(
          onNavigateToPostsTab: onNavigateToPostsTab,
          showAppBar: showAppBar,
        ),
      ),
    );
  }

  group('SavedPostsPage Widget Tests', () {
    testWidgets(
        'should render app bar when showAppBar is true and display page title',
        (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(createWidgetUnderTest());

      // Assert
      expect(find.byType(AppBar), findsOneWidget);
      expect(find.text('Saved Posts'), findsOneWidget);
      expect(find.byIcon(Icons.refresh_rounded), findsOneWidget);

      // Verify that LoadSavedPostsEvent is triggered on init
      verify(() => mockSavedPostsBloc.add(any<LoadSavedPostsEvent>()))
          .called(1);
    });

    testWidgets('should not render app bar when showAppBar is false',
        (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(createWidgetUnderTest(showAppBar: false));

      // Assert
      expect(find.byType(AppBar), findsNothing);

      // Still should trigger load event
      verify(() => mockSavedPostsBloc.add(any<LoadSavedPostsEvent>()))
          .called(1);
    });

    testWidgets('should display loading state with shimmer effect',
        (WidgetTester tester) async {
      // Arrange
      when(() => mockSavedPostsBloc.state).thenReturn(SavedPostsLoading());

      // Act
      await tester.pumpWidget(createWidgetUnderTest());

      // Assert
      expect(find.byType(RefreshIndicator), findsOneWidget);
      expect(find.byType(ListView), findsOneWidget);

      // Should show loading state - we can verify by checking scaffold content
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('should display loaded state with saved posts',
        (WidgetTester tester) async {
      // Arrange
      const loadedState = SavedPostsLoaded(posts: testPosts);
      when(() => mockSavedPostsBloc.state).thenReturn(loadedState);
      when(() => mockSavedPostsBloc.stream)
          .thenAnswer((_) => Stream.value(loadedState));

      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pump(); // Allow time for stream to emit

      // Assert
      expect(find.byType(RefreshIndicator), findsOneWidget);
      expect(find.byType(ListView), findsOneWidget);

      // Should display post titles
      expect(find.text('Test Post 1'), findsOneWidget);
      expect(find.text('Test Post 2'), findsOneWidget);

      // Should display user avatars
      expect(find.byType(CircleAvatar), findsAtLeast(2));

      // Should display post cards
      expect(find.byType(Card), findsAtLeast(2));
    });

    testWidgets('should display empty state when no posts are saved',
        (WidgetTester tester) async {
      // Arrange
      when(() => mockSavedPostsBloc.state).thenReturn(SavedPostsEmpty());
      when(() => mockSavedPostsBloc.stream)
          .thenAnswer((_) => Stream.value(SavedPostsEmpty()));

      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pump(); // Allow time for stream to emit

      // Assert
      expect(find.byType(RefreshIndicator), findsOneWidget);
      expect(find.byIcon(Icons.bookmark_border_rounded), findsOneWidget);
      expect(find.text('No Saved Posts'), findsOneWidget);
      expect(find.text('Browse Posts'), findsOneWidget);
      // FilledButton.tonalIcon creates a different widget type, so we look for the button by text
      expect(find.widgetWithText(InkWell, 'Browse Posts'), findsOneWidget);
    });

    testWidgets('should display error state with error message',
        (WidgetTester tester) async {
      // Arrange
      const errorMessage = 'Failed to load saved posts';
      const errorState = SavedPostsError(message: errorMessage);
      when(() => mockSavedPostsBloc.state).thenReturn(errorState);
      when(() => mockSavedPostsBloc.stream)
          .thenAnswer((_) => Stream.value(errorState));

      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pump(); // Allow time for stream to emit

      // Assert
      expect(find.byType(RefreshIndicator), findsOneWidget);
      expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
      expect(find.text('Error Loading Saved Posts'), findsOneWidget);
      expect(find.text(errorMessage), findsOneWidget);
      expect(find.text('Try Again'), findsOneWidget);
      // FilledButton.tonalIcon creates a different widget type, so we look for the button by text
      expect(find.widgetWithText(InkWell, 'Try Again'), findsOneWidget);
    });

    testWidgets('should trigger refresh when pull-to-refresh is used',
        (WidgetTester tester) async {
      // Arrange
      when(() => mockSavedPostsBloc.state)
          .thenReturn(const SavedPostsLoaded(posts: testPosts));

      // Act
      await tester.pumpWidget(createWidgetUnderTest());

      // Find the RefreshIndicator and trigger pull-to-refresh
      await tester.fling(find.byType(ListView), const Offset(0, 300), 1000);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      // Assert - Should trigger refresh event
      verify(() => mockSavedPostsBloc.add(any<LoadSavedPostsEvent>()))
          .called(greaterThan(1)); // Called once on init + once on refresh
    });

    testWidgets('should trigger refresh when refresh button is tapped',
        (WidgetTester tester) async {
      // Arrange
      when(() => mockSavedPostsBloc.state)
          .thenReturn(const SavedPostsLoaded(posts: testPosts));

      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.tap(find.byIcon(Icons.refresh_rounded));
      await tester.pump();

      // Assert - Should trigger additional refresh event
      verify(() => mockSavedPostsBloc.add(any<LoadSavedPostsEvent>()))
          .called(greaterThan(1)); // Called once on init + once on button tap
    });

    testWidgets(
        'should call onNavigateToPostsTab when browse posts button is tapped',
        (WidgetTester tester) async {
      // Arrange
      when(() => mockSavedPostsBloc.state).thenReturn(SavedPostsEmpty());
      when(() => mockSavedPostsBloc.stream)
          .thenAnswer((_) => Stream.value(SavedPostsEmpty()));

      var callbackTriggered = false;
      void mockCallback() {
        callbackTriggered = true;
      }

      // Act
      await tester.pumpWidget(
        createWidgetUnderTest(onNavigateToPostsTab: mockCallback),
      );
      await tester.pump(); // Allow time for stream to emit

      await tester.tap(find.widgetWithText(InkWell, 'Browse Posts'));
      await tester.pump();

      // Assert
      expect(callbackTriggered, true);
    });

    testWidgets('should handle offline counter bloc listener',
        (WidgetTester tester) async {
      // Arrange
      when(() => mockSavedPostsBloc.state)
          .thenReturn(const SavedPostsLoaded(posts: testPosts));

      // Act
      await tester.pumpWidget(createWidgetUnderTest());

      // Assert - Should have BlocListener set up
      expect(find.byType(BlocListener<OfflineCounterBloc, OfflineCounterState>),
          findsOneWidget);
      verify(() => mockSavedPostsBloc.add(any<LoadSavedPostsEvent>()))
          .called(1);
    });

    testWidgets('should navigate to post detail when post card is tapped',
        (WidgetTester tester) async {
      // Arrange
      when(() => mockSavedPostsBloc.state)
          .thenReturn(const SavedPostsLoaded(posts: testPosts));

      // Act
      await tester.pumpWidget(createWidgetUnderTest());

      // Assert - Verify SavedPostsPage is rendered
      expect(find.byType(SavedPostsPage), findsOneWidget);

      // Find the first post card and tap it
      final postCard = find.byType(InkWell).first;
      await tester.tap(postCard);
      await tester.pump();

      // Assert - Should not crash the app (if we get here, the tap worked)
      // The actual navigation behavior would be tested with proper Navigator mocking
    });

    testWidgets('should handle try again button tap in error state',
        (WidgetTester tester) async {
      // Arrange
      const errorMessage = 'Network error';
      when(() => mockSavedPostsBloc.state)
          .thenReturn(const SavedPostsError(message: errorMessage));

      // Act
      await tester.pumpWidget(createWidgetUnderTest());

      // Find and tap the "Try Again" button
      await tester.tap(find.text('Try Again'));
      await tester.pump();

      // Assert - Should trigger refresh
      verify(() => mockSavedPostsBloc.add(any<LoadSavedPostsEvent>()))
          .called(greaterThan(1)); // Called on init + on try again
    });

    testWidgets('should display correct localized strings',
        (WidgetTester tester) async {
      // Arrange
      when(() => mockSavedPostsBloc.state).thenReturn(SavedPostsEmpty());

      // Act
      await tester.pumpWidget(createWidgetUnderTest());

      // Assert - Check for localized strings
      expect(find.text('Saved Posts'), findsOneWidget);
      expect(find.text('No Saved Posts'), findsOneWidget);
      expect(find.text('Browse Posts'), findsOneWidget);
    });

    testWidgets('should show correct user avatars for posts',
        (WidgetTester tester) async {
      // Arrange
      when(() => mockSavedPostsBloc.state)
          .thenReturn(const SavedPostsLoaded(posts: testPosts));

      // Act
      await tester.pumpWidget(createWidgetUnderTest());

      // Assert
      final avatars =
          tester.widgetList<CircleAvatar>(find.byType(CircleAvatar));
      expect(avatars.length, equals(2));

      // Check if avatars contain user IDs
      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
    });
  });
}
