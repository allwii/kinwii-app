import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_bn.dart';
import 'app_localizations_ca.dart';
import 'app_localizations_cs.dart';
import 'app_localizations_da.dart';
import 'app_localizations_de.dart';
import 'app_localizations_el.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fi.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_gu.dart';
import 'app_localizations_he.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_hr.dart';
import 'app_localizations_hu.dart';
import 'app_localizations_id.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_kn.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_ml.dart';
import 'app_localizations_mr.dart';
import 'app_localizations_ms.dart';
import 'app_localizations_nb.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_or.dart';
import 'app_localizations_pa.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ro.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_sk.dart';
import 'app_localizations_sl.dart';
import 'app_localizations_sv.dart';
import 'app_localizations_ta.dart';
import 'app_localizations_te.dart';
import 'app_localizations_th.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_uk.dart';
import 'app_localizations_ur.dart';
import 'app_localizations_vi.dart';
import 'app_localizations_zh.dart';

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
    Locale('ar'),
    Locale('bn'),
    Locale('ca'),
    Locale('cs'),
    Locale('da'),
    Locale('de'),
    Locale('el'),
    Locale('en'),
    Locale('es'),
    Locale('fi'),
    Locale('fr'),
    Locale('gu'),
    Locale('he'),
    Locale('hi'),
    Locale('hr'),
    Locale('hu'),
    Locale('id'),
    Locale('it'),
    Locale('ja'),
    Locale('kn'),
    Locale('ko'),
    Locale('ml'),
    Locale('mr'),
    Locale('ms'),
    Locale('nb'),
    Locale('nl'),
    Locale('or'),
    Locale('pa'),
    Locale('pl'),
    Locale('pt'),
    Locale('pt', 'PT'),
    Locale('ro'),
    Locale('ru'),
    Locale('sk'),
    Locale('sl'),
    Locale('sv'),
    Locale('ta'),
    Locale('te'),
    Locale('th'),
    Locale('tr'),
    Locale('uk'),
    Locale('ur'),
    Locale('vi'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant')
  ];

  /// App name. Never translate.
  ///
  /// In en, this message translates to:
  /// **'Kinwii'**
  String get appTitle;

  /// Onboarding, 'What are you working toward?' screen: option tile for goals about starting or growing a business. Short, fits one line on a phone.
  ///
  /// In en, this message translates to:
  /// **'Build a business'**
  String get onboardingCategoryBusiness;

  /// Onboarding category option tile: goals about learning a difficult skill (a language, coding, an instrument). Short.
  ///
  /// In en, this message translates to:
  /// **'Master a skill'**
  String get onboardingCategorySkill;

  /// Onboarding category option tile: health and fitness goals. Short.
  ///
  /// In en, this message translates to:
  /// **'Get fit'**
  String get onboardingCategoryFitness;

  /// Onboarding category option tile: career goals (promotion, new job). Short, first person.
  ///
  /// In en, this message translates to:
  /// **'Grow my career'**
  String get onboardingCategoryCareer;

  /// Onboarding category option tile: personal finance goals (saving, paying off debt, investing). One or two words.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get onboardingCategoryMoney;

  /// Onboarding category option tile: any goal that fits none of the other categories. Short.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get onboardingCategoryOther;

  /// Onboarding 'Name your goal' screen: tappable suggestion chip for the 'business' category. Tapping it fills the goal field, so it becomes the user's goal title. First person, written as a goal the user wants done in about 12 weeks. Short. Adapt amounts, units, currency and examples (e.g. Spanish, guitar) to what is natural for the locale.
  ///
  /// In en, this message translates to:
  /// **'Get my first 10 paying customers'**
  String get onboardingSuggestBusiness1;

  /// Onboarding 'Name your goal' screen: tappable suggestion chip for the 'business' category. Tapping it fills the goal field, so it becomes the user's goal title. First person, written as a goal the user wants done in about 12 weeks. Short. Adapt amounts, units, currency and examples (e.g. Spanish, guitar) to what is natural for the locale.
  ///
  /// In en, this message translates to:
  /// **'Launch my product'**
  String get onboardingSuggestBusiness2;

  /// Onboarding 'Name your goal' screen: tappable suggestion chip for the 'business' category. Tapping it fills the goal field, so it becomes the user's goal title. First person, written as a goal the user wants done in about 12 weeks. Short. Adapt amounts, units, currency and examples (e.g. Spanish, guitar) to what is natural for the locale.
  ///
  /// In en, this message translates to:
  /// **'Reach \$1,000 in monthly revenue'**
  String get onboardingSuggestBusiness3;

  /// Onboarding 'Name your goal' screen: tappable suggestion chip for the 'skill' category. Tapping it fills the goal field, so it becomes the user's goal title. First person, written as a goal the user wants done in about 12 weeks. Short. Adapt amounts, units, currency and examples (e.g. Spanish, guitar) to what is natural for the locale.
  ///
  /// In en, this message translates to:
  /// **'Become conversational in Spanish'**
  String get onboardingSuggestSkill1;

  /// Onboarding 'Name your goal' screen: tappable suggestion chip for the 'skill' category. Tapping it fills the goal field, so it becomes the user's goal title. First person, written as a goal the user wants done in about 12 weeks. Short. Adapt amounts, units, currency and examples (e.g. Spanish, guitar) to what is natural for the locale.
  ///
  /// In en, this message translates to:
  /// **'Ship my first app'**
  String get onboardingSuggestSkill2;

  /// Onboarding 'Name your goal' screen: tappable suggestion chip for the 'skill' category. Tapping it fills the goal field, so it becomes the user's goal title. First person, written as a goal the user wants done in about 12 weeks. Short. Adapt amounts, units, currency and examples (e.g. Spanish, guitar) to what is natural for the locale.
  ///
  /// In en, this message translates to:
  /// **'Play 10 songs on guitar'**
  String get onboardingSuggestSkill3;

  /// Onboarding 'Name your goal' screen: tappable suggestion chip for the 'fitness' category. Tapping it fills the goal field, so it becomes the user's goal title. First person, written as a goal the user wants done in about 12 weeks. Short. Adapt amounts, units, currency and examples (e.g. Spanish, guitar) to what is natural for the locale.
  ///
  /// In en, this message translates to:
  /// **'Run a 10K'**
  String get onboardingSuggestFitness1;

  /// Onboarding 'Name your goal' screen: tappable suggestion chip for the 'fitness' category. Tapping it fills the goal field, so it becomes the user's goal title. First person, written as a goal the user wants done in about 12 weeks. Short. Adapt amounts, units, currency and examples (e.g. Spanish, guitar) to what is natural for the locale.
  ///
  /// In en, this message translates to:
  /// **'Work out 3 times a week'**
  String get onboardingSuggestFitness2;

  /// Onboarding 'Name your goal' screen: tappable suggestion chip for the 'fitness' category. Tapping it fills the goal field, so it becomes the user's goal title. First person, written as a goal the user wants done in about 12 weeks. Short. Adapt amounts, units, currency and examples (e.g. Spanish, guitar) to what is natural for the locale.
  ///
  /// In en, this message translates to:
  /// **'Lose 5 kg the healthy way'**
  String get onboardingSuggestFitness3;

  /// Onboarding 'Name your goal' screen: tappable suggestion chip for the 'career' category. Tapping it fills the goal field, so it becomes the user's goal title. First person, written as a goal the user wants done in about 12 weeks. Short. Adapt amounts, units, currency and examples (e.g. Spanish, guitar) to what is natural for the locale.
  ///
  /// In en, this message translates to:
  /// **'Get promoted'**
  String get onboardingSuggestCareer1;

  /// Onboarding 'Name your goal' screen: tappable suggestion chip for the 'career' category. Tapping it fills the goal field, so it becomes the user's goal title. First person, written as a goal the user wants done in about 12 weeks. Short. Adapt amounts, units, currency and examples (e.g. Spanish, guitar) to what is natural for the locale.
  ///
  /// In en, this message translates to:
  /// **'Land a new job I love'**
  String get onboardingSuggestCareer2;

  /// Onboarding 'Name your goal' screen: tappable suggestion chip for the 'career' category. Tapping it fills the goal field, so it becomes the user's goal title. First person, written as a goal the user wants done in about 12 weeks. Short. Adapt amounts, units, currency and examples (e.g. Spanish, guitar) to what is natural for the locale.
  ///
  /// In en, this message translates to:
  /// **'Lead my first big project'**
  String get onboardingSuggestCareer3;

  /// Onboarding 'Name your goal' screen: tappable suggestion chip for the 'money' category. Tapping it fills the goal field, so it becomes the user's goal title. First person, written as a goal the user wants done in about 12 weeks. Short. Adapt amounts, units, currency and examples (e.g. Spanish, guitar) to what is natural for the locale.
  ///
  /// In en, this message translates to:
  /// **'Save a 3-month emergency fund'**
  String get onboardingSuggestMoney1;

  /// Onboarding 'Name your goal' screen: tappable suggestion chip for the 'money' category. Tapping it fills the goal field, so it becomes the user's goal title. First person, written as a goal the user wants done in about 12 weeks. Short. Adapt amounts, units, currency and examples (e.g. Spanish, guitar) to what is natural for the locale.
  ///
  /// In en, this message translates to:
  /// **'Pay off my credit card'**
  String get onboardingSuggestMoney2;

  /// Onboarding 'Name your goal' screen: tappable suggestion chip for the 'money' category. Tapping it fills the goal field, so it becomes the user's goal title. First person, written as a goal the user wants done in about 12 weeks. Short. Adapt amounts, units, currency and examples (e.g. Spanish, guitar) to what is natural for the locale.
  ///
  /// In en, this message translates to:
  /// **'Start investing monthly'**
  String get onboardingSuggestMoney3;

  /// Onboarding 'Name your goal' screen: tappable suggestion chip for the 'other (any kind of personal goal)' category. Tapping it fills the goal field, so it becomes the user's goal title. First person, written as a goal the user wants done in about 12 weeks. Short. Adapt amounts, units, currency and examples (e.g. Spanish, guitar) to what is natural for the locale.
  ///
  /// In en, this message translates to:
  /// **'Write a book'**
  String get onboardingSuggestOther1;

  /// Onboarding 'Name your goal' screen: tappable suggestion chip for the 'other (any kind of personal goal)' category. Tapping it fills the goal field, so it becomes the user's goal title. First person, written as a goal the user wants done in about 12 weeks. Short. Adapt amounts, units, currency and examples (e.g. Spanish, guitar) to what is natural for the locale.
  ///
  /// In en, this message translates to:
  /// **'Build a daily writing habit'**
  String get onboardingSuggestOther2;

  /// Onboarding 'Name your goal' screen: tappable suggestion chip for the 'other (any kind of personal goal)' category. Tapping it fills the goal field, so it becomes the user's goal title. First person, written as a goal the user wants done in about 12 weeks. Short. Adapt amounts, units, currency and examples (e.g. Spanish, guitar) to what is natural for the locale.
  ///
  /// In en, this message translates to:
  /// **'Finish my degree'**
  String get onboardingSuggestOther3;

  /// Onboarding 'What's been getting in the way?' screen: a multi-select option describing a struggle, in the user's own first-person voice. Also shown struck through above its matching benefit later. Keep to one or two lines.
  ///
  /// In en, this message translates to:
  /// **'Busy, but not getting anywhere'**
  String get onboardingStruggleBusy;

  /// Onboarding benefits screen: bold headline of what Kinwii does about the struggle "Busy, but not getting anywhere". Short, a few words.
  ///
  /// In en, this message translates to:
  /// **'Three focus tasks a day'**
  String get onboardingStruggleBusyBenefit;

  /// Onboarding benefits screen: one sentence under the headline "Three focus tasks a day", explaining how Kinwii helps. Tone: calm, plain, second person, never hype.
  ///
  /// In en, this message translates to:
  /// **'Each one tied to a weekly priority, so busy work turns into progress.'**
  String get onboardingStruggleBusyDetail;

  /// Onboarding 'What's been getting in the way?' screen: a multi-select option describing a struggle, in the user's own first-person voice. Also shown struck through above its matching benefit later. Keep to one or two lines.
  ///
  /// In en, this message translates to:
  /// **'My goals fade after a few weeks'**
  String get onboardingStruggleFading;

  /// Onboarding benefits screen: bold headline of what Kinwii does about the struggle "My goals fade after a few weeks". Short, a few words.
  ///
  /// In en, this message translates to:
  /// **'Your goal in every week'**
  String get onboardingStruggleFadingBenefit;

  /// Onboarding benefits screen: one sentence under the headline "Your goal in every week", explaining how Kinwii helps. Tone: calm, plain, second person, never hype.
  ///
  /// In en, this message translates to:
  /// **'Each week starts from your goal and why, so it never drifts out of sight.'**
  String get onboardingStruggleFadingDetail;

  /// Onboarding 'What's been getting in the way?' screen: a multi-select option describing a struggle, in the user's own first-person voice. Also shown struck through above its matching benefit later. Keep to one or two lines.
  ///
  /// In en, this message translates to:
  /// **'My plans fall apart midweek'**
  String get onboardingStruggleMidweek;

  /// Onboarding benefits screen: bold headline of what Kinwii does about the struggle "My plans fall apart midweek". Short, a few words.
  ///
  /// In en, this message translates to:
  /// **'Plans that bend, not break'**
  String get onboardingStruggleMidweekBenefit;

  /// Onboarding benefits screen: one sentence under the headline "Plans that bend, not break", explaining how Kinwii helps. Tone: calm, plain, second person, never hype.
  ///
  /// In en, this message translates to:
  /// **'Unfinished tasks move forward, and the weekly review shows what keeps slipping.'**
  String get onboardingStruggleMidweekDetail;

  /// Onboarding 'What's been getting in the way?' screen: a multi-select option describing a struggle, in the user's own first-person voice. Also shown struck through above its matching benefit later. Keep to one or two lines.
  ///
  /// In en, this message translates to:
  /// **'I keep repeating the same mistakes'**
  String get onboardingStruggleMistakes;

  /// Onboarding benefits screen: bold headline of what Kinwii does about the struggle "I keep repeating the same mistakes". Short, a few words.
  ///
  /// In en, this message translates to:
  /// **'Mistakes become improvements'**
  String get onboardingStruggleMistakesBenefit;

  /// Onboarding benefits screen: one sentence under the headline "Mistakes become improvements", explaining how Kinwii helps. Tone: calm, plain, second person, never hype.
  ///
  /// In en, this message translates to:
  /// **'Five minutes each evening turns what went wrong into tomorrow\'s task.'**
  String get onboardingStruggleMistakesDetail;

  /// Onboarding 'What's been getting in the way?' screen: a multi-select option describing a struggle, in the user's own first-person voice. Also shown struck through above its matching benefit later. Keep to one or two lines.
  ///
  /// In en, this message translates to:
  /// **'My journal is a wall of text'**
  String get onboardingStruggleJournal;

  /// Onboarding benefits screen: bold headline of what Kinwii does about the struggle "My journal is a wall of text". Short, a few words.
  ///
  /// In en, this message translates to:
  /// **'A journal you can use'**
  String get onboardingStruggleJournalBenefit;

  /// Onboarding benefits screen: one sentence under the headline "A journal you can use", explaining how Kinwii helps. Tone: calm, plain, second person, never hype.
  ///
  /// In en, this message translates to:
  /// **'Learnings, mistakes and improvements, sorted and searchable by goal.'**
  String get onboardingStruggleJournalDetail;

  /// Onboarding 'What's been getting in the way?' screen: a multi-select option describing a struggle, in the user's own first-person voice. Also shown struck through above its matching benefit later. Keep to one or two lines.
  ///
  /// In en, this message translates to:
  /// **'Too much to do, no idea where to start'**
  String get onboardingStruggleOverwhelm;

  /// Onboarding benefits screen: bold headline of what Kinwii does about the struggle "Too much to do, no idea where to start". Short, a few words.
  ///
  /// In en, this message translates to:
  /// **'Always know the next step'**
  String get onboardingStruggleOverwhelmBenefit;

  /// Onboarding benefits screen: one sentence under the headline "Always know the next step", explaining how Kinwii helps. Tone: calm, plain, second person, never hype.
  ///
  /// In en, this message translates to:
  /// **'Pick today\'s focus from this week\'s priorities in seconds.'**
  String get onboardingStruggleOverwhelmDetail;

  /// Onboarding first screen: large headline question to the user. Something hard = a business, a difficult skill, getting fit. Tone: calm, plain, second person, never hype.
  ///
  /// In en, this message translates to:
  /// **'Working on something hard?'**
  String get onboardingWelcomeTitle;

  /// Onboarding first screen: one-sentence pitch under the headline. Keep 'Kinwii' as is. Tone: calm, plain, second person, never hype.
  ///
  /// In en, this message translates to:
  /// **'Kinwii turns a big goal into what you do today, and helps you get a little better every evening.'**
  String get onboardingWelcomeBody;

  /// Onboarding first screen: small line next to a lock icon. All data stays on the device; no sign-up needed.
  ///
  /// In en, this message translates to:
  /// **'Private: everything stays on your phone. No account.'**
  String get onboardingWelcomePrivacy;

  /// Onboarding first screen: main button that starts the setup. Button, keep short.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingGetStarted;

  /// Onboarding first screen: text button to import a backup file exported earlier from Kinwii, instead of setting up from scratch. Short.
  ///
  /// In en, this message translates to:
  /// **'Restore from a backup'**
  String get onboardingRestoreBackup;

  /// Onboarding screen title above a list of goal categories (business, skill, fitness...).
  ///
  /// In en, this message translates to:
  /// **'What are you working toward?'**
  String get onboardingCategoryTitle;

  /// Onboarding category screen subtitle under the title.
  ///
  /// In en, this message translates to:
  /// **'Pick the closest. You can change everything later.'**
  String get onboardingCategorySubtitle;

  /// Onboarding screen title above a text field where the user types their main goal.
  ///
  /// In en, this message translates to:
  /// **'Name your goal'**
  String get onboardingGoalTitle;

  /// Onboarding goal screen subtitle: the goal should take about 12 weeks.
  ///
  /// In en, this message translates to:
  /// **'Something you want done in about 12 weeks.'**
  String get onboardingGoalSubtitle;

  /// Onboarding goal text field placeholder. The user completes the sentence. First person, ends with an ellipsis.
  ///
  /// In en, this message translates to:
  /// **'My goal is to…'**
  String get onboardingGoalHint;

  /// Onboarding goal screen: the goal's target date, followed by a 'Change' button. {date} is a short localized date like 'Mar 14'.
  ///
  /// In en, this message translates to:
  /// **'Target: {date}'**
  String onboardingGoalTarget(String date);

  /// Onboarding goal screen: small text button next to the target date that opens a date picker. One word.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get onboardingChange;

  /// Onboarding: main button to go to the next screen. Button, one word if possible.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinue;

  /// Onboarding screen title: asks why the user's goal matters to them personally.
  ///
  /// In en, this message translates to:
  /// **'Why does it matter to you?'**
  String get onboardingWhyTitle;

  /// Onboarding why screen subtitle. 'Your why' = the user's reason. Tone: calm, plain, second person, never hype.
  ///
  /// In en, this message translates to:
  /// **'On hard days, your why keeps you going. We\'ll show it on your goal.'**
  String get onboardingWhySubtitle;

  /// Onboarding why text field placeholder; the user completes the sentence with their reason.
  ///
  /// In en, this message translates to:
  /// **'Because…'**
  String get onboardingWhyHint;

  /// Onboarding why screen: tappable suggestion chip that fills in the user's reason for their goal. First person, short.
  ///
  /// In en, this message translates to:
  /// **'I want to be my own boss'**
  String get onboardingWhyOption1;

  /// Onboarding why screen: tappable suggestion chip that fills in the user's reason for their goal. First person, short.
  ///
  /// In en, this message translates to:
  /// **'I want to prove I can do it'**
  String get onboardingWhyOption2;

  /// Onboarding why screen: tappable suggestion chip that fills in the user's reason for their goal. First person, short.
  ///
  /// In en, this message translates to:
  /// **'I want more freedom'**
  String get onboardingWhyOption3;

  /// Onboarding why screen: tappable suggestion chip that fills in the user's reason for their goal. First person, short.
  ///
  /// In en, this message translates to:
  /// **'I want to feel proud of myself'**
  String get onboardingWhyOption4;

  /// Onboarding: text button to skip an optional question. One word.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// Onboarding screen title: choosing the evening reflection style.
  ///
  /// In en, this message translates to:
  /// **'How do you like to reflect?'**
  String get onboardingReflectTitle;

  /// Onboarding reflection style screen subtitle.
  ///
  /// In en, this message translates to:
  /// **'Each evening takes about 5 minutes. You can switch any time.'**
  String get onboardingReflectSubtitle;

  /// Onboarding reflection style option title: answer guided questions each evening. Short.
  ///
  /// In en, this message translates to:
  /// **'Answer a few questions'**
  String get onboardingReflectPrompts;

  /// Onboarding reflection style option detail: the example questions the user answers each evening, in the user's first-person voice.
  ///
  /// In en, this message translates to:
  /// **'How was my mood? What did I learn? What went wrong? What will I do differently? What did I decide?'**
  String get onboardingReflectPromptsDetail;

  /// Onboarding reflection style option title: free journaling instead of questions. Short.
  ///
  /// In en, this message translates to:
  /// **'Write freely'**
  String get onboardingReflectFree;

  /// Onboarding reflection style option detail for free writing. Kinwii (the app) extracts learnings, mistakes and improvements from the text on the device.
  ///
  /// In en, this message translates to:
  /// **'A blank page, like a journal. Kinwii pulls out your learnings, mistakes and improvements.'**
  String get onboardingReflectFreeDetail;

  /// Onboarding screen title: the user's first week plan (weekly priorities and today's first task), drafted for them and editable.
  ///
  /// In en, this message translates to:
  /// **'Your first week'**
  String get onboardingFirstWeekTitle;

  /// Onboarding first week screen subtitle. {goal} is the goal the user typed. Use the locale's quotation marks.
  ///
  /// In en, this message translates to:
  /// **'For \"{goal}\". Edit anything.'**
  String onboardingFirstWeekSubtitle(String goal);

  /// Onboarding first week screen: small all-caps section label above the week's priorities (2-3 goals for this week). {week} is the week's date range like 'Mar 3 – 9'. Use capitals only if the script has them.
  ///
  /// In en, this message translates to:
  /// **'THIS WEEK\'S PRIORITIES · {week}'**
  String onboardingThisWeeksPriorities(String week);

  /// Onboarding first week screen: text button that adds another weekly priority field. Short.
  ///
  /// In en, this message translates to:
  /// **'Add a priority'**
  String get onboardingAddPriority;

  /// Onboarding first week screen: small all-caps section label above the field for the first task to focus on today. Use capitals only if the script has them.
  ///
  /// In en, this message translates to:
  /// **'TODAY\'S FIRST FOCUS'**
  String get onboardingTodaysFirstFocus;

  /// Onboarding first week screen: placeholder for today's first task field.
  ///
  /// In en, this message translates to:
  /// **'The smallest next step you can do today'**
  String get onboardingFirstTaskHint;

  /// Onboarding first week screen: main button that saves the goal, priorities and first task. Button, keep short.
  ///
  /// In en, this message translates to:
  /// **'Commit to this week'**
  String get onboardingCommitWeek;

  /// Onboarding: brief message (snackbar) when the user tries to continue with no weekly priority.
  ///
  /// In en, this message translates to:
  /// **'Add at least one priority for this week.'**
  String get onboardingAddOnePriority;

  /// Onboarding screen title above a multi-select list of struggles with hard goals.
  ///
  /// In en, this message translates to:
  /// **'What\'s been getting in the way?'**
  String get onboardingStrugglesTitle;

  /// Onboarding struggles screen subtitle: multi-select.
  ///
  /// In en, this message translates to:
  /// **'Pick any that sound like you.'**
  String get onboardingStrugglesSubtitle;

  /// Onboarding screen headline shown after the struggles question when the user picked nothing. Reassuring, calm.
  ///
  /// In en, this message translates to:
  /// **'Hard goals don\'t fail from lack of effort.'**
  String get onboardingMirrorNone;

  /// Onboarding screen headline shown when the user picked several struggles. 'Loop' = the plan, do, reflect, improve cycle shown below. Reassuring, not judging.
  ///
  /// In en, this message translates to:
  /// **'You\'re not lazy. You\'re missing a loop.'**
  String get onboardingMirrorMany;

  /// Onboarding screen headline shown when the user picked one struggle. Reassuring, not judging.
  ///
  /// In en, this message translates to:
  /// **'That\'s not a willpower problem.'**
  String get onboardingMirrorOne;

  /// Onboarding screen body text under the reassuring headline. Use the locale's quotation marks around 'someday'. Tone: calm, plain, second person, never hype.
  ///
  /// In en, this message translates to:
  /// **'Big goals get lost between \"someday\" and today. And the lessons from each day disappear unless you write them down where you\'ll use them.'**
  String get onboardingMirrorBody;

  /// Onboarding screen: text under a diagram of the loop Plan → Do → Reflect → Improve. Tone: calm, plain, second person, never hype.
  ///
  /// In en, this message translates to:
  /// **'Kinwii runs this loop with you: plan the week, focus each day, reflect each evening, and carry what you learned into tomorrow.'**
  String get onboardingMirrorLoop;

  /// Onboarding: button that starts setting up the user's goal and plan. Button, keep short.
  ///
  /// In en, this message translates to:
  /// **'Build my plan'**
  String get onboardingBuildPlan;

  /// Onboarding loop diagram: step 1 label under an icon. One short word; four labels share one row on a phone.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get onboardingLoopPlan;

  /// Onboarding loop diagram: step 2 label (do the work). One short word.
  ///
  /// In en, this message translates to:
  /// **'Do'**
  String get onboardingLoopDo;

  /// Onboarding loop diagram: step 3 label (think back on the day). One short word.
  ///
  /// In en, this message translates to:
  /// **'Reflect'**
  String get onboardingLoopReflect;

  /// Onboarding loop diagram: step 4 label (get better next time). One short word.
  ///
  /// In en, this message translates to:
  /// **'Improve'**
  String get onboardingLoopImprove;

  /// Onboarding plan reveal: small all-caps label on the goal card. {date} is the target date, short and localized (like 'MAR 14'). Use capitals only if the script has them.
  ///
  /// In en, this message translates to:
  /// **'GOAL · BY {date}'**
  String onboardingPlanGoalLabel(String date);

  /// Onboarding plan reveal: goal card line showing the user's reason. {why} is what the user typed for why the goal matters.
  ///
  /// In en, this message translates to:
  /// **'Because {why}'**
  String onboardingPlanBecause(String why);

  /// Onboarding plan reveal: small all-caps label on the card listing this week's priorities.
  ///
  /// In en, this message translates to:
  /// **'THIS WEEK'**
  String get onboardingPlanThisWeek;

  /// Onboarding plan reveal: small all-caps label on the card with today's first task.
  ///
  /// In en, this message translates to:
  /// **'TODAY\'S FOCUS'**
  String get onboardingPlanTodaysFocus;

  /// Onboarding plan reveal: small all-caps label on the card about this evening's reflection.
  ///
  /// In en, this message translates to:
  /// **'TONIGHT'**
  String get onboardingPlanTonight;

  /// Onboarding plan reveal: title on the 'Tonight' card. Short.
  ///
  /// In en, this message translates to:
  /// **'5 minutes to reflect'**
  String get onboardingPlanReflectTitle;

  /// Onboarding plan reveal: detail on the 'Tonight' card, what the evening reflection covers.
  ///
  /// In en, this message translates to:
  /// **'What you learned, what went wrong, what you\'ll do differently'**
  String get onboardingPlanReflectDetail;

  /// Onboarding plan reveal: large headline.
  ///
  /// In en, this message translates to:
  /// **'Your plan is ready'**
  String get onboardingPlanReady;

  /// Onboarding plan reveal subtitle: the cards below connect the goal to today's task.
  ///
  /// In en, this message translates to:
  /// **'From your goal to what you do today, in one line.'**
  String get onboardingPlanReadySubtitle;

  /// Onboarding benefits screen title when the user picked no struggles.
  ///
  /// In en, this message translates to:
  /// **'What changes from today'**
  String get onboardingBenefitsTitleDefault;

  /// Onboarding benefits screen title when the user picked struggles.
  ///
  /// In en, this message translates to:
  /// **'What changes for you'**
  String get onboardingBenefitsTitle;

  /// Onboarding benefits screen subtitle. Tone: calm, plain, second person, never hype.
  ///
  /// In en, this message translates to:
  /// **'You told us what gets in the way. Here\'s what Kinwii does about it.'**
  String get onboardingBenefitsSubtitle;

  /// Onboarding benefits screen: small line next to a lock icon. All data stays on the device.
  ///
  /// In en, this message translates to:
  /// **'All of it stays on your phone.'**
  String get onboardingBenefitsPrivacy;

  /// Onboarding screen title: choosing reminder times. 'Nudge' = gentle reminder.
  ///
  /// In en, this message translates to:
  /// **'When should we nudge you?'**
  String get onboardingRemindersTitle;

  /// Onboarding reminders screen subtitle. Tone: calm, plain, second person, never hype.
  ///
  /// In en, this message translates to:
  /// **'A short reminder to plan, and one to reflect. That\'s the whole habit.'**
  String get onboardingRemindersSubtitle;

  /// Onboarding reminders: morning reminder row title. Short.
  ///
  /// In en, this message translates to:
  /// **'Plan your day'**
  String get onboardingReminderPlan;

  /// Onboarding reminders: morning reminder row subtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick today\'s focus'**
  String get onboardingReminderPlanDetail;

  /// Onboarding reminders: evening reminder row title. One word.
  ///
  /// In en, this message translates to:
  /// **'Reflect'**
  String get onboardingReminderReflect;

  /// Onboarding reminders: evening reminder row subtitle, what the reflection covers.
  ///
  /// In en, this message translates to:
  /// **'Learnings, mistakes, improvements'**
  String get onboardingReminderReflectDetail;

  /// Onboarding reminders screen: small note under the two reminder rows.
  ///
  /// In en, this message translates to:
  /// **'Plus a weekly review reminder on Sunday evening.'**
  String get onboardingRemindersWeekly;

  /// Onboarding reminders: main button, asks for notification permission. Button, keep short.
  ///
  /// In en, this message translates to:
  /// **'Turn on reminders'**
  String get onboardingTurnOnReminders;

  /// Onboarding reminders: text button to skip reminders. Short.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get onboardingNotNow;

  /// Settings screen title (large app bar). One word.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Settings: brief message (snackbar) when the user turns on a reminder but the system blocks notifications. 'Settings' = the phone's system Settings app.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for Kinwii. Turn them on in Settings.'**
  String get settingsNotificationsDenied;

  /// Settings section header (shown in capitals). One word.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get settingsReminders;

  /// Settings reminders section footer when the system blocks notifications. Followed by a link 'Open Settings'.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for Kinwii.'**
  String get settingsNotificationsOff;

  /// Settings: link that opens the phone's system Settings app for Kinwii. Short.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get settingsOpenSettings;

  /// Settings reminders section footer explaining the three reminders.
  ///
  /// In en, this message translates to:
  /// **'A short nudge to plan your day, one to reflect, and one for your weekly review.'**
  String get settingsRemindersFooter;

  /// Settings: morning reminder row title, next to a time and a switch. Keep short.
  ///
  /// In en, this message translates to:
  /// **'Plan your day'**
  String get settingsReminderPlan;

  /// Settings: evening reminder row title, next to a time and a switch. Keep short.
  ///
  /// In en, this message translates to:
  /// **'Evening reflection'**
  String get settingsReminderEvening;

  /// Settings: weekly review reminder row title, next to a time and a switch. Keep short.
  ///
  /// In en, this message translates to:
  /// **'Weekly review'**
  String get settingsReminderWeekly;

  /// Settings: subtitle under 'Weekly review', the reminder comes every Sunday.
  ///
  /// In en, this message translates to:
  /// **'Sundays'**
  String get settingsReminderWeeklyDay;

  /// Settings section header (shown in capitals) for the evening reflection options. One word.
  ///
  /// In en, this message translates to:
  /// **'Reflection'**
  String get settingsReflection;

  /// Settings reflection section footer explaining the two reflection styles.
  ///
  /// In en, this message translates to:
  /// **'Check your mood and answer four questions each evening, or write freely and let Kinwii pull out your learnings, mistakes, improvements and decisions.'**
  String get settingsReflectionFooter;

  /// Settings row title that opens a choice between answering prompts and writing freely. Also the title of that choice sheet. Keep short.
  ///
  /// In en, this message translates to:
  /// **'Reflection style'**
  String get settingsReflectionStyle;

  /// Settings: short value shown at the right of the 'Reflection style' row when guided questions are chosen. One word.
  ///
  /// In en, this message translates to:
  /// **'Prompts'**
  String get settingsReflectionStylePrompts;

  /// Settings: short value shown at the right of the 'Reflection style' row when free writing is chosen. One or two words.
  ///
  /// In en, this message translates to:
  /// **'Free write'**
  String get settingsReflectionStyleFree;

  /// Settings row title (Kinwii Pro) that opens an editor for the four evening questions. Also the editor's title. Keep short.
  ///
  /// In en, this message translates to:
  /// **'Reflection prompts'**
  String get settingsReflectionPrompts;

  /// Settings section header (shown in capitals). One word.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacy;

  /// Settings privacy footer, first sentence, when the phone can lock the app. 'Face ID' is Apple's name; keep it.
  ///
  /// In en, this message translates to:
  /// **'Opening Kinwii asks for Face ID or your passcode.'**
  String get settingsPrivacyLockOn;

  /// Settings privacy footer on Android, first sentence, when the phone can lock the app.
  ///
  /// In en, this message translates to:
  /// **'Opening Kinwii asks for your fingerprint, face or screen lock.'**
  String get settingsPrivacyLockOnAndroid;

  /// Settings privacy footer, first sentence, when the phone has no passcode so the app can't be locked.
  ///
  /// In en, this message translates to:
  /// **'Set a passcode on this phone to lock Kinwii.'**
  String get settingsPrivacyLockUnavailable;

  /// Settings privacy footer sentence, shown when on-device AI is available.
  ///
  /// In en, this message translates to:
  /// **'AI runs on this phone; nothing you write is sent anywhere.'**
  String get settingsPrivacyAi;

  /// Settings privacy footer, last sentence: what anonymous usage data contains.
  ///
  /// In en, this message translates to:
  /// **'Usage data is which screens are used, never what you write.'**
  String get settingsPrivacyUsage;

  /// Settings switch row title: require Face ID (or the passcode) to open the app. Keep short.
  ///
  /// In en, this message translates to:
  /// **'Lock with Face ID'**
  String get settingsLockFaceId;

  /// Settings switch row title on Android: require the fingerprint, face or screen lock to open the app. Keep 'Kinwii'. Short.
  ///
  /// In en, this message translates to:
  /// **'Lock Kinwii'**
  String get settingsLockAndroid;

  /// Settings switch row title: turn the AI that runs only on the phone on or off. Short.
  ///
  /// In en, this message translates to:
  /// **'On-device AI'**
  String get settingsOnDeviceAi;

  /// Settings: small subtitle under 'On-device AI' when the phone doesn't support it.
  ///
  /// In en, this message translates to:
  /// **'Not available on this phone'**
  String get settingsAiUnavailable;

  /// Settings switch row title: send anonymous usage data (which screens are used). Keep short.
  ///
  /// In en, this message translates to:
  /// **'Share usage data'**
  String get settingsShareUsage;

  /// Settings section header (shown in capitals) for export and import.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get settingsYourData;

  /// Settings data section footer. 'iCloud' and 'Google' are product names.
  ///
  /// In en, this message translates to:
  /// **'Everything stays on this phone and is included in your iCloud or Google device backup. Export a copy any time.'**
  String get settingsDataFooter;

  /// Settings row title: save a backup file of all data and share it. Keep short.
  ///
  /// In en, this message translates to:
  /// **'Export my data'**
  String get settingsExport;

  /// Settings row title: replace all data with a backup file. Keep short.
  ///
  /// In en, this message translates to:
  /// **'Import from backup'**
  String get settingsImport;

  /// Settings section header (shown in capitals). One word.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get settingsSupport;

  /// Settings row title: opens an email to the developer. Keep short.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get settingsSendFeedback;

  /// Settings row title: opens the app store to write a review. Keep short.
  ///
  /// In en, this message translates to:
  /// **'Rate Kinwii'**
  String get settingsRate;

  /// Settings row title: opens the share sheet to recommend the app. Keep short.
  ///
  /// In en, this message translates to:
  /// **'Share Kinwii'**
  String get settingsShare;

  /// Text shared with friends from 'Share Kinwii', followed by a store link on the next line. Tone: calm, plain, second person, never hype.
  ///
  /// In en, this message translates to:
  /// **'Kinwii: plan your week, focus your day, learn from every day.'**
  String get settingsShareText;

  /// Settings section header (shown in capitals). One word.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// Settings row title: opens the terms of use web page. Use the standard local term.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get settingsTerms;

  /// Settings row title: opens the privacy policy web page. Use the standard local term.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get settingsPrivacyPolicy;

  /// Small text at the very bottom of Settings, under the app version.
  ///
  /// In en, this message translates to:
  /// **'Your journal stays on this phone. No account, no ads.'**
  String get settingsFooterTagline;

  /// Settings: small text button to restore an earlier Kinwii Pro purchase. Use Apple/Google's usual local wording. Short.
  ///
  /// In en, this message translates to:
  /// **'Restore Purchases'**
  String get settingsRestorePurchases;

  /// Settings: small text button (iPhone only) to redeem an App Store offer code. Use Apple's usual local wording. Short.
  ///
  /// In en, this message translates to:
  /// **'Redeem Code'**
  String get settingsRedeemCode;

  /// Settings, under the Pro offer: the free plan's usage when all free planning days are used. A 'planning day' is a day the user planned tasks. The free plan allows 1 goal. Small text.
  ///
  /// In en, this message translates to:
  /// **'{total, plural, =1{All 1 free planning day used · 1 goal on the free plan} other{All {total} free planning days used · 1 goal on the free plan}}'**
  String settingsFreeDaysUsed(int total);

  /// Settings, under the Pro offer: how many free planning days are left. A 'planning day' is a day the user planned tasks. The free plan allows 1 goal. Small text.
  ///
  /// In en, this message translates to:
  /// **'{left, plural, =1{1 of {total} free planning days left · 1 goal on the free plan} other{{left} of {total} free planning days left · 1 goal on the free plan}}'**
  String settingsFreeDaysLeft(int left, int total);

  /// Settings section header (shown in capitals), only in test builds.
  ///
  /// In en, this message translates to:
  /// **'Testing'**
  String get settingsTesting;

  /// Settings testing section footer, only in test builds.
  ///
  /// In en, this message translates to:
  /// **'Test builds only. Opens every Pro feature without buying.'**
  String get settingsTestingFooter;

  /// Settings switch row title in test builds: unlock Kinwii Pro features for testing. Short.
  ///
  /// In en, this message translates to:
  /// **'Unlock Pro'**
  String get settingsTestingUnlock;

  /// Settings: brief message (snackbar) after a successful purchase restore. Keep 'Kinwii Pro'.
  ///
  /// In en, this message translates to:
  /// **'Kinwii Pro is restored.'**
  String get settingsProRestored;

  /// Settings: brief message (snackbar) when restore finds no purchase on the user's App Store / Google Play account.
  ///
  /// In en, this message translates to:
  /// **'No Kinwii Pro purchase found for this account.'**
  String get settingsProNotFound;

  /// Settings: brief message (snackbar) when restoring purchases fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t restore purchases. Try again later.'**
  String get settingsRestoreFailed;

  /// Reflection style sheet: option title for answering guided questions each evening. Short.
  ///
  /// In en, this message translates to:
  /// **'Answer prompts'**
  String get settingsStylePromptsTitle;

  /// Reflection style sheet: description of the guided questions option.
  ///
  /// In en, this message translates to:
  /// **'Four questions: what you learned, what went wrong, what you\'ll do differently, and what you decided.'**
  String get settingsStylePromptsDetail;

  /// Reflection style sheet: option title for free journaling. Short.
  ///
  /// In en, this message translates to:
  /// **'Write freely'**
  String get settingsStyleFreeTitle;

  /// Reflection style sheet: description of the free writing option. Kinwii extracts them from the text on the device.
  ///
  /// In en, this message translates to:
  /// **'A blank page. Kinwii pulls out the learnings, mistakes and improvements.'**
  String get settingsStyleFreeDetail;

  /// Settings: brief message (snackbar) when 'Send feedback' finds no email app. {email} is the support address.
  ///
  /// In en, this message translates to:
  /// **'No mail app found. Write to {email} from any email app.'**
  String settingsNoMailApp(String email);

  /// Subject line used when sharing the exported backup file (e.g. by email). Short.
  ///
  /// In en, this message translates to:
  /// **'Kinwii backup'**
  String get settingsBackupSubject;

  /// Settings: brief message (snackbar) when exporting data fails. {error} is a technical error message, usually in English.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String settingsExportFailed(String error);

  /// Reflection prompts editor: text under the title explaining the four editable questions.
  ///
  /// In en, this message translates to:
  /// **'The four questions you answer each evening: a learning, a mistake, an improvement, a decision.'**
  String get settingsPromptsIntro;

  /// Reflection prompts editor: button that puts back the default questions. One word.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get settingsReset;

  /// Reflection prompts editor: button that saves the questions. One word.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get settingsSave;

  /// Confirmation dialog title before importing a backup file.
  ///
  /// In en, this message translates to:
  /// **'Import a backup?'**
  String get settingsImportTitle;

  /// Confirmation dialog message before importing a backup: all current data will be replaced.
  ///
  /// In en, this message translates to:
  /// **'This replaces everything currently in Kinwii with the backup\'s contents.'**
  String get settingsImportMessage;

  /// Confirmation dialog button that opens the file picker for the backup. Short.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get settingsImportAction;

  /// Brief message (snackbar) after a backup is imported successfully.
  ///
  /// In en, this message translates to:
  /// **'Backup imported.'**
  String get settingsImported;

  /// Brief message (snackbar) when importing a backup fails. {error} is a technical error message, usually in English.
  ///
  /// In en, this message translates to:
  /// **'Import failed: {error}'**
  String settingsImportFailed(String error);

  /// Lock screen shown over the app when Face ID lock is on. The user's journal (the whole app) is locked.
  ///
  /// In en, this message translates to:
  /// **'Your journal is locked'**
  String get lockTitle;

  /// Lock screen button that asks for Face ID or the passcode. One word.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get lockUnlock;

  /// Bottom tab bar label: today's plan. One short word; four tabs share a narrow bar.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get shellTabToday;

  /// Bottom tab bar label: this week's plan. One short word.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get shellTabWeek;

  /// Bottom tab bar label: the user's goals. One short word.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get shellTabGoals;

  /// Bottom tab bar label: the user's journal of reflections. One short word.
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get shellTabJournal;

  /// Evening reflection, step 1 of 3 label in a progress bar (one of three equal-width columns, small text). Step where you mark today's tasks done, move them or drop them. Keep very short, 1-3 words.
  ///
  /// In en, this message translates to:
  /// **'Close the day'**
  String get reflectStepCloseDay;

  /// Evening reflection, step 2 of 3 label in a progress bar (one of three narrow columns). Step where you write learnings, mistakes, improvements. One word.
  ///
  /// In en, this message translates to:
  /// **'Write'**
  String get reflectStepWrite;

  /// Evening reflection, step 3 of 3 label in a progress bar (one of three narrow columns). Step where you plan tomorrow's tasks. Keep very short, 1-3 words.
  ///
  /// In en, this message translates to:
  /// **'Set up tomorrow'**
  String get reflectStepTomorrow;

  /// Screen title (app bar) of the evening reflection when reflecting on the current day. Short.
  ///
  /// In en, this message translates to:
  /// **'Reflect on today'**
  String get reflectTitleToday;

  /// Bottom button that goes to the next step of the evening reflection. One word.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get reflectNext;

  /// Bottom button on the last step; saves and closes the evening reflection. Short.
  ///
  /// In en, this message translates to:
  /// **'Finish reflection'**
  String get reflectFinish;

  /// Brief confirmation shown after finishing the evening reflection: everything is saved and tomorrow's plan is in place. Tone: calm, plain, second person, never hype.
  ///
  /// In en, this message translates to:
  /// **'Saved. Tomorrow is ready.'**
  String get reflectSavedSnack;

  /// App bar text button that switches the writing step from guided questions to one open text field. 1-2 words.
  ///
  /// In en, this message translates to:
  /// **'Free write'**
  String get reflectModeFreeWrite;

  /// App bar text button that switches the writing step back to guided reflection questions. One word.
  ///
  /// In en, this message translates to:
  /// **'Prompts'**
  String get reflectModePrompts;

  /// Heading on the 'Close the day' step when the day had no tasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks today.'**
  String get reflectNoTasks;

  /// Large heading on the 'Close the day' step: how many of the day's tasks were completed, e.g. '3 of 5 done'. done = completed tasks, total = tasks not dropped.
  ///
  /// In en, this message translates to:
  /// **'{total, plural, =1{{done} of 1 done} other{{done} of {total} done}}'**
  String reflectDoneOfTotal(int done, int total);

  /// Appended after the done count heading with a ' · ' separator: how many completed tasks were 'focus' tasks (the day's most important tasks). E.g. '3 of 5 done · 2 focus'. Very short.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 focus} other{{count} focus}}'**
  String reflectFocusDone(int count);

  /// Shown on the 'Close the day' step when no tasks are left open. Quiet, warm acknowledgement. Tone: calm, plain, second person, never hype.
  ///
  /// In en, this message translates to:
  /// **'Everything is closed out. Nice.'**
  String get reflectAllClosed;

  /// Guidance under the task count when some tasks are still open: choose done, move to tomorrow or drop. 'Carrying' = moving a task to the next day; repeatedly carrying the same task is a sign something is off. Gentle, non-judgemental. Tone: calm, plain, second person, never hype.
  ///
  /// In en, this message translates to:
  /// **'Decide what happens to what\'s left. Carrying is fine. Carrying the same thing every day is a signal.'**
  String get reflectOpenTasksHelp;

  /// Small tag on a task: how many times it has been moved ('carried') to the next day. Keep very short.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{carried 1×} other{carried {count}×}}'**
  String reflectCarriedTimes(int count);

  /// Small button under an open task: mark it completed. One word.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get reflectTaskDone;

  /// Small button under an open task: move it to tomorrow. One word.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get reflectTaskTomorrow;

  /// Small button under an open task, and the confirm button of the drop dialog: deliberately give up the task (not delete it). One word.
  ///
  /// In en, this message translates to:
  /// **'Drop'**
  String get reflectTaskDrop;

  /// Title of a dialog asking whether to drop (deliberately abandon) a task, with an optional reason field.
  ///
  /// In en, this message translates to:
  /// **'Drop this task?'**
  String get reflectDropTitle;

  /// Placeholder in the drop-task dialog's text field for the reason the task is dropped.
  ///
  /// In en, this message translates to:
  /// **'Why? (optional)'**
  String get reflectDropHint;

  /// Small section label above the list of tasks completed today.
  ///
  /// In en, this message translates to:
  /// **'Done today'**
  String get reflectDoneToday;

  /// Placeholder in the text field under the 'what did I learn' question. Invites open writing. Tone: calm, plain, second person, never hype.
  ///
  /// In en, this message translates to:
  /// **'Write as much as you like…'**
  String get reflectHintLearning;

  /// Placeholder in the text field under the 'what went wrong' question. Encourages honesty without self-criticism. Tone: calm, plain, second person, never hype.
  ///
  /// In en, this message translates to:
  /// **'Be honest, not harsh…'**
  String get reflectHintMistake;

  /// Placeholder under the 'what will I do differently' question; a sentence starter the user continues in first person.
  ///
  /// In en, this message translates to:
  /// **'Next time, I will…'**
  String get reflectHintImprovement;

  /// Placeholder under the 'what did I decide' question: it's fine to leave this empty if no real decision was made today.
  ///
  /// In en, this message translates to:
  /// **'Skip it on a day without a real decision…'**
  String get reflectHintDecision;

  /// Small button under a reflection text field: saves what was typed as an entry and clears the field for another one.
  ///
  /// In en, this message translates to:
  /// **'Save and add another'**
  String get reflectSaveAndAddAnother;

  /// Small section label above notes the user jotted during the day.
  ///
  /// In en, this message translates to:
  /// **'Notes captured today'**
  String get reflectNotesToday;

  /// Heading of the free-write mode (one open text field instead of questions). Tone: calm, plain, second person, never hype.
  ///
  /// In en, this message translates to:
  /// **'Write freely about your day.'**
  String get reflectFreeWriteTitle;

  /// Subtitle under the free-write heading suggesting what to write about. Tone: calm, plain, second person, never hype.
  ///
  /// In en, this message translates to:
  /// **'What happened, what you learned, what went wrong, what you\'d change.'**
  String get reflectFreeWriteSubtitle;

  /// Placeholder of the large free-write text field; a gentle sentence starter.
  ///
  /// In en, this message translates to:
  /// **'Today…'**
  String get reflectFreeWriteHint;

  /// Button under the free-write text: finds learnings, mistakes and improvements in what you wrote (on the device) and suggests them as separate entries. Button text; may wrap to two lines.
  ///
  /// In en, this message translates to:
  /// **'Pull out learnings, mistakes & improvements'**
  String get reflectSortButton;

  /// Brief message when no learnings/mistakes/improvements could be found in the free-write text.
  ///
  /// In en, this message translates to:
  /// **'Nothing clear to pull out. You can add items by hand below.'**
  String get reflectSortNothing;

  /// Heading of the suggestions card when on-device AI found the items (nothing left the phone).
  ///
  /// In en, this message translates to:
  /// **'Suggested on your device'**
  String get reflectSuggestedOnDevice;

  /// Heading of the suggestions card when simple keyword matching (no AI) found the items.
  ///
  /// In en, this message translates to:
  /// **'Suggested from your words'**
  String get reflectSuggestedFromWords;

  /// Help text in the suggestions card: tapping the kind label cycles it (learning, mistake...), unchecking a box excludes that item.
  ///
  /// In en, this message translates to:
  /// **'Tap a label to change it. Untick anything that\'s off.'**
  String get reflectSuggestionsHelp;

  /// Button that throws away all suggestions without saving. One word.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get reflectDiscard;

  /// Button that saves the checked suggestions as entries; shows how many will be saved. Short.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Save 1} other{Save {count}}}'**
  String reflectSaveCount(int count);

  /// Section label above the entries already saved for this day.
  ///
  /// In en, this message translates to:
  /// **'Saved from today'**
  String get reflectSavedFromToday;

  /// Small button next to a section label: add a journal entry by hand. One word.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get reflectAdd;

  /// Shown when no entries are saved for this day yet.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet.'**
  String get reflectNothingYet;

  /// Large heading of the last reflection step when reflecting on today: plan tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Set up tomorrow'**
  String get reflectSetUpTomorrowTitle;

  /// Large heading of the last reflection step when reflecting on a past day: plan the following day. day = a short day name/date such as 'Tue, Mar 4'.
  ///
  /// In en, this message translates to:
  /// **'Set up {day}'**
  String reflectSetUpDay(String day);

  /// Subtitle of the 'set up tomorrow' step: convert your improvement notes into real tasks. Tone: calm, plain, second person, never hype.
  ///
  /// In en, this message translates to:
  /// **'Turn what you\'ll do differently into something you\'ll actually do.'**
  String get reflectTomorrowHelp;

  /// Section label above today's improvement entries ('what I'll do differently').
  ///
  /// In en, this message translates to:
  /// **'Your improvements'**
  String get reflectYourImprovements;

  /// Small button beside an improvement entry: turns it into a task for tomorrow. Very short.
  ///
  /// In en, this message translates to:
  /// **'Make task'**
  String get reflectMakeTask;

  /// Title of a dialog to edit a new task (created from an improvement) for tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Task for tomorrow'**
  String get reflectTaskForTomorrow;

  /// Title of a dialog to edit a new task for a given day. day = a short day name/date such as 'Tue, Mar 4'.
  ///
  /// In en, this message translates to:
  /// **'Task for {day}'**
  String reflectTaskForDay(String day);

  /// Button / dialog confirm: adds a task to the next day's plan. Short.
  ///
  /// In en, this message translates to:
  /// **'Add task'**
  String get reflectAddTask;

  /// Shown in the next day's task card when it has no tasks.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned yet.'**
  String get reflectNothingPlanned;

  /// Question above five mood faces at the start of the evening reflection. Gentle, natural question to the user.
  ///
  /// In en, this message translates to:
  /// **'How was your mood today?'**
  String get reflectMoodQuestion;

  /// Mood scale 1 of 5 (worst), label under a face icon; also shown on a day's journal page. One short word; five labels share one row.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get reflectMoodLow;

  /// Mood scale 2 of 5, label under a face icon. One short word; five labels share one row.
  ///
  /// In en, this message translates to:
  /// **'Down'**
  String get reflectMoodDown;

  /// Mood scale 3 of 5 (neutral), label under a face icon. One short word; five labels share one row.
  ///
  /// In en, this message translates to:
  /// **'Okay'**
  String get reflectMoodOkay;

  /// Mood scale 4 of 5, label under a face icon. One short word; five labels share one row.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get reflectMoodGood;

  /// Mood scale 5 of 5 (best), label under a face icon. One short word; five labels share one row.
  ///
  /// In en, this message translates to:
  /// **'Great'**
  String get reflectMoodGreat;

  /// Screen-reader label for a mood face button. mood = one of the mood labels (Low, Down, Okay, Good, Great).
  ///
  /// In en, this message translates to:
  /// **'Mood: {mood}'**
  String reflectMoodSemantics(String mood);

  /// Reflection question (first person, to yourself): did you stay calm and composed when things got hard today? Natural self-question.
  ///
  /// In en, this message translates to:
  /// **'Did I stay steady under pressure?'**
  String get reflectSteadyQuestion;

  /// Answer chip for 'Did I stay steady under pressure?'. One word.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get reflectSteadyYes;

  /// Answer chip for 'Did I stay steady under pressure?'. One word.
  ///
  /// In en, this message translates to:
  /// **'Mostly'**
  String get reflectSteadyMostly;

  /// Answer chip for 'Did I stay steady under pressure?'. One word.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get reflectSteadyNo;

  /// Placeholder of an optional text field: what affected your mood today.
  ///
  /// In en, this message translates to:
  /// **'What moved your mood? (optional)'**
  String get reflectMoodNoteHint;

  /// Placeholder of the entry text field when the entry kind is 'learning'. Second person question.
  ///
  /// In en, this message translates to:
  /// **'What did you learn or realise?'**
  String get journalHintLearning;

  /// Placeholder of the entry text field when the kind is 'mistake'. Encourages honesty without self-criticism.
  ///
  /// In en, this message translates to:
  /// **'What went wrong? Be honest, not harsh.'**
  String get journalHintMistake;

  /// Placeholder of the entry text field when the kind is 'improvement'.
  ///
  /// In en, this message translates to:
  /// **'What will you do differently?'**
  String get journalHintImprovement;

  /// Placeholder of the entry text field when the kind is a plain 'note'.
  ///
  /// In en, this message translates to:
  /// **'Anything worth remembering'**
  String get journalHintNote;

  /// Placeholder of the entry text field when the kind is 'decision'.
  ///
  /// In en, this message translates to:
  /// **'What did you decide, and why?'**
  String get journalHintDecision;

  /// Button in the entry editor that deletes the entry. One word.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get journalDelete;

  /// Button in the entry editor that saves the entry. One word.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get journalSave;

  /// Small lowercase tag under a decision entry: the decision was thought through for the long term. Items are joined with ' · '. Very short.
  ///
  /// In en, this message translates to:
  /// **'thought long term'**
  String get journalMetaLongTerm;

  /// Small lowercase tag under a decision entry: the decision was rushed. Very short.
  ///
  /// In en, this message translates to:
  /// **'rushed'**
  String get journalMetaRushed;

  /// Small lowercase tag under an entry that was turned into a task. Short.
  ///
  /// In en, this message translates to:
  /// **'turned into a task'**
  String get journalMetaTurnedIntoTask;

  /// Label (first person) before two chips 'Long term' / 'Rushed' that describe how a decision was made.
  ///
  /// In en, this message translates to:
  /// **'I thought it through:'**
  String get journalThoughtItThrough;

  /// Chip: the decision was made with the long term in mind. 1-2 words.
  ///
  /// In en, this message translates to:
  /// **'Long term'**
  String get journalLongTerm;

  /// Chip: the decision was rushed. One word.
  ///
  /// In en, this message translates to:
  /// **'Rushed'**
  String get journalRushed;

  /// App bar button on a day's journal page: start the evening reflection for that day. One word.
  ///
  /// In en, this message translates to:
  /// **'Reflect'**
  String get journalReflect;

  /// App bar button on a day's journal page when the day is already reflected on: reopen the reflection to edit. One word.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get journalEditReflection;

  /// Small uppercase-style section label on a day's journal page: the tasks of the day, with how many were done.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Tasks · 1 done} other{Tasks · {count} done}}'**
  String journalTasksDone(int count);

  /// A dropped task in a day's task list, with the reason it was dropped. title and reason are user-written text.
  ///
  /// In en, this message translates to:
  /// **'{title} — dropped: {reason}'**
  String journalTaskDropped(String title, String reason);

  /// Section label on a day's journal page showing the mood logged that evening. One word.
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get journalMood;

  /// Shown after the mood (joined with ' · '): you stayed steady under pressure that day. Lowercase, short.
  ///
  /// In en, this message translates to:
  /// **'stayed steady'**
  String get journalSteadyYes;

  /// Shown after the mood: you mostly stayed steady under pressure. Lowercase, short.
  ///
  /// In en, this message translates to:
  /// **'mostly steady'**
  String get journalSteadyMostly;

  /// Shown after the mood: you did not stay steady under pressure. Lowercase, short.
  ///
  /// In en, this message translates to:
  /// **'not steady'**
  String get journalSteadyNo;

  /// Section label above the day's free-written journal text. One word.
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get journalSectionJournal;

  /// Button at the bottom of a day's journal page: add a journal entry. Short.
  ///
  /// In en, this message translates to:
  /// **'Add entry'**
  String get journalAddEntry;

  /// Large title of the Journal tab, where everything you've written lives. One word.
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get journalTitle;

  /// Placeholder of the search field on the Journal tab.
  ///
  /// In en, this message translates to:
  /// **'Search everything you\'ve written'**
  String get journalSearchHint;

  /// Filter chip on the Journal tab: show only weekly reviews. Short.
  ///
  /// In en, this message translates to:
  /// **'Weekly reviews'**
  String get journalWeeklyReviews;

  /// Empty state when search/filters on the Journal tab find nothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches.'**
  String get journalNothingMatches;

  /// Empty state of the Journal tab before anything is written. Two short lines separated by a line break; keep the line break. Tone: calm, plain, second person, never hype.
  ///
  /// In en, this message translates to:
  /// **'Your reflections will live here.\nWrite your first one tonight.'**
  String get journalEmpty;

  /// Small text under a day card: how many more entries that day has beyond those shown.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{+ 1 more} other{+ {count} more}}'**
  String journalMoreEntries(int count);

  /// Empty state of the Journal tab's weekly reviews filter. Tone: calm, plain, second person, never hype.
  ///
  /// In en, this message translates to:
  /// **'Your weekly reviews will live here.'**
  String get journalWeeklyEmpty;

  /// Heading of a weekly review card. date = the week's label such as 'Mar 3'.
  ///
  /// In en, this message translates to:
  /// **'Week of {date}'**
  String journalWeekOf(String date);

  /// Wraps a user's written intention in quotation marks. Use your language's normal quotation marks.
  ///
  /// In en, this message translates to:
  /// **'“{text}”'**
  String journalQuoted(String text);

  /// Offline suggestion for a weekly priority (shown when on-device AI is unavailable), for someone whose goal is about building a business. A concrete outcome finishable this week; imperative, under 8 words.
  ///
  /// In en, this message translates to:
  /// **'Talk to 5 potential customers'**
  String get aiPriorityBusiness1;

  /// Offline suggestion for a weekly priority (shown when on-device AI is unavailable), for someone whose goal is about building a business. A concrete outcome finishable this week; imperative, under 8 words.
  ///
  /// In en, this message translates to:
  /// **'Ship one small piece of the product'**
  String get aiPriorityBusiness2;

  /// Offline suggestion for a weekly priority (shown when on-device AI is unavailable), for someone whose goal is about building a business. A concrete outcome finishable this week; imperative, under 8 words.
  ///
  /// In en, this message translates to:
  /// **'Set up one way to reach new people'**
  String get aiPriorityBusiness3;

  /// Offline suggestion for a weekly priority (shown when on-device AI is unavailable), for someone whose goal is about learning a skill. A concrete outcome finishable this week; imperative, under 8 words.
  ///
  /// In en, this message translates to:
  /// **'Practice 4 focused sessions'**
  String get aiPrioritySkill1;

  /// Offline suggestion for a weekly priority (shown when on-device AI is unavailable), for someone whose goal is about learning a skill. A concrete outcome finishable this week; imperative, under 8 words.
  ///
  /// In en, this message translates to:
  /// **'Finish one lesson, chapter or module'**
  String get aiPrioritySkill2;

  /// Offline suggestion for a weekly priority (shown when on-device AI is unavailable), for someone whose goal is about learning a skill. A concrete outcome finishable this week; imperative, under 8 words.
  ///
  /// In en, this message translates to:
  /// **'Make one small thing using the skill'**
  String get aiPrioritySkill3;

  /// Offline suggestion for a weekly priority (shown when on-device AI is unavailable), for someone whose goal is about getting fit. A concrete outcome finishable this week; imperative, under 8 words.
  ///
  /// In en, this message translates to:
  /// **'Complete 3 workouts'**
  String get aiPriorityFitness1;

  /// Offline suggestion for a weekly priority (shown when on-device AI is unavailable), for someone whose goal is about getting fit. A concrete outcome finishable this week; imperative, under 8 words.
  ///
  /// In en, this message translates to:
  /// **'Sleep 7+ hours on 5 nights'**
  String get aiPriorityFitness2;

  /// Offline suggestion for a weekly priority (shown when on-device AI is unavailable), for someone whose goal is about getting fit. A concrete outcome finishable this week; imperative, under 8 words.
  ///
  /// In en, this message translates to:
  /// **'Plan and prep healthy meals'**
  String get aiPriorityFitness3;

  /// Offline suggestion for a weekly priority (shown when on-device AI is unavailable), for someone whose goal is about their career. A concrete outcome finishable this week; imperative, under 8 words.
  ///
  /// In en, this message translates to:
  /// **'Finish one visible piece of work'**
  String get aiPriorityCareer1;

  /// Offline suggestion for a weekly priority (shown when on-device AI is unavailable), for someone whose goal is about their career. A concrete outcome finishable this week; imperative, under 8 words.
  ///
  /// In en, this message translates to:
  /// **'Have one career conversation'**
  String get aiPriorityCareer2;

  /// Offline suggestion for a weekly priority (shown when on-device AI is unavailable), for someone whose goal is about their career. A concrete outcome finishable this week; imperative, under 8 words.
  ///
  /// In en, this message translates to:
  /// **'Learn one thing that moves you up'**
  String get aiPriorityCareer3;

  /// Offline suggestion for a weekly priority (shown when on-device AI is unavailable), for someone whose goal is about their money. A concrete outcome finishable this week; imperative, under 8 words.
  ///
  /// In en, this message translates to:
  /// **'Review every expense from last week'**
  String get aiPriorityMoney1;

  /// Offline suggestion for a weekly priority (shown when on-device AI is unavailable), for someone whose goal is about their money. A concrete outcome finishable this week; imperative, under 8 words.
  ///
  /// In en, this message translates to:
  /// **'Move money to savings or debt'**
  String get aiPriorityMoney2;

  /// Offline suggestion for a weekly priority (shown when on-device AI is unavailable), for someone whose goal is about their money. A concrete outcome finishable this week; imperative, under 8 words.
  ///
  /// In en, this message translates to:
  /// **'Cut or renegotiate one cost'**
  String get aiPriorityMoney3;

  /// Offline weekly priority suggestion for any goal. {goal} is the user's own goal title; use the language's normal quotation marks.
  ///
  /// In en, this message translates to:
  /// **'Take the first concrete step on \"{goal}\"'**
  String aiPriorityAny1(String goal);

  /// Offline weekly priority suggestion: reserve 3 focused work sessions this week for the goal. Imperative, short.
  ///
  /// In en, this message translates to:
  /// **'Block 3 focused sessions for it'**
  String get aiPriorityAny2;

  /// Offline weekly priority suggestion: remove one obstacle to the goal. Imperative, short.
  ///
  /// In en, this message translates to:
  /// **'Remove one thing that gets in the way'**
  String get aiPriorityAny3;

  /// NOT shown to users. Pipe-separated words or word beginnings (stems) that a person writing an evening journal in this language would use in a sentence that describes something they learned or realised. Matched case-insensitively anywhere in a sentence, so use stems that catch inflections and avoid very short, ambiguous ones. 8-15 entries. Keep the | separators, no spaces around them.
  ///
  /// In en, this message translates to:
  /// **'learned|learnt|realized|realised|noticed|discovered|found out|turns out|understood|lesson|insight'**
  String get aiKeywordsLearning;

  /// NOT shown to users. Pipe-separated words or word beginnings (stems) that a person writing an evening journal in this language would use in a sentence that describes a mistake or something that went wrong. Matched case-insensitively anywhere in a sentence, so use stems that catch inflections and avoid very short, ambiguous ones. 8-15 entries. Keep the | separators, no spaces around them.
  ///
  /// In en, this message translates to:
  /// **'mistake|wrong|failed|fail|should have|shouldn\'t have|forgot|missed|wasted|procrastinat|didn\'t|did not|too late|distracted'**
  String get aiKeywordsMistake;

  /// NOT shown to users. Pipe-separated words or word beginnings (stems) that a person writing an evening journal in this language would use in a sentence that says what they will do differently next time. Matched case-insensitively anywhere in a sentence, so use stems that catch inflections and avoid very short, ambiguous ones. 8-15 entries. Keep the | separators, no spaces around them.
  ///
  /// In en, this message translates to:
  /// **'next time|tomorrow|i will|i\'ll|going to|from now on|i should|plan to|need to|start'**
  String get aiKeywordsImprovement;

  /// NOT shown to users. Pipe-separated words or word beginnings (stems) that a person writing an evening journal in this language would use in a sentence that states a decision they made. Matched case-insensitively anywhere in a sentence, so use stems that catch inflections and avoid very short, ambiguous ones. 8-15 entries. Keep the | separators, no spaces around them.
  ///
  /// In en, this message translates to:
  /// **'decided|decide to|decision|chose|chosen|committed to|opted|went with'**
  String get aiKeywordsDecision;

  /// NOT shown to users. Pipe-separated phrases that often START a sentence about what someone will do differently (like 'next time', 'tomorrow', 'I will'), lowercase. They are stripped to turn the sentence into a task. Keep the | separators.
  ///
  /// In en, this message translates to:
  /// **'next time|tomorrow|i will|i\'ll|i should|i need to|i\'m going to|going to'**
  String get aiTaskPrefixes;

  /// Morning reminder notification title. Short.
  ///
  /// In en, this message translates to:
  /// **'Plan your day'**
  String get notifyMorningTitle;

  /// Morning reminder notification body: choose today's focus tasks; it only takes two minutes. Calm, not pushy.
  ///
  /// In en, this message translates to:
  /// **'Pick today\'s focus. Two minutes is enough.'**
  String get notifyMorningBody;

  /// Evening reminder notification title. Short.
  ///
  /// In en, this message translates to:
  /// **'Time to reflect'**
  String get notifyEveningTitle;

  /// Evening reminder notification body: two gentle reflection questions.
  ///
  /// In en, this message translates to:
  /// **'What did you learn today? What will you do differently?'**
  String get notifyEveningBody;

  /// Sunday reminder notification title. Short.
  ///
  /// In en, this message translates to:
  /// **'Weekly review'**
  String get notifyWeeklyTitle;

  /// Sunday reminder notification body.
  ///
  /// In en, this message translates to:
  /// **'Look back on your week and plan the next one.'**
  String get notifyWeeklyBody;

  /// Android notification channel name shown in system settings. Keep 'Kinwii'.
  ///
  /// In en, this message translates to:
  /// **'Kinwii Reminders'**
  String get notifyChannelName;

  /// Android notification channel description in system settings.
  ///
  /// In en, this message translates to:
  /// **'Planning, reflection and weekly review reminders'**
  String get notifyChannelDescription;

  /// Label (chip, one or two words) for a journal entry type: something the person learned or realised. Singular.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get entryKindLearning;

  /// Section heading for all journal entries of the type 'Learning' (something the person learned or realised). Plural, one or two words.
  ///
  /// In en, this message translates to:
  /// **'Learnings'**
  String get entryKindLearnings;

  /// Label (chip, one or two words) for a journal entry type: something that went wrong or a mistake they made. Singular.
  ///
  /// In en, this message translates to:
  /// **'Mistake'**
  String get entryKindMistake;

  /// Section heading for all journal entries of the type 'Mistake' (something that went wrong or a mistake they made). Plural, one or two words.
  ///
  /// In en, this message translates to:
  /// **'Mistakes'**
  String get entryKindMistakes;

  /// Label (chip, one or two words) for a journal entry type: something they will do differently next time. Singular.
  ///
  /// In en, this message translates to:
  /// **'Improvement'**
  String get entryKindImprovement;

  /// Section heading for all journal entries of the type 'Improvement' (something they will do differently next time). Plural, one or two words.
  ///
  /// In en, this message translates to:
  /// **'Improvements'**
  String get entryKindImprovements;

  /// Label (chip, one or two words) for a journal entry type: a free journal note. Singular.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get entryKindNote;

  /// Section heading for all journal entries of the type 'Note' (a free journal note). Plural, one or two words.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get entryKindNotes;

  /// Label (chip, one or two words) for a journal entry type: a decision they made. Singular.
  ///
  /// In en, this message translates to:
  /// **'Decision'**
  String get entryKindDecision;

  /// Section heading for all journal entries of the type 'Decision' (a decision they made). Plural, one or two words.
  ///
  /// In en, this message translates to:
  /// **'Decisions'**
  String get entryKindDecisions;

  /// Dialog button that closes without changes.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// Dialog button that saves the typed text.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// Destructive dialog button (red) that deletes the item.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// Shown under a routine (a recurring habit) that repeats daily. Short.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get routineEveryDay;

  /// Shown under a routine that repeats Monday to Friday. Short.
  ///
  /// In en, this message translates to:
  /// **'Weekdays'**
  String get routineWeekdays;

  /// Shown under a routine that repeats Saturday and Sunday. Short.
  ///
  /// In en, this message translates to:
  /// **'Weekends'**
  String get routineWeekends;

  /// Separator between short weekday names in a list like 'Mon, Wed, Fri'. Use the language's usual list separator, including any space (e.g. '、' in Japanese/Chinese, '، ' in Arabic).
  ///
  /// In en, this message translates to:
  /// **', '**
  String get listSeparator;

  /// Shown by iOS in the Face ID / passcode prompt when opening the locked app. Keep 'Kinwii'.
  ///
  /// In en, this message translates to:
  /// **'Unlock your Kinwii journal'**
  String get lockReason;

  /// Error shown when the user picks a file to restore that isn't a Kinwii backup.
  ///
  /// In en, this message translates to:
  /// **'This file is not a Kinwii backup.'**
  String get backupNotKinwii;

  /// Default evening reflection question 1, which the user asks themselves (first person, 'I'). Collects learnings.
  ///
  /// In en, this message translates to:
  /// **'What did I learn today?'**
  String get promptDefaultLearned;

  /// Default evening reflection question 2 (first person). Collects mistakes, gently and honestly, without blame.
  ///
  /// In en, this message translates to:
  /// **'What went wrong, or what mistake did I make?'**
  String get promptDefaultMistake;

  /// Default evening reflection question 3 (first person). Collects improvements for next time.
  ///
  /// In en, this message translates to:
  /// **'What will I do differently?'**
  String get promptDefaultDifferently;

  /// Default evening reflection question 4 (first person). Collects decisions, and whether they were made with the long term in mind rather than rushed.
  ///
  /// In en, this message translates to:
  /// **'What did I decide today? Did I think long term?'**
  String get promptDefaultDecided;

  /// Today screen: small uppercase section heading above the day's intention and task lists. One word, means 'planning'.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get todaySectionPlan;

  /// Today screen: placeholder in a text field where the user writes one sentence about how they want today to go. Keep short.
  ///
  /// In en, this message translates to:
  /// **'Today\'s intention (optional)'**
  String get todayIntentionHint;

  /// Today screen: heading of the list of the day's (at most 3) most important tasks. One word, keep short.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get todayFocusTitle;

  /// Today screen: small counter next to the Focus heading, e.g. '2 of 3' focus tasks used. Keep very short.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max}'**
  String todayFocusCount(int count, int max);

  /// Today screen: gentle hint shown when the user has no focus tasks yet today. Calm, second person.
  ///
  /// In en, this message translates to:
  /// **'{max, plural, =1{Pick 1 thing that moves your goals forward today.} other{Pick up to {max} things that move your goals forward today.}}'**
  String todayFocusEmpty(int max);

  /// Today screen: text button (with a plus icon) that adds a task to today's focus list. Keep short.
  ///
  /// In en, this message translates to:
  /// **'Add focus task'**
  String get todayAddFocusTask;

  /// Today screen: heading of the list of today's tasks that are not focus tasks. Keep short.
  ///
  /// In en, this message translates to:
  /// **'Other tasks'**
  String get todayOtherTasks;

  /// Today screen: text button (with a plus icon) that adds an ordinary task for today. Keep short.
  ///
  /// In en, this message translates to:
  /// **'Add task'**
  String get todayAddTask;

  /// Today screen: small uppercase section heading for quickly noting a learning, mistake, idea, etc. during the day. One word, verb or noun meaning 'quick note-taking'.
  ///
  /// In en, this message translates to:
  /// **'Capture'**
  String get todaySectionCapture;

  /// Today screen: small counter next to the Capture heading: number of notes captured today, e.g. '3 today'. Keep very short.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} today}}'**
  String todayCaptureCount(int count);

  /// Today screen: one-line explanation under the Capture heading: write a note as soon as something happens; it will show up in the evening reflection. Calm, second person.
  ///
  /// In en, this message translates to:
  /// **'Jot it down the moment it happens. It\'ll be waiting in tonight\'s reflection.'**
  String get todayCaptureHint;

  /// Today screen: small uppercase section heading above the evening reflection card. One word.
  ///
  /// In en, this message translates to:
  /// **'Reflect'**
  String get todaySectionReflect;

  /// Today screen: tooltip/accessibility label for a row of 7 dots showing which days this week the user did their evening reflection.
  ///
  /// In en, this message translates to:
  /// **'Days reflected this week'**
  String get todayDaysReflectedTooltip;

  /// Today screen header: small text after the 7 week dots: how many days this week the user reflected, e.g. '3 reflected'. Keep very short.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} reflected}}'**
  String todayReflectedCount(int count);

  /// Today screen: tappable card shown when the user has no weekly priorities; opens weekly planning. Calm suggestion, second person implied.
  ///
  /// In en, this message translates to:
  /// **'Set this week\'s priorities so today\'s focus has a direction.'**
  String get todaySetPriorities;

  /// Today screen: label in front of a row of chips listing this week's priorities. Keep short.
  ///
  /// In en, this message translates to:
  /// **'This week:'**
  String get todayThisWeek;

  /// Today screen: heading of a card listing unfinished tasks from earlier days.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 task left from before} other{{count} tasks left from before}}'**
  String todayOverdueTitle(int count);

  /// Today screen: line under the overdue tasks heading, asking the user to choose Today, Later or Drop for each task.
  ///
  /// In en, this message translates to:
  /// **'Decide what happens to each one.'**
  String get todayOverdueHint;

  /// Today screen, overdue card: small line under a task: the day it was planned for, then how many times it has been moved to a later day, e.g. 'Mon, Dec 15 · carried 2×'. Keep short.
  ///
  /// In en, this message translates to:
  /// **'{day} · carried {count}×'**
  String todayOverdueDayCarried(String day, int count);

  /// Today screen, overdue card: small button that moves an old task to today. One word.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayOverdueToday;

  /// Today screen, overdue card: small button that removes the task's date (do it some day later). One word.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get todayOverdueLater;

  /// Today screen, overdue card: small button (and dialog confirm button) to consciously abandon a task without doing it. One short verb, not 'delete'.
  ///
  /// In en, this message translates to:
  /// **'Drop'**
  String get todayOverdueDrop;

  /// Dialog title asking whether to abandon (not delete) the named task. Keep the quotes around the task title (use the language's quote marks).
  ///
  /// In en, this message translates to:
  /// **'Drop \"{title}\"?'**
  String todayDropTitle(String title);

  /// Placeholder in the drop-task dialog's text field where the user may write why they are abandoning the task. Keep short.
  ///
  /// In en, this message translates to:
  /// **'Why? (optional)'**
  String get todayDropHint;

  /// Today screen: title of the card shown after the user finished today's evening reflection. Past participle, one word.
  ///
  /// In en, this message translates to:
  /// **'Reflected'**
  String get todayReflected;

  /// Today screen, reflected card: count of learnings written today, joined with other counts by ' · '. Lowercase noun.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 learning} other{{count} learnings}}'**
  String todayReflectedLearnings(int count);

  /// Today screen, reflected card: count of mistakes noted today, joined with other counts by ' · '. Lowercase noun, neutral and non-judgmental.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 mistake} other{{count} mistakes}}'**
  String todayReflectedMistakes(int count);

  /// Today screen, reflected card: count of improvements (things to do differently) written today, joined with other counts by ' · '. Lowercase noun.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 improvement} other{{count} improvements}}'**
  String todayReflectedImprovements(int count);

  /// Today screen, reflected card: count of decisions noted today, joined with other counts by ' · '. Lowercase noun.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 decision} other{{count} decisions}}'**
  String todayReflectedDecisions(int count);

  /// Today screen, reflected card: small link-style label to reopen and edit today's reflection. One word.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get todayEdit;

  /// Today screen: title of the card that opens the evening reflection. Short, calm invitation.
  ///
  /// In en, this message translates to:
  /// **'Reflect on today'**
  String get todayReflectTitle;

  /// Today screen: subtitle of the reflect card: what the reflection covers and that it takes about 5 minutes. Keep the ' · 5 min' ending (localize the minute abbreviation).
  ///
  /// In en, this message translates to:
  /// **'Learnings, mistakes, what you\'ll do differently · 5 min'**
  String get todayReflectSubtitle;

  /// Today screen: quiet note for free-plan users who have used all their free planning days; tapping it shows Kinwii Pro. Calm, not pushy.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{You\'ve used your {count} free planning days.}}'**
  String todayFreeDaysUsed(int count);

  /// Today screen: quiet note for free-plan users showing how many free planning days remain (3 or fewer). Calm, not pushy.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 free planning day left.} other{{count} free planning days left.}}'**
  String todayFreeDaysLeft(int count);

  /// Today screen: small link at the end of the free-plan note; opens the Kinwii Pro offer. 'Pro' is the plan name, keep it. Keep very short.
  ///
  /// In en, this message translates to:
  /// **'See Pro'**
  String get todaySeePro;

  /// Small tag on a task showing how many times it has been moved to a later day, e.g. 'carried 2×'. Lowercase, keep very short.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{carried {count}×}}'**
  String tasksCarried(int count);

  /// Small grey line under an abandoned task, showing the reason the user gave.
  ///
  /// In en, this message translates to:
  /// **'Dropped: {reason}'**
  String tasksDroppedReason(String reason);

  /// Task actions menu item: move the task to tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Move to tomorrow'**
  String get tasksMenuTomorrow;

  /// Task actions menu item: opens a date picker to move the task to another day. The ellipsis means a picker follows.
  ///
  /// In en, this message translates to:
  /// **'Move to a day…'**
  String get tasksMenuPickDay;

  /// Task actions menu item: remove the task's date so it waits in a 'later' list.
  ///
  /// In en, this message translates to:
  /// **'Later (no date)'**
  String get tasksMenuLater;

  /// Task actions menu item: consciously abandon the task (asks for an optional reason next). Not 'delete'.
  ///
  /// In en, this message translates to:
  /// **'Drop…'**
  String get tasksMenuDrop;

  /// Task menu item and button in the task sheet: permanently delete the task. Shown in red. One word.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get tasksDelete;

  /// Dialog title asking whether to abandon (not delete) a task.
  ///
  /// In en, this message translates to:
  /// **'Drop this task?'**
  String get tasksDropTitle;

  /// Placeholder in the drop-task dialog's text field: an optional reason, which later appears in the weekly review.
  ///
  /// In en, this message translates to:
  /// **'Why? (optional, helps your weekly review)'**
  String get tasksDropHint;

  /// Confirm button of the drop-task dialog: abandon the task. One short verb.
  ///
  /// In en, this message translates to:
  /// **'Drop'**
  String get tasksDropAction;

  /// Title of the bottom sheet for editing an existing task.
  ///
  /// In en, this message translates to:
  /// **'Edit task'**
  String get tasksEditTitle;

  /// Title of the bottom sheet for adding a task.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get tasksNewTitle;

  /// Placeholder in the task title field. Short, friendly question.
  ///
  /// In en, this message translates to:
  /// **'What needs doing?'**
  String get tasksTitleHint;

  /// Placeholder in the optional task notes field. One word.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get tasksNotesHint;

  /// Text button in the task sheet that reveals the notes field. Keep short.
  ///
  /// In en, this message translates to:
  /// **'Add notes'**
  String get tasksAddNotes;

  /// Switch label in the task sheet: mark the task as one of the day's (max 3) most important tasks. Keep short.
  ///
  /// In en, this message translates to:
  /// **'Focus task'**
  String get tasksFocusTask;

  /// Subtitle under the Focus task switch when that day's focus list is full, so the switch is disabled.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You already have 1 focus task this day} other{You already have {count} focus tasks this day}}'**
  String tasksFocusFull(int count);

  /// Subtitle under the Focus task switch explaining what a focus task is: one of the day's few most important tasks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The one thing that matters most} other{One of the {count} things that matter most}}'**
  String tasksFocusSubtitle(int count);

  /// Small uppercase section label in the task sheet above chips for choosing which of this week's priorities the task serves.
  ///
  /// In en, this message translates to:
  /// **'Weekly priority'**
  String get tasksWeeklyPriority;

  /// Choice chip in the task sheet: the task is not linked to any weekly priority. One word.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get tasksNone;

  /// Small uppercase section label in the task sheet above chips for choosing the task's day. One word.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get tasksWhen;

  /// Main button that closes the edit-task sheet (changes save automatically). One word.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get tasksDone;

  /// Main button that adds the new task and closes the sheet. One word.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get tasksAdd;

  /// Choice chip in the task sheet: schedule the task for today. One word.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tasksToday;

  /// Choice chip in the task sheet: schedule the task for tomorrow. One word.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tasksTomorrow;

  /// Choice chip in the task sheet that opens a date picker. Keep short (two words max).
  ///
  /// In en, this message translates to:
  /// **'Pick day'**
  String get tasksPickDay;

  /// Choice chip in the task sheet: no date, do it some day later. One word.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get tasksLater;

  /// Heading of the routines card on Today and the routines section in the weekly review. Routines are things the user does again and again (daily or on chosen weekdays). One word.
  ///
  /// In en, this message translates to:
  /// **'Routines'**
  String get routinesTitle;

  /// Small counter next to the Routines heading: routines done today out of those due today, e.g. '1 of 3'. Keep very short.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String routinesDoneCount(int done, int total);

  /// Routines card, shown before the user has any routines: explains what a routine is. Feel free to use examples natural in your language. Calm, second person.
  ///
  /// In en, this message translates to:
  /// **'Things you do again and again, like posting a video or an hour of SEO. Tick them off each day; they never pile up.'**
  String get routinesEmpty;

  /// Routines card: shown when the user has routines but none are scheduled for today.
  ///
  /// In en, this message translates to:
  /// **'No routines today.'**
  String get routinesNoneToday;

  /// Text button (with a plus icon) on the routines card that opens the new-routine sheet. Keep short.
  ///
  /// In en, this message translates to:
  /// **'Add routine'**
  String get routinesAddRoutine;

  /// Screen reader label for a row of 7 dots: on how many of the scheduled days this week the routine was done.
  ///
  /// In en, this message translates to:
  /// **'{due, plural, =1{{done} of 1 day this week} other{{done} of {due} days this week}}'**
  String routinesWeekSemantics(int done, int due);

  /// Title of the bottom sheet for editing a routine.
  ///
  /// In en, this message translates to:
  /// **'Edit routine'**
  String get routinesEditTitle;

  /// Title of the bottom sheet for adding a routine.
  ///
  /// In en, this message translates to:
  /// **'New routine'**
  String get routinesNewTitle;

  /// Routine sheet: one-line explanation under the title. 'Today' is the name of the app's Today tab. 'Never carries over' means an undone routine is not moved to the next day.
  ///
  /// In en, this message translates to:
  /// **'Something you do again and again. It shows up on Today and never carries over.'**
  String get routinesSheetIntro;

  /// Placeholder example in the routine name field. Any natural example of a repeated work habit is fine.
  ///
  /// In en, this message translates to:
  /// **'e.g. Post a promo video'**
  String get routinesTitleHint;

  /// Small uppercase section label above schedule chips (Every day / Weekdays / Pick days). Keep short.
  ///
  /// In en, this message translates to:
  /// **'How often'**
  String get routinesHowOften;

  /// Schedule choice chip: the routine is due all 7 days. Keep short.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get routinesEveryDay;

  /// Schedule choice chip: the routine is due Monday to Friday (working days). Keep short.
  ///
  /// In en, this message translates to:
  /// **'Weekdays'**
  String get routinesWeekdays;

  /// Schedule choice chip: the user picks specific days of the week. Keep short.
  ///
  /// In en, this message translates to:
  /// **'Pick days'**
  String get routinesPickDays;

  /// Small warning under the day picker when no day of the week is selected.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one day.'**
  String get routinesPickOneDay;

  /// Small uppercase section label above chips for linking the routine to one of the user's goals. One word.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get routinesGoal;

  /// Choice chip: the routine is not linked to any goal. One word.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get routinesNone;

  /// Confirmation dialog title before deleting a routine.
  ///
  /// In en, this message translates to:
  /// **'Delete this routine?'**
  String get routinesDeleteTitle;

  /// Confirmation dialog body before deleting a routine: its tick history is deleted as well and past weekly reviews won't show it.
  ///
  /// In en, this message translates to:
  /// **'Its history goes too. Your weekly reviews will no longer show it.'**
  String get routinesDeleteMessage;

  /// Red button in the edit-routine sheet that deletes the routine. One word.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get routinesDelete;

  /// Main button that closes the edit-routine sheet (changes save automatically). One word.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get routinesDone;

  /// Main button that adds the new routine and closes the sheet. One word.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get routinesAdd;

  /// Weekly review: large number showing days the routine was done out of days it was due, e.g. '4/5'. Keep this compact format unless your language writes fractions differently.
  ///
  /// In en, this message translates to:
  /// **'{done}/{due}'**
  String routinesReviewTally(int done, int due);

  /// Kinwii Pro feature name, shown under a small icon tile (about 80 px wide, 2 lines max). Keep very short.
  ///
  /// In en, this message translates to:
  /// **'Unlimited goals'**
  String get proBenefitGoalsShort;

  /// Kinwii Pro feature description: no limit on active goals. One short line.
  ///
  /// In en, this message translates to:
  /// **'Work on every goal at once'**
  String get proBenefitGoals;

  /// Kinwii Pro feature name, shown under a small icon tile (about 80 px wide, 2 lines max): no limit on planning days. Keep very short.
  ///
  /// In en, this message translates to:
  /// **'Unlimited days'**
  String get proBenefitDaysShort;

  /// Kinwii Pro feature description: plan and do the evening reflection on any number of days. One short line.
  ///
  /// In en, this message translates to:
  /// **'Plan and reflect every day, no limit'**
  String get proBenefitDays;

  /// Kinwii Pro feature name, shown under a small icon tile (about 80 px wide, 2 lines max). Same word as the Routines heading. Keep very short.
  ///
  /// In en, this message translates to:
  /// **'Routines'**
  String get proBenefitRoutinesShort;

  /// Kinwii Pro feature description: any number of routines, with weekly tracking. One short line.
  ///
  /// In en, this message translates to:
  /// **'Unlimited daily routines, tracked week by week'**
  String get proBenefitRoutines;

  /// Kinwii Pro feature name, shown under a small icon tile (about 80 px wide, 2 lines max): patterns found in the user's own data. Keep very short.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get proBenefitInsightsShort;

  /// Kinwii Pro feature description: shows which tasks keep being postponed, across weeks. One short line.
  ///
  /// In en, this message translates to:
  /// **'See what keeps getting pushed, week by week'**
  String get proBenefitInsights;

  /// Kinwii Pro feature name: the user's own custom reflection questions. Keep very short.
  ///
  /// In en, this message translates to:
  /// **'Your prompts'**
  String get proBenefitPromptsShort;

  /// Kinwii Pro feature description: write custom questions for the evening reflection. One short line.
  ///
  /// In en, this message translates to:
  /// **'Ask yourself your own reflection questions'**
  String get proBenefitPrompts;

  /// Kinwii Pro feature name: summaries written by on-device AI. Keep very short.
  ///
  /// In en, this message translates to:
  /// **'AI summaries'**
  String get proBenefitAiShort;

  /// Kinwii Pro feature description: an AI-written weekly summary generated privately on the device (nothing leaves the phone). One short line.
  ///
  /// In en, this message translates to:
  /// **'A private summary of your week, on your phone'**
  String get proBenefitAi;

  /// Settings: large headline on the Kinwii Pro offer card (white on green, wraps to 2-3 lines). Warm, not hype.
  ///
  /// In en, this message translates to:
  /// **'Turn every goal into real progress'**
  String get proUpsellTitle;

  /// Settings: one-sentence summary under the Kinwii Pro offer headline.
  ///
  /// In en, this message translates to:
  /// **'More goals, unlimited planning days, and insights from your reflections.'**
  String get proUpsellBody;

  /// Settings: button on the Pro offer card that opens the subscription options. 'Pro' is the plan name, keep it. Keep short.
  ///
  /// In en, this message translates to:
  /// **'See Pro plans'**
  String get proSeePlans;

  /// Settings, subscriber card: line above the feature icons saying all Pro features are available. 'Pro' is the plan name.
  ///
  /// In en, this message translates to:
  /// **'Everything in Pro is unlocked'**
  String get proMemberUnlocked;

  /// Settings, subscriber card title in developer debug builds only, where Pro is unlocked without a purchase.
  ///
  /// In en, this message translates to:
  /// **'Unlocked for testing'**
  String get proTestingTitle;

  /// Settings, subscriber card detail in developer debug builds only.
  ///
  /// In en, this message translates to:
  /// **'Every Pro feature is open in this debug build.'**
  String get proTestingDetail;

  /// Small status badge on the subscriber card in debug builds. One word.
  ///
  /// In en, this message translates to:
  /// **'Testing'**
  String get proBadgeTesting;

  /// Small status badge on the subscriber card: the subscription is active and renews. One word.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get proBadgeActive;

  /// Small status badge on the subscriber card: the user is in the free trial. Keep short.
  ///
  /// In en, this message translates to:
  /// **'Free trial'**
  String get proBadgeTrial;

  /// Small status badge on the subscriber card: the subscription is cancelled and will end at the period's end. One word.
  ///
  /// In en, this message translates to:
  /// **'Ending'**
  String get proBadgeEnding;

  /// Settings, subscriber card title: the user's subscription renews every year.
  ///
  /// In en, this message translates to:
  /// **'Yearly plan'**
  String get proYearlyPlan;

  /// Settings, subscriber card title: the user's subscription renews every month.
  ///
  /// In en, this message translates to:
  /// **'Monthly plan'**
  String get proMonthlyPlan;

  /// Settings, subscriber card detail during a free trial of the yearly plan. {date} is a full localized date.
  ///
  /// In en, this message translates to:
  /// **'Free trial until {date}, then renews yearly'**
  String proTrialRenewsYearly(String date);

  /// Settings, subscriber card detail during a free trial of the monthly plan. {date} is a full localized date.
  ///
  /// In en, this message translates to:
  /// **'Free trial until {date}, then renews monthly'**
  String proTrialRenewsMonthly(String date);

  /// Settings, subscriber card detail: a cancelled free trial that ends on {date} (a full localized date).
  ///
  /// In en, this message translates to:
  /// **'Free trial ends {date}'**
  String proTrialEnds(String date);

  /// Settings, subscriber card detail: the subscription renews on {date} (a full localized date).
  ///
  /// In en, this message translates to:
  /// **'Renews {date}'**
  String proRenews(String date);

  /// Settings, subscriber card detail: the cancelled subscription ends on {date} (a full localized date).
  ///
  /// In en, this message translates to:
  /// **'Ends {date}'**
  String proEnds(String date);

  /// Week screen header, small caption under the week's date range when it shows the current week. Short.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get weekThisWeek;

  /// Week screen header caption when the shown week is next week. Short.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get weekNextWeek;

  /// Week screen header caption when a past week is shown; tapping the header jumps back to the current week. Short.
  ///
  /// In en, this message translates to:
  /// **'Tap to go to this week'**
  String get weekTapToGoToThisWeek;

  /// Week screen header caption when a week further in the future is shown. One or two words.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get weekUpcoming;

  /// Week screen: banner button late in the week that opens the weekly review (look back at this week, then plan next week). '15 min' is how long it takes; keep the abbreviation for minutes short. One line.
  ///
  /// In en, this message translates to:
  /// **'Weekly review & plan · 15 min'**
  String get weekReviewBanner;

  /// Section label (shown in capitals) above a text field where the user writes what the week is about. One word if possible.
  ///
  /// In en, this message translates to:
  /// **'Intention'**
  String get weekIntentionLabel;

  /// Placeholder in the week's intention text field. A gentle question to the user.
  ///
  /// In en, this message translates to:
  /// **'What is this week about?'**
  String get weekIntentionHint;

  /// Section label (shown in capitals) above the list of the week's 1-3 priorities (outcomes to finish this week). One word.
  ///
  /// In en, this message translates to:
  /// **'Priorities'**
  String get weekPrioritiesLabel;

  /// Small text button next to a section label to add an item (a weekly priority or a task). Keep very short, one word.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get weekAdd;

  /// Week screen: shown when the week has no priorities yet; tapping opens weekly planning. Calm, plain tone. Second person.
  ///
  /// In en, this message translates to:
  /// **'No priorities yet. Pick 1–3 outcomes that would make this week a win.'**
  String get weekNoPriorities;

  /// Section label (shown in capitals) above a strip of the 7 days of the week. One word.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get weekDaysLabel;

  /// Text button on a day card that opens that day's journal (the evening reflection already written). Noun, one word.
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get weekJournalButton;

  /// Text button on a day card that starts the evening reflection for that day. Verb, one word.
  ///
  /// In en, this message translates to:
  /// **'Reflect'**
  String get weekReflectButton;

  /// Button that adds a task to a day. Short, verb first.
  ///
  /// In en, this message translates to:
  /// **'Add task'**
  String get weekAddTask;

  /// Week screen: card shown once the user finished the weekly review for this week. Short status.
  ///
  /// In en, this message translates to:
  /// **'Week reviewed'**
  String get weekReviewed;

  /// Week screen: small link-style label on the 'Week reviewed' card that opens the finished review. Verb, one word.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get weekOpen;

  /// Week screen: outlined button that starts the weekly review early. Short.
  ///
  /// In en, this message translates to:
  /// **'Review this week'**
  String get weekReviewThisWeek;

  /// Under a weekly priority: how many of its linked tasks are done, e.g. '2/5 tasks'. Very short; shown in a line with other details separated by ' · '.
  ///
  /// In en, this message translates to:
  /// **'{done}/{total} tasks'**
  String weekPriorityTasks(int done, int total);

  /// Under a weekly priority: what 'done' means for it, written by the user ({definition}). Short label followed by the user's text.
  ///
  /// In en, this message translates to:
  /// **'Done: {definition}'**
  String weekPriorityDoneDefinition(String definition);

  /// Week screen: header (shown in capitals) of a collapsible list of tasks that have no day yet, with how many there are. 'Later' should be one short word.
  ///
  /// In en, this message translates to:
  /// **'Later · {count}'**
  String weekLaterHeader(int count);

  /// Week screen: shown in the empty 'Later' list. Calm, plain tone.
  ///
  /// In en, this message translates to:
  /// **'Ideas and tasks without a day land here.'**
  String get weekLaterEmpty;

  /// Title of the bottom sheet that adds a weekly priority (an outcome to finish this week). Short.
  ///
  /// In en, this message translates to:
  /// **'New weekly priority'**
  String get weekPrioritySheetNewTitle;

  /// Title of the bottom sheet that edits an existing weekly priority. Short.
  ///
  /// In en, this message translates to:
  /// **'Edit priority'**
  String get weekPrioritySheetEditTitle;

  /// Subtitle in the weekly priority sheet explaining what a priority is. Calm, plain tone.
  ///
  /// In en, this message translates to:
  /// **'An outcome you can finish this week.'**
  String get weekPrioritySheetSubtitle;

  /// Section label (shown in capitals) above chips to pick which goal a weekly priority belongs to. Short.
  ///
  /// In en, this message translates to:
  /// **'For goal'**
  String get weekPriorityForGoal;

  /// Chip in the weekly priority sheet: the priority is not linked to any goal. Short.
  ///
  /// In en, this message translates to:
  /// **'No goal'**
  String get weekPriorityNoGoal;

  /// Placeholder example in the weekly priority title field. An example of a concrete weekly outcome; adapt naturally, keep 'e.g.' style abbreviation of your language.
  ///
  /// In en, this message translates to:
  /// **'e.g. Ship the landing page'**
  String get weekPriorityTitleHint;

  /// Button in the weekly priority sheet: on-device AI suggests a few priorities for the chosen goal. Short.
  ///
  /// In en, this message translates to:
  /// **'Suggest priorities'**
  String get weekPrioritySuggest;

  /// Label of an optional text field where the user describes what 'done' means for the priority. Short.
  ///
  /// In en, this message translates to:
  /// **'Done looks like… (optional)'**
  String get weekPriorityDoneLabel;

  /// Placeholder example for the 'Done looks like' field, continuing the 'Ship the landing page' example: the page is live with prices and a sign-up form.
  ///
  /// In en, this message translates to:
  /// **'e.g. Live with pricing and a signup form'**
  String get weekPriorityDoneHint;

  /// Title of a confirmation dialog before deleting a weekly priority.
  ///
  /// In en, this message translates to:
  /// **'Delete this priority?'**
  String get weekPriorityDeleteTitle;

  /// Message in the delete-priority confirmation dialog: deleting the priority does not delete its tasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks linked to it are kept.'**
  String get weekPriorityDeleteMessage;

  /// Button that deletes the item being edited (shown in red). One word.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get weekDelete;

  /// Button that saves the weekly priority. One word.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get weekSave;

  /// Short message (snackbar) when the user tries to add more weekly priorities than allowed. Calm, plain tone. Encouraging, not scolding.
  ///
  /// In en, this message translates to:
  /// **'{max, plural, =1{Keep it to 1 priority a week. Fewer is better.} other{Keep it to {max} priorities a week. Fewer is better.}}'**
  String weekPriorityLimit(int max);

  /// Weekly review step name: look at how the week went. Used in the button 'Next: {step}'. Two or three words.
  ///
  /// In en, this message translates to:
  /// **'Look back'**
  String get reviewStepLookBack;

  /// Weekly review step name: the week's journal entries (learnings, mistakes, improvements). Used in 'Next: {step}'. Short.
  ///
  /// In en, this message translates to:
  /// **'Your entries'**
  String get reviewStepEntries;

  /// Weekly review step name: write the weekly reflection. Used in 'Next: {step}'. One word.
  ///
  /// In en, this message translates to:
  /// **'Write'**
  String get reviewStepWrite;

  /// Weekly review step name: plan the coming week. Used in 'Next: {step}'. Short.
  ///
  /// In en, this message translates to:
  /// **'Plan next week'**
  String get reviewStepPlan;

  /// Weekly review: bottom button going to the next step; {step} is a step name such as 'Plan next week'. Short.
  ///
  /// In en, this message translates to:
  /// **'Next: {step}'**
  String reviewNextStep(String step);

  /// Weekly review: bottom button on the last step that completes the review. Short.
  ///
  /// In en, this message translates to:
  /// **'Finish review'**
  String get reviewFinish;

  /// Short confirmation message (snackbar) after finishing the weekly review. Calm, plain tone.
  ///
  /// In en, this message translates to:
  /// **'Week reviewed. Next week is planned.'**
  String get reviewDoneSnack;

  /// Title of the weekly review screen; {week} is a date range like 'Nov 24 – 30'. Short.
  ///
  /// In en, this message translates to:
  /// **'Week of {week}'**
  String reviewWeekOfTitle(String week);

  /// Title of the weekly planning screen/step; {week} is a date range like 'Nov 24 – 30'. Means 'plan the week of'. Short.
  ///
  /// In en, this message translates to:
  /// **'Plan {week}'**
  String reviewPlanTitle(String week);

  /// Button that closes the weekly planning screen when the user is finished. One word.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get reviewDone;

  /// Weekly review, first step heading. Friendly question to the user.
  ///
  /// In en, this message translates to:
  /// **'How did the week go?'**
  String get reviewLookBackTitle;

  /// Weekly review stat caption under a number like '4/6': how many of the week's focus tasks were done. Lowercase, 1-2 words, very short (small tile, about 12 characters).
  ///
  /// In en, this message translates to:
  /// **'focus done'**
  String get reviewStatFocusDone;

  /// Weekly review stat caption under a number like '9/14': done vs all tasks of the week. Lowercase, very short (small tile, about 12 characters).
  ///
  /// In en, this message translates to:
  /// **'all tasks'**
  String get reviewStatAllTasks;

  /// Weekly review stat caption under a number like '5/7': on how many days the user wrote an evening reflection. Lowercase, very short (small tile, about 14 characters).
  ///
  /// In en, this message translates to:
  /// **'days reflected'**
  String get reviewStatDaysReflected;

  /// Weekly review: shown when the week had no priorities.
  ///
  /// In en, this message translates to:
  /// **'No priorities were set this week.'**
  String get reviewNoPriorities;

  /// Section label (shown in capitals) above tasks that were moved to a later day again and again. Short.
  ///
  /// In en, this message translates to:
  /// **'Kept getting pushed'**
  String get reviewKeptPushed;

  /// Weekly review: explanation under 'Kept getting pushed', inviting the user to think about why. Calm, plain tone. Not judgmental.
  ///
  /// In en, this message translates to:
  /// **'These were carried over again and again. Too big, unclear, or not important?'**
  String get reviewKeptPushedHint;

  /// Weekly review card for free users: how many tasks kept being moved to later; tapping opens the Kinwii Pro upgrade screen. Keep 'Pro' in English. Calm, plain tone. Never pushy.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 task kept getting pushed. See which with Pro insights.} other{{count} tasks kept getting pushed. See which with Pro insights.}}'**
  String reviewKeptPushedPro(int count);

  /// Section label (shown in capitals) above tasks the user decided not to do this week. One word.
  ///
  /// In en, this message translates to:
  /// **'Dropped'**
  String get reviewDropped;

  /// Section label (shown in capitals) above a chart of the week's daily mood and a count of decisions. Short.
  ///
  /// In en, this message translates to:
  /// **'Mood & decisions'**
  String get reviewMoodAndDecisions;

  /// Weekly review: the week's average mood on a 1-5 scale; {value} is a number like '3.8' already formatted for the locale. Short; shown in a line with other stats separated by ' · '.
  ///
  /// In en, this message translates to:
  /// **'Mood {value} of 5'**
  String reviewMoodAverage(String value);

  /// Weekly review: on how many of the days the user answered they felt steady (calm, in control). Short; shown after the mood average, separated by ' · '.
  ///
  /// In en, this message translates to:
  /// **'{total, plural, =1{Steady {steady} of 1 day} other{Steady {steady} of {total} days}}'**
  String reviewSteadyDays(int steady, int total);

  /// Weekly review: the day with the lowest mood ({day}, e.g. 'Thu, Nov 28') and the note the user wrote about it ({note}).
  ///
  /// In en, this message translates to:
  /// **'Lowest: {day} — {note}'**
  String reviewLowestMood(String day, String note);

  /// Weekly review: how many decisions the user recorded this week. Very short; followed by other counts separated by ' · '.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 decision} other{{count} decisions}}'**
  String reviewDecisionCount(int count);

  /// Weekly review: how many of the week's decisions were thought through with the long term in mind. Very short; shown after the decision count, separated by ' · '.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 thought long term} other{{count} thought long term}}'**
  String reviewDecisionsLongTerm(int count);

  /// Weekly review: how many of the week's decisions were made in a rush. Very short; shown after the decision count, separated by ' · '.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 rushed} other{{count} rushed}}'**
  String reviewDecisionsRushed(int count);

  /// Weekly review: segmented toggle next to a priority, marks it as achieved. One short word (narrow button).
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get reviewSegmentDone;

  /// Weekly review: segmented toggle next to a priority, marks it as not achieved. Very short (narrow button). Neutral, not negative.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get reviewSegmentNotYet;

  /// Weekly review, second step heading above the week's learnings, mistakes and improvements.
  ///
  /// In en, this message translates to:
  /// **'What the week taught you'**
  String get reviewEntriesTitle;

  /// Header of an AI-written summary of the week; stresses it was made privately on the phone, nothing sent online. Short.
  ///
  /// In en, this message translates to:
  /// **'Summary (on your device)'**
  String get reviewSummaryHeader;

  /// Button: on-device AI summarizes the week's journal entries. Short.
  ///
  /// In en, this message translates to:
  /// **'Summarize my week'**
  String get reviewSummarize;

  /// Button text after the on-device summary failed; tapping tries again. Short.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t summarize. Try again'**
  String get reviewSummarizeRetry;

  /// Weekly review: shown when the week has no journal entries. Calm, plain tone. Encouraging, no guilt.
  ///
  /// In en, this message translates to:
  /// **'No learnings, mistakes or improvements this week. That\'s what the evening reflection is for. Even two lines a day add up.'**
  String get reviewNoEntries;

  /// Section label (shown in capitals): a kind of journal entry ({label}, e.g. 'Learnings') and how many there are this week. Usually leave as is.
  ///
  /// In en, this message translates to:
  /// **'{label} · {count}'**
  String reviewSectionCount(String label, int count);

  /// Weekly review, third step heading: the user writes freely about the week.
  ///
  /// In en, this message translates to:
  /// **'Your weekly reflection'**
  String get reviewWriteTitle;

  /// Weekly review writing prompt. 'Moved the needle' means 'made real progress'; use a natural idiom. Calm, plain tone.
  ///
  /// In en, this message translates to:
  /// **'What moved the needle? What wasted your time? What will you stop, start or keep doing?'**
  String get reviewWritePrompt;

  /// Placeholder in the big weekly reflection text field, as if starting a sentence.
  ///
  /// In en, this message translates to:
  /// **'This week…'**
  String get reviewWriteHint;

  /// Placeholder in the week's intention field while planning the coming week.
  ///
  /// In en, this message translates to:
  /// **'What will make this week a win?'**
  String get reviewPlanIntentionHint;

  /// Section label (shown in capitals) while planning: how many weekly priorities are set out of the maximum, e.g. 'Priorities · 2/3'.
  ///
  /// In en, this message translates to:
  /// **'Priorities · {count}/{max}'**
  String reviewPlanPrioritiesHeader(int count, int max);

  /// Planning: guidance under the priorities label. Calm, plain tone.
  ///
  /// In en, this message translates to:
  /// **'1–3 outcomes per goal that you can finish this week.'**
  String get reviewPlanPrioritiesHint;

  /// Planning: button that adds a weekly priority for a goal; {goal} is the goal's title written by the user. Use your language's quotation marks. May be cut off with '…'.
  ///
  /// In en, this message translates to:
  /// **'Priority for \"{goal}\"'**
  String reviewPriorityForGoal(String goal);

  /// Planning: button that adds a weekly priority (when the user has no goals). Short.
  ///
  /// In en, this message translates to:
  /// **'Add priority'**
  String get reviewAddPriority;

  /// Section label (shown in capitals) above last week's priorities that were not done. Short.
  ///
  /// In en, this message translates to:
  /// **'Unfinished from last week'**
  String get reviewUnfinished;

  /// Small button next to an unfinished priority: copy it into the coming week. Very short.
  ///
  /// In en, this message translates to:
  /// **'Carry over'**
  String get reviewCarryOver;

  /// Section label (shown in capitals) above improvements the user wrote in last week's reflections. Short.
  ///
  /// In en, this message translates to:
  /// **'Improvements you noted'**
  String get reviewImprovementsNoted;

  /// Planning: gentle suggestion under 'Improvements you noted'. Calm, plain tone.
  ///
  /// In en, this message translates to:
  /// **'Put one into practice this week.'**
  String get reviewImprovementsHint;

  /// Title of a small dialog that turns an improvement into a task on a day; {day} is a date like 'Mon, Nov 24'. Short.
  ///
  /// In en, this message translates to:
  /// **'Task for {day}'**
  String reviewTaskForDay(String day);

  /// Goals screen title. One word.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get goalsTitle;

  /// Goals screen subtitle: the app encourages having only a few goals and really working on them. Calm, plain tone.
  ///
  /// In en, this message translates to:
  /// **'A few goals, pursued for real.'**
  String get goalsSubtitle;

  /// Goals screen when there are no goals. Keep the line break between the question and the examples. Calm, plain tone.
  ///
  /// In en, this message translates to:
  /// **'What are you working toward?\nA business, a skill, a change in your life.'**
  String get goalsEmpty;

  /// Button on the empty goals screen. Short.
  ///
  /// In en, this message translates to:
  /// **'Add a goal'**
  String get goalsAddGoal;

  /// Section label (shown in capitals) above goals that are finished or put away. Short.
  ///
  /// In en, this message translates to:
  /// **'Completed & archived'**
  String get goalsCompletedArchived;

  /// Status of a goal the user achieved. One word.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get goalsStatusCompleted;

  /// Status of a goal the user put away without finishing. One word.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get goalsStatusArchived;

  /// Goal card: weeks remaining until the goal's target date. Very short.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 week left} other{{count} weeks left}}'**
  String goalsWeeksLeft(int count);

  /// Goal card: the goal's target date is in the past. Short, neutral.
  ///
  /// In en, this message translates to:
  /// **'Target date passed'**
  String get goalsTargetPassed;

  /// Goal card: percent of this goal's focus tasks that are done. Place the % sign as your language does. Short.
  ///
  /// In en, this message translates to:
  /// **'{percent}% focus tasks done'**
  String goalsFocusTasksDone(int percent);

  /// Goal card: this goal has no weekly priority this week.
  ///
  /// In en, this message translates to:
  /// **'No priority for this goal this week.'**
  String get goalsNoPriorityThisWeek;

  /// Goal screen menu item: edit the goal. One word.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get goalsMenuEdit;

  /// Goal screen menu item: mark the goal as achieved. Short.
  ///
  /// In en, this message translates to:
  /// **'Mark completed'**
  String get goalsMenuComplete;

  /// Goal screen menu item: put the goal away without finishing it. One word (verb).
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get goalsMenuArchive;

  /// Goal screen menu item for a completed or archived goal: make it active again. Short.
  ///
  /// In en, this message translates to:
  /// **'Make active again'**
  String get goalsMenuReactivate;

  /// Goal screen menu item (in red): delete the goal. One word.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get goalsMenuDelete;

  /// Title of the confirmation dialog before deleting a goal.
  ///
  /// In en, this message translates to:
  /// **'Delete this goal?'**
  String get goalsDeleteTitle;

  /// Message in the delete-goal confirmation dialog: the goal's weekly priorities and journal entries stay, only unlinked.
  ///
  /// In en, this message translates to:
  /// **'Its priorities and journal entries are kept, just no longer linked to a goal.'**
  String get goalsDeleteMessage;

  /// Goal screen, under the title: the target date ({date}, e.g. 'Mar 2, 2027') and weeks remaining.
  ///
  /// In en, this message translates to:
  /// **'{weeks, plural, =1{Target {date} · 1 week left} other{Target {date} · {weeks} weeks left}}'**
  String goalsTargetWithWeeksLeft(String date, int weeks);

  /// Section label (shown in capitals) above the user's reason for the goal. Short.
  ///
  /// In en, this message translates to:
  /// **'Why it matters'**
  String get goalsWhyItMatters;

  /// Section label (shown in capitals) above how the user will know the goal is reached. Short.
  ///
  /// In en, this message translates to:
  /// **'Success looks like'**
  String get goalsSuccessLooksLike;

  /// Goal screen stat caption under a number: weeks that had a priority for this goal. Lowercase, very short (a third of the screen width; may wrap to 2 lines).
  ///
  /// In en, this message translates to:
  /// **'weeks worked on'**
  String get goalsMetricWeeksWorked;

  /// Goal screen stat caption under a number: weeks where a priority for this goal was done. Lowercase, very short (may wrap to 2 lines).
  ///
  /// In en, this message translates to:
  /// **'weeks with a win'**
  String get goalsMetricWeeksWithWin;

  /// Goal screen stat caption under a percent: share of the goal's focus tasks that are done. Lowercase, very short.
  ///
  /// In en, this message translates to:
  /// **'focus done'**
  String get goalsMetricFocusDone;

  /// A percentage shown as a big number. Place the % sign as your language does.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String goalsMetricPercent(int percent);

  /// Section label (shown in capitals): the journal entries linked to this goal and how many there are. 'Lessons' should be one word.
  ///
  /// In en, this message translates to:
  /// **'Lessons · {count}'**
  String goalsLessonsHeader(int count);

  /// Goal screen: explanation under 'Lessons'. Second person. Calm, plain tone.
  ///
  /// In en, this message translates to:
  /// **'Everything you\'ve learned, got wrong and improved on this goal.'**
  String get goalsLessonsSubtitle;

  /// Filter chip showing all kinds of journal entries. One word.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get goalsFilterAll;

  /// Goal screen: shown when the goal has no journal entries yet. Calm, plain tone.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet. Your evening reflections will fill this in.'**
  String get goalsLessonsEmpty;

  /// Section label (shown in capitals) above the goal's weekly priorities, grouped by week. Short.
  ///
  /// In en, this message translates to:
  /// **'Weekly priorities'**
  String get goalsWeeklyPriorities;

  /// Goal screen: the goal has no weekly priorities yet.
  ///
  /// In en, this message translates to:
  /// **'No weekly priorities yet.'**
  String get goalsNoWeeklyPriorities;

  /// Title of the bottom sheet that creates a goal. Short.
  ///
  /// In en, this message translates to:
  /// **'New goal'**
  String get goalsSheetNewTitle;

  /// Title of the bottom sheet that edits a goal. Short.
  ///
  /// In en, this message translates to:
  /// **'Edit goal'**
  String get goalsSheetEditTitle;

  /// Label of the goal title text field. One word.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get goalsFieldGoal;

  /// Placeholder example of a goal (a business goal). Adapt naturally; keep it concrete.
  ///
  /// In en, this message translates to:
  /// **'e.g. Get my first 10 paying customers'**
  String get goalsFieldGoalHint;

  /// Label of an optional text field: why the goal matters to the user. Short.
  ///
  /// In en, this message translates to:
  /// **'Why it matters (optional)'**
  String get goalsFieldWhy;

  /// Label of an optional text field: how the user will know the goal is reached. Short.
  ///
  /// In en, this message translates to:
  /// **'Success looks like… (optional)'**
  String get goalsFieldSuccess;

  /// Placeholder in the 'Success looks like' field. Question to the user.
  ///
  /// In en, this message translates to:
  /// **'How will you know you got there?'**
  String get goalsFieldSuccessHint;

  /// Label of the row where the user picks the goal's target date. Short.
  ///
  /// In en, this message translates to:
  /// **'Target date'**
  String get goalsTargetDate;

  /// Under 'Target date': the chosen date ({date}, e.g. 'Mar 2, 2027') and how many weeks away it is.
  ///
  /// In en, this message translates to:
  /// **'{weeks, plural, =1{{date} · 1 week from now} other{{date} · {weeks} weeks from now}}'**
  String goalsTargetDateSubtitle(String date, int weeks);

  /// Button that creates the new goal. Short.
  ///
  /// In en, this message translates to:
  /// **'Create goal'**
  String get goalsCreate;

  /// Button that saves changes to a goal. One word.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get goalsSave;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
        'ar',
        'bn',
        'ca',
        'cs',
        'da',
        'de',
        'el',
        'en',
        'es',
        'fi',
        'fr',
        'gu',
        'he',
        'hi',
        'hr',
        'hu',
        'id',
        'it',
        'ja',
        'kn',
        'ko',
        'ml',
        'mr',
        'ms',
        'nb',
        'nl',
        'or',
        'pa',
        'pl',
        'pt',
        'ro',
        'ru',
        'sk',
        'sl',
        'sv',
        'ta',
        'te',
        'th',
        'tr',
        'uk',
        'ur',
        'vi',
        'zh'
      ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hant':
            return AppLocalizationsZhHant();
        }
        break;
      }
  }

  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'pt':
      {
        switch (locale.countryCode) {
          case 'PT':
            return AppLocalizationsPtPt();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'bn':
      return AppLocalizationsBn();
    case 'ca':
      return AppLocalizationsCa();
    case 'cs':
      return AppLocalizationsCs();
    case 'da':
      return AppLocalizationsDa();
    case 'de':
      return AppLocalizationsDe();
    case 'el':
      return AppLocalizationsEl();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fi':
      return AppLocalizationsFi();
    case 'fr':
      return AppLocalizationsFr();
    case 'gu':
      return AppLocalizationsGu();
    case 'he':
      return AppLocalizationsHe();
    case 'hi':
      return AppLocalizationsHi();
    case 'hr':
      return AppLocalizationsHr();
    case 'hu':
      return AppLocalizationsHu();
    case 'id':
      return AppLocalizationsId();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'kn':
      return AppLocalizationsKn();
    case 'ko':
      return AppLocalizationsKo();
    case 'ml':
      return AppLocalizationsMl();
    case 'mr':
      return AppLocalizationsMr();
    case 'ms':
      return AppLocalizationsMs();
    case 'nb':
      return AppLocalizationsNb();
    case 'nl':
      return AppLocalizationsNl();
    case 'or':
      return AppLocalizationsOr();
    case 'pa':
      return AppLocalizationsPa();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'ro':
      return AppLocalizationsRo();
    case 'ru':
      return AppLocalizationsRu();
    case 'sk':
      return AppLocalizationsSk();
    case 'sl':
      return AppLocalizationsSl();
    case 'sv':
      return AppLocalizationsSv();
    case 'ta':
      return AppLocalizationsTa();
    case 'te':
      return AppLocalizationsTe();
    case 'th':
      return AppLocalizationsTh();
    case 'tr':
      return AppLocalizationsTr();
    case 'uk':
      return AppLocalizationsUk();
    case 'ur':
      return AppLocalizationsUr();
    case 'vi':
      return AppLocalizationsVi();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
