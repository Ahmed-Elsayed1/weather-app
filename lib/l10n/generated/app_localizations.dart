import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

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
/// import 'generated/app_localizations.dart';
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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Weather App'**
  String get appTitle;

  /// No description provided for @appSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Check current weather for any city'**
  String get appSubtitle;

  /// No description provided for @cityNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Enter city name'**
  String get cityNameLabel;

  /// No description provided for @cityNameHint.
  ///
  /// In en, this message translates to:
  /// **'Cairo, London, New York'**
  String get cityNameHint;

  /// No description provided for @searchButton.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchButton;

  /// No description provided for @emptyCityError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a city name.'**
  String get emptyCityError;

  /// No description provided for @emptyStateTitle.
  ///
  /// In en, this message translates to:
  /// **'Search for a city'**
  String get emptyStateTitle;

  /// No description provided for @emptyInstruction.
  ///
  /// In en, this message translates to:
  /// **'Enter a city name above to see the current weather.'**
  String get emptyInstruction;

  /// No description provided for @invalidCityTitle.
  ///
  /// In en, this message translates to:
  /// **'City not found'**
  String get invalidCityTitle;

  /// No description provided for @invalidCityError.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find that city. Check the spelling and try again.'**
  String get invalidCityError;

  /// No description provided for @networkErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Request failed'**
  String get networkErrorTitle;

  /// No description provided for @networkError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load weather. Check your internet connection and try again.'**
  String get networkError;

  /// No description provided for @serviceErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Weather unavailable'**
  String get serviceErrorTitle;

  /// No description provided for @serviceError.
  ///
  /// In en, this message translates to:
  /// **'The weather service is unavailable. Please try again.'**
  String get serviceError;

  /// No description provided for @retryButton.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryButton;

  /// No description provided for @loadingWeather.
  ///
  /// In en, this message translates to:
  /// **'Fetching weather data...'**
  String get loadingWeather;

  /// No description provided for @loadingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Please wait'**
  String get loadingSubtitle;

  /// No description provided for @savedDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved Weather'**
  String get savedDataTitle;

  /// No description provided for @offlineModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Offline Mode'**
  String get offlineModeTitle;

  /// No description provided for @cachedStartupMessage.
  ///
  /// In en, this message translates to:
  /// **'Showing last saved data'**
  String get cachedStartupMessage;

  /// No description provided for @cachedOfflineMessage.
  ///
  /// In en, this message translates to:
  /// **'Showing last saved data'**
  String get cachedOfflineMessage;

  /// No description provided for @cachedServiceMessage.
  ///
  /// In en, this message translates to:
  /// **'Showing last saved data while the service is unavailable'**
  String get cachedServiceMessage;

  /// No description provided for @lastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated: {timestamp}'**
  String lastUpdated(String timestamp);

  /// No description provided for @temperatureCelsius.
  ///
  /// In en, this message translates to:
  /// **'{temperature}°C'**
  String temperatureCelsius(String temperature);

  /// No description provided for @weatherIconLabel.
  ///
  /// In en, this message translates to:
  /// **'Weather condition: {description}'**
  String weatherIconLabel(String description);
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
