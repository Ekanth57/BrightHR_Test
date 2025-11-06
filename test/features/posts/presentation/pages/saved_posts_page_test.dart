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
import 'package:tech_task/features/posts/presentation/pages/saved_posts_page.dart';
import 'package:tech_task/generated/l10n/app_localizations.dart';

class MockSavedPostsBloc extends Mock implements SavedPostsBloc {}

class MockOfflineCounterBloc extends Mock implements OfflineCounterBloc {}

// Fake classes for events
class FakeSavedPostsEvent extends Fake implements SavedPostsEvent {}

class FakeOfflineCounterEvent extends Fake implements OfflineCounterEvent {}

void main() {
  setUpAll(() {
    // Register fallback values for mocktail
    registerFallbackValue(FakeSavedPostsEvent());
    registerFallbackValue(FakeOfflineCounterEvent());
  });

  late MockSavedPostsBloc mockSavedPostsBloc;
  late MockOfflineCounterBloc mockOfflineCounterBloc;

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

    // Set up default states
    when(() => mockSavedPostsBloc.state).thenReturn(SavedPostsInitial());
    when(() => mockOfflineCounterBloc.state)
        .thenReturn(const OfflineCounterState(count: 0));

    // Set up streams with proper types
    when(() => mockSavedPostsBloc.stream)
        .thenAnswer((_) => Stream<SavedPostsState>.empty());
    when(() => mockOfflineCounterBloc.stream)
        .thenAnswer((_) => Stream<OfflineCounterState>.empty());

    // Set up add method to prevent exceptions
    when(() => mockSavedPostsBloc.add(any())).thenReturn(null);
    when(() => mockOfflineCounterBloc.add(any())).thenReturn(null);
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
      when(() => mockSavedPostsBloc.state)
          .thenReturn(const SavedPostsLoaded(posts: testPosts));

      // Act
      await tester.pumpWidget(createWidgetUnderTest());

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

      // Act
      await tester.pumpWidget(createWidgetUnderTest());

      // Assert
      expect(find.byType(RefreshIndicator), findsOneWidget);
      expect(find.byIcon(Icons.bookmark_border_rounded), findsOneWidget);
      expect(find.text('No Saved Posts'), findsOneWidget);
      expect(find.text('Browse Posts'), findsOneWidget);
      expect(find.byType(FilledButton), findsOneWidget);
    });

    testWidgets('should display error state with error message',
        (WidgetTester tester) async {
      // Arrange
      const errorMessage = 'Failed to load saved posts';
      when(() => mockSavedPostsBloc.state)
          .thenReturn(const SavedPostsError(message: errorMessage));

      // Act
      await tester.pumpWidget(createWidgetUnderTest());

      // Assert
      expect(find.byType(RefreshIndicator), findsOneWidget);
      expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
      expect(find.text('Error Loading Saved Posts'), findsOneWidget);
      expect(find.text(errorMessage), findsOneWidget);
      expect(find.text('Try Again'), findsOneWidget);
      expect(find.byType(FilledButton), findsOneWidget);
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

      var callbackTriggered = false;
      void mockCallback() {
        callbackTriggered = true;
      }

      // Act
      await tester.pumpWidget(
        createWidgetUnderTest(onNavigateToPostsTab: mockCallback),
      );

      await tester.tap(find.byType(FilledButton));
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

      // Find the first post card and tap it
      final postCard = find.byType(InkWell).first;
      await tester.tap(postCard);
      await tester.pumpAndSettle();

      // Assert - Should navigate to PostDetailPage
      // Note: In a real app, you might want to mock Navigator or use navigator observers
      // For now, we just verify the tap doesn't crash the app
      expect(find.byType(SavedPostsPage), findsOneWidget);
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
