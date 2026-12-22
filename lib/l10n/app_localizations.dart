import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'clio'**
  String get appTitle;

  /// No description provided for @projectsTitle.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get projectsTitle;

  /// No description provided for @toggleSidebar.
  ///
  /// In en, this message translates to:
  /// **'Toggle sidebar ({shortcut})'**
  String toggleSidebar(String shortcut);

  /// No description provided for @addProject.
  ///
  /// In en, this message translates to:
  /// **'Add project'**
  String get addProject;

  /// No description provided for @noProjects.
  ///
  /// In en, this message translates to:
  /// **'No projects yet. Add a folder to get started.'**
  String get noProjects;

  /// No description provided for @removeProject.
  ///
  /// In en, this message translates to:
  /// **'Remove project'**
  String get removeProject;

  /// No description provided for @hideProject.
  ///
  /// In en, this message translates to:
  /// **'Hide project'**
  String get hideProject;

  /// No description provided for @unhideProject.
  ///
  /// In en, this message translates to:
  /// **'Unhide project'**
  String get unhideProject;

  /// No description provided for @hiddenProjectsHeader.
  ///
  /// In en, this message translates to:
  /// **'Hidden ({count})'**
  String hiddenProjectsHeader(int count);

  /// No description provided for @removeProjectConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{name}\" from clio? Sessions for this project will be closed.'**
  String removeProjectConfirm(String name);

  /// No description provided for @searchFoldersHint.
  ///
  /// In en, this message translates to:
  /// **'Search folders…'**
  String get searchFoldersHint;

  /// No description provided for @fromClaudeHistory.
  ///
  /// In en, this message translates to:
  /// **'From your Claude history'**
  String get fromClaudeHistory;

  /// No description provided for @browseForFolder.
  ///
  /// In en, this message translates to:
  /// **'Browse for folder…'**
  String get browseForFolder;

  /// No description provided for @projectAlreadyAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get projectAlreadyAdded;

  /// No description provided for @noProjectSuggestions.
  ///
  /// In en, this message translates to:
  /// **'No previous Claude folders found. Browse for one instead.'**
  String get noProjectSuggestions;

  /// No description provided for @chatCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No chats} =1{1 chat} other{{count} chats}}'**
  String chatCount(int count);

  /// No description provided for @promptCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 prompt} other{{count} prompts}}'**
  String promptCount(int count);

  /// No description provided for @previousChatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Previous chats'**
  String get previousChatsTitle;

  /// No description provided for @previousChatsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Reopen a conversation from this folder — it picks up where you left off.'**
  String get previousChatsSubtitle;

  /// No description provided for @restorePreviousChat.
  ///
  /// In en, this message translates to:
  /// **'Restore previous chat'**
  String get restorePreviousChat;

  /// No description provided for @restorePreviousChatCount.
  ///
  /// In en, this message translates to:
  /// **'Restore previous chat ({count})'**
  String restorePreviousChatCount(int count);

  /// No description provided for @noPreviousChats.
  ///
  /// In en, this message translates to:
  /// **'No previous chats for this folder.'**
  String get noPreviousChats;

  /// No description provided for @timeJustNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get timeJustNow;

  /// No description provided for @timeMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}m ago'**
  String timeMinutesAgo(int count);

  /// No description provided for @timeHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}h ago'**
  String timeHoursAgo(int count);

  /// No description provided for @timeDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}d ago'**
  String timeDaysAgo(int count);

  /// No description provided for @timeWeeksAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}w ago'**
  String timeWeeksAgo(int count);

  /// No description provided for @sessionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get sessionsTitle;

  /// No description provided for @newSession.
  ///
  /// In en, this message translates to:
  /// **'New session'**
  String get newSession;

  /// No description provided for @noSessions.
  ///
  /// In en, this message translates to:
  /// **'No sessions yet. Start one to launch Claude here.'**
  String get noSessions;

  /// No description provided for @noSessionSelected.
  ///
  /// In en, this message translates to:
  /// **'Select or create a session to begin.'**
  String get noSessionSelected;

  /// No description provided for @resumeSession.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resumeSession;

  /// No description provided for @removeSession.
  ///
  /// In en, this message translates to:
  /// **'Close session'**
  String get removeSession;

  /// No description provided for @sessionStarting.
  ///
  /// In en, this message translates to:
  /// **'Starting Claude…'**
  String get sessionStarting;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @defaultAccount.
  ///
  /// In en, this message translates to:
  /// **'Default account'**
  String get defaultAccount;

  /// No description provided for @accountLabel.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountLabel;

  /// No description provided for @addAccount.
  ///
  /// In en, this message translates to:
  /// **'Add account…'**
  String get addAccount;

  /// No description provided for @addAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to another Claude account. Its chats and login are kept separate.'**
  String get addAccountSubtitle;

  /// No description provided for @accountNameHint.
  ///
  /// In en, this message translates to:
  /// **'Account name (e.g. Work)'**
  String get accountNameHint;

  /// No description provided for @chooseFolder.
  ///
  /// In en, this message translates to:
  /// **'Choose existing folder…'**
  String get chooseFolder;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @removeAccount.
  ///
  /// In en, this message translates to:
  /// **'Remove account'**
  String get removeAccount;

  /// No description provided for @removeAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{name}\" from clio? Its sessions will restart without their chat history. The login folder is left on disk.'**
  String removeAccountConfirm(String name);

  /// No description provided for @accountSwitchHint.
  ///
  /// In en, this message translates to:
  /// **'New sessions use this account'**
  String get accountSwitchHint;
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
