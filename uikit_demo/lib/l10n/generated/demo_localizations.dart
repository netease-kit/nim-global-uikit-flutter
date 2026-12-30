import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'demo_localizations_ar.dart';
import 'demo_localizations_en.dart';
import 'demo_localizations_fr.dart';
import 'demo_localizations_ja.dart';
import 'demo_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of DemoLocalizations
/// returned by `DemoLocalizations.of(context)`.
///
/// Applications need to include `DemoLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/demo_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: DemoLocalizations.localizationsDelegates,
///   supportedLocales: DemoLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the DemoLocalizations.supportedLocales
/// property.
abstract class DemoLocalizations {
  DemoLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static DemoLocalizations? of(BuildContext context) {
    return Localizations.of<DemoLocalizations>(context, DemoLocalizations);
  }

  static const LocalizationsDelegate<DemoLocalizations> delegate =
      _DemoLocalizationsDelegate();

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
    Locale('ar'),
    Locale('en'),
    Locale('fr'),
    Locale('ja'),
    Locale('zh')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'CommsEase'**
  String get appTitle;

  /// No description provided for @moduleEntries.
  ///
  /// In en, this message translates to:
  /// **'Module entries'**
  String get moduleEntries;

  /// No description provided for @customerChat.
  ///
  /// In en, this message translates to:
  /// **'Customer Chat'**
  String get customerChat;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginTitle;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get registerTitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPasswordLabel;

  /// No description provided for @codeLabel.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get codeLabel;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginButton;

  /// No description provided for @registerButton.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get registerButton;

  /// No description provided for @switchToRegister.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get switchToRegister;

  /// No description provided for @switchToLogin.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get switchToLogin;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get invalidEmail;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters.'**
  String get passwordTooShort;

  /// No description provided for @passwordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get passwordMismatch;

  /// No description provided for @codeTooShort.
  ///
  /// In en, this message translates to:
  /// **'Enter the verification code.'**
  String get codeTooShort;

  /// No description provided for @loginFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign in failed. Check your email and password.'**
  String get loginFailed;

  /// No description provided for @registerFailed.
  ///
  /// In en, this message translates to:
  /// **'Registration failed.'**
  String get registerFailed;

  /// No description provided for @registerSuccess.
  ///
  /// In en, this message translates to:
  /// **'Registration succeeded. Please sign in.'**
  String get registerSuccess;

  /// No description provided for @networkError.
  ///
  /// In en, this message translates to:
  /// **'Network error. Please try again.'**
  String get networkError;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get logout;

  /// No description provided for @unreadTotal.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get unreadTotal;

  /// No description provided for @initializing.
  ///
  /// In en, this message translates to:
  /// **'Initializing...'**
  String get initializing;

  /// No description provided for @welcomeTagline.
  ///
  /// In en, this message translates to:
  /// **'The reliable IM cloud service'**
  String get welcomeTagline;

  /// No description provided for @signInRegister.
  ///
  /// In en, this message translates to:
  /// **'Sign in / Register'**
  String get signInRegister;

  /// No description provided for @emailLogin.
  ///
  /// In en, this message translates to:
  /// **'Email sign in'**
  String get emailLogin;

  /// No description provided for @nodeSelection.
  ///
  /// In en, this message translates to:
  /// **'Node selection'**
  String get nodeSelection;

  /// No description provided for @accountLogin.
  ///
  /// In en, this message translates to:
  /// **'Sign in with accid and Token'**
  String get accountLogin;

  /// No description provided for @privateConfig.
  ///
  /// In en, this message translates to:
  /// **'Private configuration'**
  String get privateConfig;

  /// No description provided for @loginInProgress.
  ///
  /// In en, this message translates to:
  /// **'Signing in...'**
  String get loginInProgress;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneNumber;

  /// No description provided for @regionCode.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get regionCode;

  /// No description provided for @getCode.
  ///
  /// In en, this message translates to:
  /// **'Get code'**
  String get getCode;

  /// No description provided for @accountId.
  ///
  /// In en, this message translates to:
  /// **'Account ID'**
  String get accountId;

  /// No description provided for @accidLabel.
  ///
  /// In en, this message translates to:
  /// **'accid'**
  String get accidLabel;

  /// No description provided for @token.
  ///
  /// In en, this message translates to:
  /// **'Token'**
  String get token;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Cloud IM'**
  String get welcomeTitle;

  /// No description provided for @me.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get me;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About Yunxin'**
  String get about;

  /// No description provided for @messageReadReceipts.
  ///
  /// In en, this message translates to:
  /// **'Message read receipts'**
  String get messageReadReceipts;

  /// No description provided for @earpieceMode.
  ///
  /// In en, this message translates to:
  /// **'Earpiece mode'**
  String get earpieceMode;

  /// No description provided for @messageNotifications.
  ///
  /// In en, this message translates to:
  /// **'Message notifications'**
  String get messageNotifications;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @clearCache.
  ///
  /// In en, this message translates to:
  /// **'Clear cache'**
  String get clearCache;

  /// No description provided for @privateConfiguration.
  ///
  /// In en, this message translates to:
  /// **'Private configuration'**
  String get privateConfiguration;

  /// No description provided for @pushConfiguration.
  ///
  /// In en, this message translates to:
  /// **'Push configuration'**
  String get pushConfiguration;

  /// No description provided for @translation.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get translation;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @chinese.
  ///
  /// In en, this message translates to:
  /// **'Chinese'**
  String get chinese;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @newMessageNotification.
  ///
  /// In en, this message translates to:
  /// **'New message notification'**
  String get newMessageNotification;

  /// No description provided for @ring.
  ///
  /// In en, this message translates to:
  /// **'Ring'**
  String get ring;

  /// No description provided for @vibrate.
  ///
  /// In en, this message translates to:
  /// **'Vibrate'**
  String get vibrate;

  /// No description provided for @showNotificationDetails.
  ///
  /// In en, this message translates to:
  /// **'Show notification details'**
  String get showNotificationDetails;

  /// No description provided for @targetLanguage.
  ///
  /// In en, this message translates to:
  /// **'Target language'**
  String get targetLanguage;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select language'**
  String get selectLanguage;

  /// No description provided for @autoTranslate.
  ///
  /// In en, this message translates to:
  /// **'Auto translate'**
  String get autoTranslate;

  /// No description provided for @cacheSize.
  ///
  /// In en, this message translates to:
  /// **'Cache size'**
  String get cacheSize;

  /// No description provided for @clearSdkCache.
  ///
  /// In en, this message translates to:
  /// **'Clear SDK file cache'**
  String get clearSdkCache;

  /// No description provided for @clearChatHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear all chat history'**
  String get clearChatHistory;

  /// No description provided for @clearChatHistoryConfirm.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone. Continue?'**
  String get clearChatHistoryConfirm;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @chatHistoryCleared.
  ///
  /// In en, this message translates to:
  /// **'Chat history cleared'**
  String get chatHistoryCleared;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @enablePrivateConfig.
  ///
  /// In en, this message translates to:
  /// **'Enable private configuration'**
  String get enablePrivateConfig;

  /// No description provided for @jsonConfiguration.
  ///
  /// In en, this message translates to:
  /// **'JSON configuration'**
  String get jsonConfiguration;

  /// No description provided for @invalidJson.
  ///
  /// In en, this message translates to:
  /// **'Invalid JSON'**
  String get invalidJson;

  /// No description provided for @saveAndRestart.
  ///
  /// In en, this message translates to:
  /// **'Save and restart'**
  String get saveAndRestart;

  /// No description provided for @restartRequired.
  ///
  /// In en, this message translates to:
  /// **'Restart required'**
  String get restartRequired;

  /// No description provided for @restartRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Configuration is saved. Sign out and restart the app to apply it.'**
  String get restartRequiredMessage;

  /// No description provided for @later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get later;

  /// No description provided for @enablePushConfig.
  ///
  /// In en, this message translates to:
  /// **'Enable push configuration'**
  String get enablePushConfig;

  /// No description provided for @pushConfigSaved.
  ///
  /// In en, this message translates to:
  /// **'Push configuration saved'**
  String get pushConfigSaved;

  /// No description provided for @defaultNode.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaultNode;

  /// No description provided for @testNode.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get testNode;

  /// No description provided for @overseasNode.
  ///
  /// In en, this message translates to:
  /// **'Overseas (Singapore)'**
  String get overseasNode;

  /// No description provided for @privateNode.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get privateNode;

  /// No description provided for @myProfile.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get myProfile;

  /// No description provided for @agreeTerms.
  ///
  /// In en, this message translates to:
  /// **'I agree to the '**
  String get agreeTerms;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// No description provided for @accountTokenRequired.
  ///
  /// In en, this message translates to:
  /// **'accid and token are required.'**
  String get accountTokenRequired;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPassword;

  /// No description provided for @searchRegion.
  ///
  /// In en, this message translates to:
  /// **'Search region'**
  String get searchRegion;

  /// No description provided for @followSystem.
  ///
  /// In en, this message translates to:
  /// **'Follow system'**
  String get followSystem;

  /// No description provided for @french.
  ///
  /// In en, this message translates to:
  /// **'Français'**
  String get french;

  /// No description provided for @japanese.
  ///
  /// In en, this message translates to:
  /// **'日本語'**
  String get japanese;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get arabic;

  /// No description provided for @defaultSkin.
  ///
  /// In en, this message translates to:
  /// **'Default skin'**
  String get defaultSkin;

  /// No description provided for @demoSkin.
  ///
  /// In en, this message translates to:
  /// **'Demo skin'**
  String get demoSkin;

  /// No description provided for @skin.
  ///
  /// In en, this message translates to:
  /// **'Skin'**
  String get skin;
}

class _DemoLocalizationsDelegate
    extends LocalizationsDelegate<DemoLocalizations> {
  const _DemoLocalizationsDelegate();

  @override
  Future<DemoLocalizations> load(Locale locale) {
    return SynchronousFuture<DemoLocalizations>(
        lookupDemoLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'fr', 'ja', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_DemoLocalizationsDelegate old) => false;
}

DemoLocalizations lookupDemoLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return DemoLocalizationsAr();
    case 'en':
      return DemoLocalizationsEn();
    case 'fr':
      return DemoLocalizationsFr();
    case 'ja':
      return DemoLocalizationsJa();
    case 'zh':
      return DemoLocalizationsZh();
  }

  throw FlutterError(
      'DemoLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
