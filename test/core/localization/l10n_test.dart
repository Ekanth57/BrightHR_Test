import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tech_task/core/localization/l10n.dart';
import 'package:tech_task/generated/l10n/app_localizations.dart';

void main() {
  group('AppLocalizations', () {
    testWidgets('should provide English translations by default',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('en', ''),
          ],
          home: Builder(
            builder: (context) {
              final l10n = AppLocalizations.of(context)!;

              return Scaffold(
                body: Column(
                  children: [
                    Text(l10n.appTitle),
                    Text(l10n.tabPosts),
                    Text(l10n.tabFavorites),
                    Text(l10n.tabSaved),
                    Text(l10n.tabProfile),
                  ],
                ),
              );
            },
          ),
        ),
      );

      expect(find.text('Tech Task'), findsOneWidget);
      expect(find.text('Posts'), findsOneWidget);
      expect(find.text('Favorites'), findsOneWidget);
      expect(find.text('Saved'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
    });

    testWidgets('should provide Spanish translations', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('es', ''),
          ],
          locale: const Locale('es', ''),
          home: Builder(
            builder: (context) {
              final l10n = AppLocalizations.of(context)!;

              return Scaffold(
                body: Column(
                  children: [
                    Text(l10n.appTitle),
                    Text(l10n.tabPosts),
                    Text(l10n.tabFavorites),
                    Text(l10n.tabSaved),
                    Text(l10n.tabProfile),
                  ],
                ),
              );
            },
          ),
        ),
      );

      expect(find.text('Tarea Técnica'), findsOneWidget);
      expect(find.text('Publicaciones'), findsOneWidget);
      expect(find.text('Favoritos'), findsOneWidget);
      expect(find.text('Guardados'), findsOneWidget);
      expect(find.text('Perfil'), findsOneWidget);
    });

    testWidgets('should handle parameterized translations', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('en', ''),
          ],
          home: Builder(
            builder: (context) {
              final l10n = AppLocalizations.of(context)!;

              return Scaffold(
                body: Column(
                  children: [
                    Text(l10n.userLabel(1)),
                    Text(l10n.postNumber(42)),
                  ],
                ),
              );
            },
          ),
        ),
      );

      expect(find.text('User 1'), findsOneWidget);
      expect(find.text('Post #42'), findsOneWidget);
    });

    testWidgets('should handle parameterized translations in Spanish',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('es', ''),
          ],
          locale: const Locale('es', ''),
          home: Builder(
            builder: (context) {
              final l10n = AppLocalizations.of(context)!;

              return Scaffold(
                body: Column(
                  children: [
                    Text(l10n.userLabel(1)),
                    Text(l10n.postNumber(42)),
                  ],
                ),
              );
            },
          ),
        ),
      );

      expect(find.text('Usuario 1'), findsOneWidget);
      expect(find.text('Publicación #42'), findsOneWidget);
    });
  });

  group('LocalizationExtension', () {
    testWidgets('should provide easy access to AppLocalizations',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('en', ''),
          ],
          home: Builder(
            builder: (context) {
              // Test the extension method
              final title = context.l10n.appTitle;

              return Scaffold(
                body: Text(title),
              );
            },
          ),
        ),
      );

      expect(find.text('Tech Task'), findsOneWidget);
    });
  });

  group('AppLocales', () {
    test('should define supported locales correctly', () {
      expect(AppLocales.supportedLocales.length, 2);
      expect(AppLocales.supportedLocales[0], const Locale('en', ''));
      expect(AppLocales.supportedLocales[1], const Locale('es', ''));
    });

    test('should define fallback locale correctly', () {
      expect(AppLocales.fallbackLocale, const Locale('en', ''));
    });
  });
}
