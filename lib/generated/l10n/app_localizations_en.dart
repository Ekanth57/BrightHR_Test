// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Tech Task';

  @override
  String get tabPosts => 'Posts';

  @override
  String get tabFavorites => 'Favorites';

  @override
  String get tabSaved => 'Saved';

  @override
  String get tabProfile => 'Profile';

  @override
  String get postsTitle => 'Posts';

  @override
  String get refreshPosts => 'Refresh posts';

  @override
  String get errorSomethingWrong => 'Oops! Something went wrong';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get noPostsFound => 'No posts found';

  @override
  String get pullToRefresh => 'Pull down to refresh and try again';

  @override
  String userLabel(int userId) {
    return 'User $userId';
  }

  @override
  String postNumber(int postId) {
    return 'Post #$postId';
  }

  @override
  String get savedPostsTitle => 'Saved Posts';

  @override
  String get refreshSavedPosts => 'Refresh saved posts';

  @override
  String get noSavedPosts => 'No Saved Posts';

  @override
  String get noSavedPostsDescription =>
      'Start saving posts for offline reading by tapping the bookmark icon on any post.';

  @override
  String get browsePosts => 'Browse Posts';

  @override
  String get errorLoadingSavedPosts => 'Error Loading Saved Posts';

  @override
  String get saved => 'Saved';

  @override
  String get save => 'Save';

  @override
  String get postSavedOffline => 'Post saved for offline reading';

  @override
  String get postRemovedFromSaved => 'Post removed from saved';

  @override
  String get sharePost => 'Share post';

  @override
  String get moreOptions => 'More options';

  @override
  String get like => 'Like';

  @override
  String get share => 'Share';

  @override
  String get comments => 'Comments';

  @override
  String get loadComments => 'Load Comments';

  @override
  String get featureComingSoon => 'Coming Soon!';

  @override
  String get featureUnderDevelopment =>
      'This feature is under development and will be available in a future update.';

  @override
  String get notifyMe => 'Notify me';

  @override
  String get availableOffline => 'Available offline';

  @override
  String get savePost => 'Save post';

  @override
  String get unsavePost => 'Unsave post';
}
