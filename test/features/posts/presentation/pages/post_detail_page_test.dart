import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tech_task/features/posts/domain/entities/post.dart';
import 'package:tech_task/features/posts/presentation/blocs/comments/comments_bloc.dart';
import 'package:tech_task/features/posts/presentation/blocs/save_post/save_post_bloc.dart';
import 'package:tech_task/features/posts/presentation/blocs/offline_counter/offline_counter_bloc.dart';
import 'package:tech_task/features/posts/presentation/pages/post_detail_page.dart';

class MockCommentsBloc extends Mock implements CommentsBloc {}

class MockSavePostBloc extends Mock implements SavePostBloc {}

class MockOfflineCounterBloc extends Mock implements OfflineCounterBloc {}

void main() {
  late MockCommentsBloc mockCommentsBloc;
  late MockSavePostBloc mockSavePostBloc;
  late MockOfflineCounterBloc mockOfflineCounterBloc;

  const testPost = Post(
    id: 1,
    userId: 1,
    title: 'Test Post',
    body: 'Test Body',
  );

  setUp(() {
    mockCommentsBloc = MockCommentsBloc();
    mockSavePostBloc = MockSavePostBloc();
    mockOfflineCounterBloc = MockOfflineCounterBloc();

    // Set up default states
    when(() => mockCommentsBloc.state).thenReturn(CommentsInitial());
    when(() => mockSavePostBloc.state).thenReturn(SavePostInitial());
    when(() => mockOfflineCounterBloc.state)
        .thenReturn(const OfflineCounterState(count: 0));

    // Set up streams
    when(() => mockCommentsBloc.stream).thenAnswer((_) => Stream.empty());
    when(() => mockSavePostBloc.stream).thenAnswer((_) => Stream.empty());
    when(() => mockOfflineCounterBloc.stream).thenAnswer((_) => Stream.empty());
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: MultiBlocProvider(
        providers: [
          BlocProvider<CommentsBloc>.value(value: mockCommentsBloc),
          BlocProvider<SavePostBloc>.value(value: mockSavePostBloc),
          BlocProvider<OfflineCounterBloc>.value(value: mockOfflineCounterBloc),
        ],
        child: PostDetailPage(post: testPost),
      ),
    );
  }

  testWidgets(
      'PostDetailPage should render without crashing when all BLoCs are provided',
      (WidgetTester tester) async {
    // Arrange & Act
    await tester.pumpWidget(createWidgetUnderTest());

    // Assert
    expect(find.text('Test Post'), findsOneWidget);
    expect(find.text('Test Body'), findsOneWidget);
    expect(find.text('User 1'), findsOneWidget);

    // Verify BLoCs were called
    verify(() => mockCommentsBloc.add(any())).called(1);
    verify(() => mockSavePostBloc.add(any())).called(1);
  });

  testWidgets('PostDetailPage should display save button correctly',
      (WidgetTester tester) async {
    // Arrange & Act
    await tester.pumpWidget(createWidgetUnderTest());

    // Assert
    expect(find.text('Save'), findsOneWidget);
    expect(find.byIcon(Icons.bookmark_border_rounded), findsOneWidget);
  });

  testWidgets('PostDetailPage should handle SavePostBloc state changes',
      (WidgetTester tester) async {
    // Arrange
    when(() => mockSavePostBloc.state)
        .thenReturn(SavePostSaved(post: testPost));

    // Act
    await tester.pumpWidget(createWidgetUnderTest());

    // Assert
    expect(find.text('Saved'), findsOneWidget);
    expect(find.byIcon(Icons.bookmark_rounded), findsOneWidget);
  });
}
