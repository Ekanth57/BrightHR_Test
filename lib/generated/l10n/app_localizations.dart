import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es')
  ];

  /// The title of the application
  ///
  /// In en, this message translates to:
  /// **'Tech Task'**
  String get appTitle;

  /// Label for Posts tab
  ///
  /// In en, this message translates to:
  /// **'Posts'**
  String get tabPosts;

  /// Label for Favorites tab
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get tabFavorites;

  /// Label for Saved tab
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get tabSaved;

  /// Label for Profile tab
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// Title for Posts page
  ///
  /// In en, this message translates to:
  /// **'Posts'**
  String get postsTitle;

  /// Tooltip for refresh posts button
  ///
  /// In en, this message translates to:
  /// **'Refresh posts'**
  String get refreshPosts;

  /// Generic error message
  ///
  /// In en, this message translates to:
  /// **'Oops! Something went wrong'**
  String get errorSomethingWrong;

  /// Button label for retry actions
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// Message when no posts are available
  ///
  /// In en, this message translates to:
  /// **'No posts found'**
  String get noPostsFound;

  /// Instruction for pull to refresh
  ///
  /// In en, this message translates to:
  /// **'Pull down to refresh and try again'**
  String get pullToRefresh;

  /// Label showing user ID
  ///
  /// In en, this message translates to:
  /// **'User {userId}'**
  String userLabel(int userId);

  /// Label showing post number
  ///
  /// In en, this message translates to:
  /// **'Post #{postId}'**
  String postNumber(int postId);

  /// Title for Saved Posts page
  ///
  /// In en, this message translates to:
  /// **'Saved Posts'**
  String get savedPostsTitle;

  /// Tooltip for refresh saved posts button
  ///
  /// In en, this message translates to:
  /// **'Refresh saved posts'**
  String get refreshSavedPosts;

  /// Title when no saved posts are available
  ///
  /// In en, this message translates to:
  /// **'No Saved Posts'**
  String get noSavedPosts;

  /// Description for empty saved posts state
  ///
  /// In en, this message translates to:
  /// **'Start saving posts for offline reading by tapping the bookmark icon on any post.'**
  String get noSavedPostsDescription;

  /// Button to navigate to posts list
  ///
  /// In en, this message translates to:
  /// **'Browse Posts'**
  String get browsePosts;

  /// Error message for saved posts loading failure
  ///
  /// In en, this message translates to:
  /// **'Error Loading Saved Posts'**
  String get errorLoadingSavedPosts;

  /// Label for saved status
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// Button label to save post
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// Snackbar message when post is saved
  ///
  /// In en, this message translates to:
  /// **'Post saved for offline reading'**
  String get postSavedOffline;

  /// Snackbar message when post is removed from saved
  ///
  /// In en, this message translates to:
  /// **'Post removed from saved'**
  String get postRemovedFromSaved;

  /// Tooltip for share post button
  ///
  /// In en, this message translates to:
  /// **'Share post'**
  String get sharePost;

  /// Tooltip for more options button
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get moreOptions;

  /// Button label for like action
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get like;

  /// Button label for share action
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// Section title for comments
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get comments;

  /// Button label to load comments
  ///
  /// In en, this message translates to:
  /// **'Load Comments'**
  String get loadComments;

  /// Title for coming soon dialog
  ///
  /// In en, this message translates to:
  /// **'Coming Soon!'**
  String get featureComingSoon;

  /// Description for coming soon features
  ///
  /// In en, this message translates to:
  /// **'This feature is under development and will be available in a future update.'**
  String get featureUnderDevelopment;

  /// Button label for notification subscription
  ///
  /// In en, this message translates to:
  /// **'Notify me'**
  String get notifyMe;

  /// Status message for offline availability
  ///
  /// In en, this message translates to:
  /// **'Available offline'**
  String get availableOffline;

  /// Tooltip for save post button
  ///
  /// In en, this message translates to:
  /// **'Save post'**
  String get savePost;

  /// Tooltip for unsave post button
  ///
  /// In en, this message translates to:
  /// **'Unsave post'**
  String get unsavePost;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
