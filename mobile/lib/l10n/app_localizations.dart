import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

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
    Locale('tr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Pregnancy Risk'**
  String get appTitle;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get login;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get register;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'No account yet? Create one'**
  String get noAccount;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get haveAccount;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @birthDate.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get birthDate;

  /// No description provided for @pregnancyStart.
  ///
  /// In en, this message translates to:
  /// **'First day of last period'**
  String get pregnancyStart;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'optional'**
  String get optional;

  /// No description provided for @pickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get pickDate;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get invalidEmail;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordTooShort;

  /// No description provided for @welcomeTagline.
  ///
  /// In en, this message translates to:
  /// **'Track your vital signs and understand your pregnancy risk.'**
  String get welcomeTagline;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get tabHistory;

  /// No description provided for @tabTrends.
  ///
  /// In en, this message translates to:
  /// **'Trends'**
  String get tabTrends;

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// No description provided for @hello.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String hello(Object name);

  /// No description provided for @pregnancyWeek.
  ///
  /// In en, this message translates to:
  /// **'Week {week} of pregnancy'**
  String pregnancyWeek(Object week);

  /// No description provided for @noPregnancyDate.
  ///
  /// In en, this message translates to:
  /// **'Add your pregnancy date in Profile to see your week'**
  String get noPregnancyDate;

  /// No description provided for @latestAssessment.
  ///
  /// In en, this message translates to:
  /// **'Latest assessment'**
  String get latestAssessment;

  /// No description provided for @noMeasurements.
  ///
  /// In en, this message translates to:
  /// **'No measurements yet'**
  String get noMeasurements;

  /// No description provided for @noMeasurementsHint.
  ///
  /// In en, this message translates to:
  /// **'Add your first measurement to get a risk assessment.'**
  String get noMeasurementsHint;

  /// No description provided for @newMeasurement.
  ///
  /// In en, this message translates to:
  /// **'New measurement'**
  String get newMeasurement;

  /// No description provided for @last30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get last30Days;

  /// No description provided for @measurementsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} measurements'**
  String measurementsCount(Object count);

  /// No description provided for @systolic.
  ///
  /// In en, this message translates to:
  /// **'Systolic BP'**
  String get systolic;

  /// No description provided for @diastolic.
  ///
  /// In en, this message translates to:
  /// **'Diastolic BP'**
  String get diastolic;

  /// No description provided for @bloodSugar.
  ///
  /// In en, this message translates to:
  /// **'Blood sugar'**
  String get bloodSugar;

  /// No description provided for @bodyTemp.
  ///
  /// In en, this message translates to:
  /// **'Body temperature'**
  String get bodyTemp;

  /// No description provided for @heartRate.
  ///
  /// In en, this message translates to:
  /// **'Heart rate'**
  String get heartRate;

  /// No description provided for @age.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get age;

  /// No description provided for @bpmUnit.
  ///
  /// In en, this message translates to:
  /// **'bpm'**
  String get bpmUnit;

  /// No description provided for @rangeError.
  ///
  /// In en, this message translates to:
  /// **'Must be between {min} and {max}'**
  String rangeError(Object min, Object max);

  /// No description provided for @diastolicLower.
  ///
  /// In en, this message translates to:
  /// **'Must be lower than systolic'**
  String get diastolicLower;

  /// No description provided for @assess.
  ///
  /// In en, this message translates to:
  /// **'Assess risk'**
  String get assess;

  /// No description provided for @result.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get result;

  /// No description provided for @riskLow.
  ///
  /// In en, this message translates to:
  /// **'Low risk'**
  String get riskLow;

  /// No description provided for @riskMid.
  ///
  /// In en, this message translates to:
  /// **'Medium risk'**
  String get riskMid;

  /// No description provided for @riskHigh.
  ///
  /// In en, this message translates to:
  /// **'High risk'**
  String get riskHigh;

  /// No description provided for @probabilities.
  ///
  /// In en, this message translates to:
  /// **'Model confidence'**
  String get probabilities;

  /// No description provided for @whyTitle.
  ///
  /// In en, this message translates to:
  /// **'Why this result?'**
  String get whyTitle;

  /// No description provided for @whySubtitle.
  ///
  /// In en, this message translates to:
  /// **'How much each value pushed the prediction towards \"{risk}\" (SHAP).'**
  String whySubtitle(Object risk);

  /// No description provided for @raises.
  ///
  /// In en, this message translates to:
  /// **'raises'**
  String get raises;

  /// No description provided for @lowers.
  ///
  /// In en, this message translates to:
  /// **'lowers'**
  String get lowers;

  /// No description provided for @alerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get alerts;

  /// No description provided for @alert_hypertension.
  ///
  /// In en, this message translates to:
  /// **'Blood pressure is 140/90 mmHg or higher. Contact your doctor.'**
  String get alert_hypertension;

  /// No description provided for @alert_severe_hypertension.
  ///
  /// In en, this message translates to:
  /// **'Blood pressure is 160/110 mmHg or higher. Seek medical care today.'**
  String get alert_severe_hypertension;

  /// No description provided for @alert_fever.
  ///
  /// In en, this message translates to:
  /// **'Fever (38 °C or higher).'**
  String get alert_fever;

  /// No description provided for @alert_tachycardia.
  ///
  /// In en, this message translates to:
  /// **'Heart rate is above 120 bpm.'**
  String get alert_tachycardia;

  /// No description provided for @alert_bradycardia.
  ///
  /// In en, this message translates to:
  /// **'Heart rate is below 50 bpm.'**
  String get alert_bradycardia;

  /// No description provided for @alert_high_blood_sugar.
  ///
  /// In en, this message translates to:
  /// **'Blood sugar is 11.1 mmol/L (200 mg/dL) or higher.'**
  String get alert_high_blood_sugar;

  /// No description provided for @alert_high_risk.
  ///
  /// In en, this message translates to:
  /// **'The model rates this measurement as high risk.'**
  String get alert_high_risk;

  /// No description provided for @alert_repeated_high_risk.
  ///
  /// In en, this message translates to:
  /// **'High risk in two measurements in a row. Please contact your doctor.'**
  String get alert_repeated_high_risk;

  /// No description provided for @disclaimer.
  ///
  /// In en, this message translates to:
  /// **'For information only. This is not a diagnosis; always consult your doctor or midwife.'**
  String get disclaimer;

  /// No description provided for @modelInfo.
  ///
  /// In en, this message translates to:
  /// **'Model: {name} v{version}'**
  String modelInfo(Object name, Object version);

  /// No description provided for @deleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete measurement?'**
  String get deleteTitle;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @deleted.
  ///
  /// In en, this message translates to:
  /// **'Measurement deleted'**
  String get deleted;

  /// No description provided for @bpChartTitle.
  ///
  /// In en, this message translates to:
  /// **'Blood pressure'**
  String get bpChartTitle;

  /// No description provided for @riskChartTitle.
  ///
  /// In en, this message translates to:
  /// **'Probability of high risk'**
  String get riskChartTitle;

  /// No description provided for @notEnoughData.
  ///
  /// In en, this message translates to:
  /// **'Add at least two measurements to see trends.'**
  String get notEnoughData;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String days(Object days);

  /// No description provided for @report.
  ///
  /// In en, this message translates to:
  /// **'PDF report (last 30 days)'**
  String get report;

  /// No description provided for @reportHint.
  ///
  /// In en, this message translates to:
  /// **'Take it to your next check-up'**
  String get reportHint;

  /// No description provided for @importData.
  ///
  /// In en, this message translates to:
  /// **'Import from CSV / Excel'**
  String get importData;

  /// No description provided for @importHint.
  ///
  /// In en, this message translates to:
  /// **'Columns: systolic_bp, diastolic_bp, blood_sugar, body_temp, heart_rate'**
  String get importHint;

  /// No description provided for @importDone.
  ///
  /// In en, this message translates to:
  /// **'{count} measurements imported'**
  String importDone(Object count);

  /// No description provided for @importErrors.
  ///
  /// In en, this message translates to:
  /// **'{count} rows skipped'**
  String importErrors(Object count);

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get logout;

  /// No description provided for @editPregnancy.
  ///
  /// In en, this message translates to:
  /// **'Update pregnancy date'**
  String get editPregnancy;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get error;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About the model'**
  String get about;

  /// No description provided for @aboutText.
  ///
  /// In en, this message translates to:
  /// **'An artificial neural network trained on 451 unique records of the UCI Maternal Health Risk dataset. It is compared against logistic regression, random forest and XGBoost. Expect around 66% accuracy: use it as a tracking aid, not a diagnosis.'**
  String get aboutText;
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
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
