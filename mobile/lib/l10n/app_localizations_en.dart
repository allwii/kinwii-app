// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Kinwii';

  @override
  String get onboardingCategoryBusiness => 'Build a business';

  @override
  String get onboardingCategorySkill => 'Master a skill';

  @override
  String get onboardingCategoryFitness => 'Get fit';

  @override
  String get onboardingCategoryCareer => 'Grow my career';

  @override
  String get onboardingCategoryMoney => 'Money';

  @override
  String get onboardingCategoryOther => 'Something else';

  @override
  String get onboardingSuggestBusiness1 => 'Get my first 10 paying customers';

  @override
  String get onboardingSuggestBusiness2 => 'Launch my product';

  @override
  String get onboardingSuggestBusiness3 => 'Reach \$1,000 in monthly revenue';

  @override
  String get onboardingSuggestSkill1 => 'Become conversational in Spanish';

  @override
  String get onboardingSuggestSkill2 => 'Ship my first app';

  @override
  String get onboardingSuggestSkill3 => 'Play 10 songs on guitar';

  @override
  String get onboardingSuggestFitness1 => 'Run a 10K';

  @override
  String get onboardingSuggestFitness2 => 'Work out 3 times a week';

  @override
  String get onboardingSuggestFitness3 => 'Lose 5 kg the healthy way';

  @override
  String get onboardingSuggestCareer1 => 'Get promoted';

  @override
  String get onboardingSuggestCareer2 => 'Land a new job I love';

  @override
  String get onboardingSuggestCareer3 => 'Lead my first big project';

  @override
  String get onboardingSuggestMoney1 => 'Save a 3-month emergency fund';

  @override
  String get onboardingSuggestMoney2 => 'Pay off my credit card';

  @override
  String get onboardingSuggestMoney3 => 'Start investing monthly';

  @override
  String get onboardingSuggestOther1 => 'Write a book';

  @override
  String get onboardingSuggestOther2 => 'Build a daily writing habit';

  @override
  String get onboardingSuggestOther3 => 'Finish my degree';

  @override
  String get onboardingStruggleBusy => 'Busy, but not getting anywhere';

  @override
  String get onboardingStruggleBusyBenefit => 'Three focus tasks a day';

  @override
  String get onboardingStruggleBusyDetail =>
      'Each one tied to a weekly priority, so busy work turns into progress.';

  @override
  String get onboardingStruggleFading => 'My goals fade after a few weeks';

  @override
  String get onboardingStruggleFadingBenefit => 'Your goal in every week';

  @override
  String get onboardingStruggleFadingDetail =>
      'Each week starts from your goal and why, so it never drifts out of sight.';

  @override
  String get onboardingStruggleMidweek => 'My plans fall apart midweek';

  @override
  String get onboardingStruggleMidweekBenefit => 'Plans that bend, not break';

  @override
  String get onboardingStruggleMidweekDetail =>
      'Unfinished tasks move forward, and the weekly review shows what keeps slipping.';

  @override
  String get onboardingStruggleMistakes => 'I keep repeating the same mistakes';

  @override
  String get onboardingStruggleMistakesBenefit =>
      'Mistakes become improvements';

  @override
  String get onboardingStruggleMistakesDetail =>
      'Five minutes each evening turns what went wrong into tomorrow\'s task.';

  @override
  String get onboardingStruggleJournal => 'My journal is a wall of text';

  @override
  String get onboardingStruggleJournalBenefit => 'A journal you can use';

  @override
  String get onboardingStruggleJournalDetail =>
      'Learnings, mistakes and improvements, sorted and searchable by goal.';

  @override
  String get onboardingStruggleOverwhelm =>
      'Too much to do, no idea where to start';

  @override
  String get onboardingStruggleOverwhelmBenefit => 'Always know the next step';

  @override
  String get onboardingStruggleOverwhelmDetail =>
      'Pick today\'s focus from this week\'s priorities in seconds.';

  @override
  String get onboardingWelcomeTitle => 'Working on something hard?';

  @override
  String get onboardingWelcomeBody =>
      'Kinwii turns a big goal into what you do today, and helps you get a little better every evening.';

  @override
  String get onboardingWelcomePrivacy =>
      'Private: everything stays on your phone. No account.';

  @override
  String get onboardingGetStarted => 'Get started';

  @override
  String get onboardingRestoreBackup => 'Restore from a backup';

  @override
  String get onboardingCategoryTitle => 'What are you working toward?';

  @override
  String get onboardingCategorySubtitle =>
      'Pick the closest. You can change everything later.';

  @override
  String get onboardingGoalTitle => 'Name your goal';

  @override
  String get onboardingGoalSubtitle =>
      'Something you want done in about 12 weeks.';

  @override
  String get onboardingGoalHint => 'My goal is to…';

  @override
  String onboardingGoalTarget(String date) {
    return 'Target: $date';
  }

  @override
  String get onboardingChange => 'Change';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get onboardingWhyTitle => 'Why does it matter to you?';

  @override
  String get onboardingWhySubtitle =>
      'On hard days, your why keeps you going. We\'ll show it on your goal.';

  @override
  String get onboardingWhyHint => 'Because…';

  @override
  String get onboardingWhyOption1 => 'I want to be my own boss';

  @override
  String get onboardingWhyOption2 => 'I want to prove I can do it';

  @override
  String get onboardingWhyOption3 => 'I want more freedom';

  @override
  String get onboardingWhyOption4 => 'I want to feel proud of myself';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingReflectTitle => 'How do you like to reflect?';

  @override
  String get onboardingReflectSubtitle =>
      'Each evening takes about 5 minutes. You can switch any time.';

  @override
  String get onboardingReflectPrompts => 'Answer a few questions';

  @override
  String get onboardingReflectPromptsDetail =>
      'How was my mood? What did I learn? What went wrong? What will I do differently? What did I decide?';

  @override
  String get onboardingReflectFree => 'Write freely';

  @override
  String get onboardingReflectFreeDetail =>
      'A blank page, like a journal. Kinwii pulls out your learnings, mistakes and improvements.';

  @override
  String get onboardingFirstWeekTitle => 'Your first week';

  @override
  String onboardingFirstWeekSubtitle(String goal) {
    return 'For \"$goal\". Edit anything.';
  }

  @override
  String onboardingThisWeeksPriorities(String week) {
    return 'THIS WEEK\'S PRIORITIES · $week';
  }

  @override
  String get onboardingAddPriority => 'Add a priority';

  @override
  String get onboardingTodaysFirstFocus => 'TODAY\'S FIRST FOCUS';

  @override
  String get onboardingFirstTaskHint =>
      'The smallest next step you can do today';

  @override
  String get onboardingCommitWeek => 'Commit to this week';

  @override
  String get onboardingAddOnePriority =>
      'Add at least one priority for this week.';

  @override
  String get onboardingStrugglesTitle => 'What\'s been getting in the way?';

  @override
  String get onboardingStrugglesSubtitle => 'Pick any that sound like you.';

  @override
  String get onboardingMirrorNone =>
      'Hard goals don\'t fail from lack of effort.';

  @override
  String get onboardingMirrorMany =>
      'You\'re not lazy. You\'re missing a loop.';

  @override
  String get onboardingMirrorOne => 'That\'s not a willpower problem.';

  @override
  String get onboardingMirrorBody =>
      'Big goals get lost between \"someday\" and today. And the lessons from each day disappear unless you write them down where you\'ll use them.';

  @override
  String get onboardingMirrorLoop =>
      'Kinwii runs this loop with you: plan the week, focus each day, reflect each evening, and carry what you learned into tomorrow.';

  @override
  String get onboardingBuildPlan => 'Build my plan';

  @override
  String get onboardingLoopPlan => 'Plan';

  @override
  String get onboardingLoopDo => 'Do';

  @override
  String get onboardingLoopReflect => 'Reflect';

  @override
  String get onboardingLoopImprove => 'Improve';

  @override
  String onboardingPlanGoalLabel(String date) {
    return 'GOAL · BY $date';
  }

  @override
  String onboardingPlanBecause(String why) {
    return 'Because $why';
  }

  @override
  String get onboardingPlanThisWeek => 'THIS WEEK';

  @override
  String get onboardingPlanTodaysFocus => 'TODAY\'S FOCUS';

  @override
  String get onboardingPlanTonight => 'TONIGHT';

  @override
  String get onboardingPlanReflectTitle => '5 minutes to reflect';

  @override
  String get onboardingPlanReflectDetail =>
      'What you learned, what went wrong, what you\'ll do differently';

  @override
  String get onboardingPlanReady => 'Your plan is ready';

  @override
  String get onboardingPlanReadySubtitle =>
      'From your goal to what you do today, in one line.';

  @override
  String get onboardingBenefitsTitleDefault => 'What changes from today';

  @override
  String get onboardingBenefitsTitle => 'What changes for you';

  @override
  String get onboardingBenefitsSubtitle =>
      'You told us what gets in the way. Here\'s what Kinwii does about it.';

  @override
  String get onboardingBenefitsPrivacy => 'All of it stays on your phone.';

  @override
  String get onboardingRemindersTitle => 'When should we nudge you?';

  @override
  String get onboardingRemindersSubtitle =>
      'A short reminder to plan, and one to reflect. That\'s the whole habit.';

  @override
  String get onboardingReminderPlan => 'Plan your day';

  @override
  String get onboardingReminderPlanDetail => 'Pick today\'s focus';

  @override
  String get onboardingReminderReflect => 'Reflect';

  @override
  String get onboardingReminderReflectDetail =>
      'Learnings, mistakes, improvements';

  @override
  String get onboardingRemindersWeekly =>
      'Plus a weekly review reminder on Sunday evening.';

  @override
  String get onboardingTurnOnReminders => 'Turn on reminders';

  @override
  String get onboardingNotNow => 'Not now';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsNotificationsDenied =>
      'Notifications are off for Kinwii. Turn them on in Settings.';

  @override
  String get settingsReminders => 'Reminders';

  @override
  String get settingsNotificationsOff => 'Notifications are off for Kinwii.';

  @override
  String get settingsOpenSettings => 'Open Settings';

  @override
  String get settingsRemindersFooter =>
      'A short nudge to plan your day, one to reflect, and one for your weekly review.';

  @override
  String get settingsReminderPlan => 'Plan your day';

  @override
  String get settingsReminderEvening => 'Evening reflection';

  @override
  String get settingsReminderWeekly => 'Weekly review';

  @override
  String get settingsReminderWeeklyDay => 'Sundays';

  @override
  String get settingsReflection => 'Reflection';

  @override
  String get settingsReflectionFooter =>
      'Check your mood and answer four questions each evening, or write freely and let Kinwii pull out your learnings, mistakes, improvements and decisions.';

  @override
  String get settingsReflectionStyle => 'Reflection style';

  @override
  String get settingsReflectionStylePrompts => 'Prompts';

  @override
  String get settingsReflectionStyleFree => 'Free write';

  @override
  String get settingsReflectionPrompts => 'Reflection prompts';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsPrivacyLockOn =>
      'Opening Kinwii asks for Face ID or your passcode.';

  @override
  String get settingsPrivacyLockOnAndroid =>
      'Opening Kinwii asks for your fingerprint, face or screen lock.';

  @override
  String get settingsPrivacyLockUnavailable =>
      'Set a passcode on this phone to lock Kinwii.';

  @override
  String get settingsPrivacyAi =>
      'AI runs on this phone; nothing you write is sent anywhere.';

  @override
  String get settingsPrivacyUsage =>
      'Usage data is which screens are used, never what you write.';

  @override
  String get settingsLockFaceId => 'Lock with Face ID';

  @override
  String get settingsLockAndroid => 'Lock Kinwii';

  @override
  String get settingsOnDeviceAi => 'On-device AI';

  @override
  String get settingsAiUnavailable => 'Not available on this phone';

  @override
  String get settingsShareUsage => 'Share usage data';

  @override
  String get settingsYourData => 'Your data';

  @override
  String get settingsDataFooter =>
      'Everything stays on this phone and is included in your iCloud or Google device backup. Export a copy any time.';

  @override
  String get settingsExport => 'Export my data';

  @override
  String get settingsImport => 'Import from backup';

  @override
  String get settingsSupport => 'Support';

  @override
  String get settingsSendFeedback => 'Send feedback';

  @override
  String get settingsRate => 'Rate Kinwii';

  @override
  String get settingsShare => 'Share Kinwii';

  @override
  String get settingsShareText =>
      'Kinwii: plan your week, focus your day, learn from every day.';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsTerms => 'Terms of Use';

  @override
  String get settingsPrivacyPolicy => 'Privacy Policy';

  @override
  String get settingsFooterTagline =>
      'Your journal stays on this phone. No account, no ads.';

  @override
  String get settingsRestorePurchases => 'Restore Purchases';

  @override
  String get settingsRedeemCode => 'Redeem Code';

  @override
  String settingsFreeDaysUsed(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'All $total free planning days used · 1 goal on the free plan',
      one: 'All 1 free planning day used · 1 goal on the free plan',
    );
    return '$_temp0';
  }

  @override
  String settingsFreeDaysLeft(int left, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other:
          '$left of $total free planning days left · 1 goal on the free plan',
      one: '1 of $total free planning days left · 1 goal on the free plan',
    );
    return '$_temp0';
  }

  @override
  String get settingsTesting => 'Testing';

  @override
  String get settingsTestingFooter =>
      'Test builds only. Opens every Pro feature without buying.';

  @override
  String get settingsTestingUnlock => 'Unlock Pro';

  @override
  String get settingsProRestored => 'Kinwii Pro is restored.';

  @override
  String get settingsProNotFound =>
      'No Kinwii Pro purchase found for this account.';

  @override
  String get settingsRestoreFailed =>
      'Couldn\'t restore purchases. Try again later.';

  @override
  String get settingsStylePromptsTitle => 'Answer prompts';

  @override
  String get settingsStylePromptsDetail =>
      'Four questions: what you learned, what went wrong, what you\'ll do differently, and what you decided.';

  @override
  String get settingsStyleFreeTitle => 'Write freely';

  @override
  String get settingsStyleFreeDetail =>
      'A blank page. Kinwii pulls out the learnings, mistakes and improvements.';

  @override
  String settingsNoMailApp(String email) {
    return 'No mail app found. Write to $email from any email app.';
  }

  @override
  String get settingsBackupSubject => 'Kinwii backup';

  @override
  String settingsExportFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String get settingsPromptsIntro =>
      'The four questions you answer each evening: a learning, a mistake, an improvement, a decision.';

  @override
  String get settingsReset => 'Reset';

  @override
  String get settingsSave => 'Save';

  @override
  String get settingsImportTitle => 'Import a backup?';

  @override
  String get settingsImportMessage =>
      'This replaces everything currently in Kinwii with the backup\'s contents.';

  @override
  String get settingsImportAction => 'Choose file';

  @override
  String get settingsImported => 'Backup imported.';

  @override
  String settingsImportFailed(String error) {
    return 'Import failed: $error';
  }

  @override
  String get lockTitle => 'Your journal is locked';

  @override
  String get lockUnlock => 'Unlock';

  @override
  String get shellTabToday => 'Today';

  @override
  String get shellTabWeek => 'Week';

  @override
  String get shellTabGoals => 'Goals';

  @override
  String get shellTabJournal => 'Journal';

  @override
  String get reflectStepCloseDay => 'Close the day';

  @override
  String get reflectStepWrite => 'Write';

  @override
  String get reflectStepTomorrow => 'Set up tomorrow';

  @override
  String get reflectTitleToday => 'Reflect on today';

  @override
  String get reflectNext => 'Next';

  @override
  String get reflectFinish => 'Finish reflection';

  @override
  String get reflectSavedSnack => 'Saved. Tomorrow is ready.';

  @override
  String get reflectModeFreeWrite => 'Free write';

  @override
  String get reflectModePrompts => 'Prompts';

  @override
  String get reflectNoTasks => 'No tasks today.';

  @override
  String reflectDoneOfTotal(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done of $total done',
      one: '$done of 1 done',
    );
    return '$_temp0';
  }

  @override
  String reflectFocusDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count focus',
      one: '1 focus',
    );
    return '$_temp0';
  }

  @override
  String get reflectAllClosed => 'Everything is closed out. Nice.';

  @override
  String get reflectOpenTasksHelp =>
      'Decide what happens to what\'s left. Carrying is fine. Carrying the same thing every day is a signal.';

  @override
  String reflectCarriedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'carried $count×',
      one: 'carried 1×',
    );
    return '$_temp0';
  }

  @override
  String get reflectTaskDone => 'Done';

  @override
  String get reflectTaskTomorrow => 'Tomorrow';

  @override
  String get reflectTaskDrop => 'Drop';

  @override
  String get reflectDropTitle => 'Drop this task?';

  @override
  String get reflectDropHint => 'Why? (optional)';

  @override
  String get reflectDoneToday => 'Done today';

  @override
  String get reflectHintLearning => 'Write as much as you like…';

  @override
  String get reflectHintMistake => 'Be honest, not harsh…';

  @override
  String get reflectHintImprovement => 'Next time, I will…';

  @override
  String get reflectHintDecision => 'Skip it on a day without a real decision…';

  @override
  String get reflectSaveAndAddAnother => 'Save and add another';

  @override
  String get reflectNotesToday => 'Notes captured today';

  @override
  String get reflectFreeWriteTitle => 'Write freely about your day.';

  @override
  String get reflectFreeWriteSubtitle =>
      'What happened, what you learned, what went wrong, what you\'d change.';

  @override
  String get reflectFreeWriteHint => 'Today…';

  @override
  String get reflectSortButton => 'Pull out learnings, mistakes & improvements';

  @override
  String get reflectSortNothing =>
      'Nothing clear to pull out. You can add items by hand below.';

  @override
  String get reflectSuggestedOnDevice => 'Suggested on your device';

  @override
  String get reflectSuggestedFromWords => 'Suggested from your words';

  @override
  String get reflectSuggestionsHelp =>
      'Tap a label to change it. Untick anything that\'s off.';

  @override
  String get reflectDiscard => 'Discard';

  @override
  String reflectSaveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Save $count',
      one: 'Save 1',
    );
    return '$_temp0';
  }

  @override
  String get reflectSavedFromToday => 'Saved from today';

  @override
  String get reflectAdd => 'Add';

  @override
  String get reflectNothingYet => 'Nothing yet.';

  @override
  String get reflectSetUpTomorrowTitle => 'Set up tomorrow';

  @override
  String reflectSetUpDay(String day) {
    return 'Set up $day';
  }

  @override
  String get reflectTomorrowHelp =>
      'Turn what you\'ll do differently into something you\'ll actually do.';

  @override
  String get reflectYourImprovements => 'Your improvements';

  @override
  String get reflectMakeTask => 'Make task';

  @override
  String get reflectTaskForTomorrow => 'Task for tomorrow';

  @override
  String reflectTaskForDay(String day) {
    return 'Task for $day';
  }

  @override
  String get reflectAddTask => 'Add task';

  @override
  String get reflectNothingPlanned => 'Nothing planned yet.';

  @override
  String get reflectMoodQuestion => 'How was your mood today?';

  @override
  String get reflectMoodLow => 'Low';

  @override
  String get reflectMoodDown => 'Down';

  @override
  String get reflectMoodOkay => 'Okay';

  @override
  String get reflectMoodGood => 'Good';

  @override
  String get reflectMoodGreat => 'Great';

  @override
  String reflectMoodSemantics(String mood) {
    return 'Mood: $mood';
  }

  @override
  String get reflectSteadyQuestion => 'Did I stay steady under pressure?';

  @override
  String get reflectSteadyYes => 'Yes';

  @override
  String get reflectSteadyMostly => 'Mostly';

  @override
  String get reflectSteadyNo => 'No';

  @override
  String get reflectMoodNoteHint => 'What moved your mood? (optional)';

  @override
  String get journalHintLearning => 'What did you learn or realise?';

  @override
  String get journalHintMistake => 'What went wrong? Be honest, not harsh.';

  @override
  String get journalHintImprovement => 'What will you do differently?';

  @override
  String get journalHintNote => 'Anything worth remembering';

  @override
  String get journalHintDecision => 'What did you decide, and why?';

  @override
  String get journalDelete => 'Delete';

  @override
  String get journalSave => 'Save';

  @override
  String get journalMetaLongTerm => 'thought long term';

  @override
  String get journalMetaRushed => 'rushed';

  @override
  String get journalMetaTurnedIntoTask => 'turned into a task';

  @override
  String get journalThoughtItThrough => 'I thought it through:';

  @override
  String get journalLongTerm => 'Long term';

  @override
  String get journalRushed => 'Rushed';

  @override
  String get journalReflect => 'Reflect';

  @override
  String get journalEditReflection => 'Edit';

  @override
  String journalTasksDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tasks · $count done',
      one: 'Tasks · 1 done',
    );
    return '$_temp0';
  }

  @override
  String journalTaskDropped(String title, String reason) {
    return '$title — dropped: $reason';
  }

  @override
  String get journalMood => 'Mood';

  @override
  String get journalSteadyYes => 'stayed steady';

  @override
  String get journalSteadyMostly => 'mostly steady';

  @override
  String get journalSteadyNo => 'not steady';

  @override
  String get journalSectionJournal => 'Journal';

  @override
  String get journalAddEntry => 'Add entry';

  @override
  String get journalTitle => 'Journal';

  @override
  String get journalSearchHint => 'Search everything you\'ve written';

  @override
  String get journalWeeklyReviews => 'Weekly reviews';

  @override
  String get journalNothingMatches => 'Nothing matches.';

  @override
  String get journalEmpty =>
      'Your reflections will live here.\nWrite your first one tonight.';

  @override
  String journalMoreEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ $count more',
      one: '+ 1 more',
    );
    return '$_temp0';
  }

  @override
  String get journalWeeklyEmpty => 'Your weekly reviews will live here.';

  @override
  String journalWeekOf(String date) {
    return 'Week of $date';
  }

  @override
  String journalQuoted(String text) {
    return '“$text”';
  }

  @override
  String get aiPriorityBusiness1 => 'Talk to 5 potential customers';

  @override
  String get aiPriorityBusiness2 => 'Ship one small piece of the product';

  @override
  String get aiPriorityBusiness3 => 'Set up one way to reach new people';

  @override
  String get aiPrioritySkill1 => 'Practice 4 focused sessions';

  @override
  String get aiPrioritySkill2 => 'Finish one lesson, chapter or module';

  @override
  String get aiPrioritySkill3 => 'Make one small thing using the skill';

  @override
  String get aiPriorityFitness1 => 'Complete 3 workouts';

  @override
  String get aiPriorityFitness2 => 'Sleep 7+ hours on 5 nights';

  @override
  String get aiPriorityFitness3 => 'Plan and prep healthy meals';

  @override
  String get aiPriorityCareer1 => 'Finish one visible piece of work';

  @override
  String get aiPriorityCareer2 => 'Have one career conversation';

  @override
  String get aiPriorityCareer3 => 'Learn one thing that moves you up';

  @override
  String get aiPriorityMoney1 => 'Review every expense from last week';

  @override
  String get aiPriorityMoney2 => 'Move money to savings or debt';

  @override
  String get aiPriorityMoney3 => 'Cut or renegotiate one cost';

  @override
  String aiPriorityAny1(String goal) {
    return 'Take the first concrete step on \"$goal\"';
  }

  @override
  String get aiPriorityAny2 => 'Block 3 focused sessions for it';

  @override
  String get aiPriorityAny3 => 'Remove one thing that gets in the way';

  @override
  String get aiKeywordsLearning =>
      'learned|learnt|realized|realised|noticed|discovered|found out|turns out|understood|lesson|insight';

  @override
  String get aiKeywordsMistake =>
      'mistake|wrong|failed|fail|should have|shouldn\'t have|forgot|missed|wasted|procrastinat|didn\'t|did not|too late|distracted';

  @override
  String get aiKeywordsImprovement =>
      'next time|tomorrow|i will|i\'ll|going to|from now on|i should|plan to|need to|start';

  @override
  String get aiKeywordsDecision =>
      'decided|decide to|decision|chose|chosen|committed to|opted|went with';

  @override
  String get aiTaskPrefixes =>
      'next time|tomorrow|i will|i\'ll|i should|i need to|i\'m going to|going to';

  @override
  String get notifyMorningTitle => 'Plan your day';

  @override
  String get notifyMorningBody => 'Pick today\'s focus. Two minutes is enough.';

  @override
  String get notifyEveningTitle => 'Time to reflect';

  @override
  String get notifyEveningBody =>
      'What did you learn today? What will you do differently?';

  @override
  String get notifyWeeklyTitle => 'Weekly review';

  @override
  String get notifyWeeklyBody =>
      'Look back on your week and plan the next one.';

  @override
  String get notifyChannelName => 'Kinwii Reminders';

  @override
  String get notifyChannelDescription =>
      'Planning, reflection and weekly review reminders';

  @override
  String get entryKindLearning => 'Learning';

  @override
  String get entryKindLearnings => 'Learnings';

  @override
  String get entryKindMistake => 'Mistake';

  @override
  String get entryKindMistakes => 'Mistakes';

  @override
  String get entryKindImprovement => 'Improvement';

  @override
  String get entryKindImprovements => 'Improvements';

  @override
  String get entryKindNote => 'Note';

  @override
  String get entryKindNotes => 'Notes';

  @override
  String get entryKindDecision => 'Decision';

  @override
  String get entryKindDecisions => 'Decisions';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get routineEveryDay => 'Every day';

  @override
  String get routineWeekdays => 'Weekdays';

  @override
  String get routineWeekends => 'Weekends';

  @override
  String get listSeparator => ', ';

  @override
  String get lockReason => 'Unlock your Kinwii journal';

  @override
  String get backupNotKinwii => 'This file is not a Kinwii backup.';

  @override
  String get promptDefaultLearned => 'What did I learn today?';

  @override
  String get promptDefaultMistake =>
      'What went wrong, or what mistake did I make?';

  @override
  String get promptDefaultDifferently => 'What will I do differently?';

  @override
  String get promptDefaultDecided =>
      'What did I decide today? Did I think long term?';

  @override
  String get todaySectionPlan => 'Plan';

  @override
  String get todayIntentionHint => 'Today\'s intention (optional)';

  @override
  String get todayFocusTitle => 'Focus';

  @override
  String todayFocusCount(int count, int max) {
    return '$count of $max';
  }

  @override
  String todayFocusEmpty(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'Pick up to $max things that move your goals forward today.',
      one: 'Pick 1 thing that moves your goals forward today.',
    );
    return '$_temp0';
  }

  @override
  String get todayAddFocusTask => 'Add focus task';

  @override
  String get todayOtherTasks => 'Other tasks';

  @override
  String get todayAddTask => 'Add task';

  @override
  String get todaySectionCapture => 'Capture';

  @override
  String todayCaptureCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count today',
    );
    return '$_temp0';
  }

  @override
  String get todayCaptureHint =>
      'Jot it down the moment it happens. It\'ll be waiting in tonight\'s reflection.';

  @override
  String get todaySectionReflect => 'Reflect';

  @override
  String get todayDaysReflectedTooltip => 'Days reflected this week';

  @override
  String todayReflectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reflected',
    );
    return '$_temp0';
  }

  @override
  String get todaySetPriorities =>
      'Set this week\'s priorities so today\'s focus has a direction.';

  @override
  String get todayThisWeek => 'This week:';

  @override
  String todayOverdueTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks left from before',
      one: '1 task left from before',
    );
    return '$_temp0';
  }

  @override
  String get todayOverdueHint => 'Decide what happens to each one.';

  @override
  String todayOverdueDayCarried(String day, int count) {
    return '$day · carried $count×';
  }

  @override
  String get todayOverdueToday => 'Today';

  @override
  String get todayOverdueLater => 'Later';

  @override
  String get todayOverdueDrop => 'Drop';

  @override
  String todayDropTitle(String title) {
    return 'Drop \"$title\"?';
  }

  @override
  String get todayDropHint => 'Why? (optional)';

  @override
  String get todayReflected => 'Reflected';

  @override
  String todayReflectedLearnings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count learnings',
      one: '1 learning',
    );
    return '$_temp0';
  }

  @override
  String todayReflectedMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mistakes',
      one: '1 mistake',
    );
    return '$_temp0';
  }

  @override
  String todayReflectedImprovements(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count improvements',
      one: '1 improvement',
    );
    return '$_temp0';
  }

  @override
  String todayReflectedDecisions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count decisions',
      one: '1 decision',
    );
    return '$_temp0';
  }

  @override
  String get todayEdit => 'Edit';

  @override
  String get todayReflectTitle => 'Reflect on today';

  @override
  String get todayReflectSubtitle =>
      'Learnings, mistakes, what you\'ll do differently · 5 min';

  @override
  String todayFreeDaysUsed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You\'ve used your $count free planning days.',
    );
    return '$_temp0';
  }

  @override
  String todayFreeDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count free planning days left.',
      one: '1 free planning day left.',
    );
    return '$_temp0';
  }

  @override
  String get todaySeePro => 'See Pro';

  @override
  String tasksCarried(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'carried $count×',
    );
    return '$_temp0';
  }

  @override
  String tasksDroppedReason(String reason) {
    return 'Dropped: $reason';
  }

  @override
  String get tasksMenuTomorrow => 'Move to tomorrow';

  @override
  String get tasksMenuPickDay => 'Move to a day…';

  @override
  String get tasksMenuLater => 'Later (no date)';

  @override
  String get tasksMenuDrop => 'Drop…';

  @override
  String get tasksDelete => 'Delete';

  @override
  String get tasksDropTitle => 'Drop this task?';

  @override
  String get tasksDropHint => 'Why? (optional, helps your weekly review)';

  @override
  String get tasksDropAction => 'Drop';

  @override
  String get tasksEditTitle => 'Edit task';

  @override
  String get tasksNewTitle => 'New task';

  @override
  String get tasksTitleHint => 'What needs doing?';

  @override
  String get tasksNotesHint => 'Notes';

  @override
  String get tasksAddNotes => 'Add notes';

  @override
  String get tasksFocusTask => 'Focus task';

  @override
  String tasksFocusFull(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You already have $count focus tasks this day',
      one: 'You already have 1 focus task this day',
    );
    return '$_temp0';
  }

  @override
  String tasksFocusSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'One of the $count things that matter most',
      one: 'The one thing that matters most',
    );
    return '$_temp0';
  }

  @override
  String get tasksWeeklyPriority => 'Weekly priority';

  @override
  String get tasksNone => 'None';

  @override
  String get tasksWhen => 'When';

  @override
  String get tasksDone => 'Done';

  @override
  String get tasksAdd => 'Add';

  @override
  String get tasksToday => 'Today';

  @override
  String get tasksTomorrow => 'Tomorrow';

  @override
  String get tasksPickDay => 'Pick day';

  @override
  String get tasksLater => 'Later';

  @override
  String get routinesTitle => 'Routines';

  @override
  String routinesDoneCount(int done, int total) {
    return '$done of $total';
  }

  @override
  String get routinesEmpty =>
      'Things you do again and again, like posting a video or an hour of SEO. Tick them off each day; they never pile up.';

  @override
  String get routinesNoneToday => 'No routines today.';

  @override
  String get routinesAddRoutine => 'Add routine';

  @override
  String routinesWeekSemantics(int done, int due) {
    String _temp0 = intl.Intl.pluralLogic(
      due,
      locale: localeName,
      other: '$done of $due days this week',
      one: '$done of 1 day this week',
    );
    return '$_temp0';
  }

  @override
  String get routinesEditTitle => 'Edit routine';

  @override
  String get routinesNewTitle => 'New routine';

  @override
  String get routinesSheetIntro =>
      'Something you do again and again. It shows up on Today and never carries over.';

  @override
  String get routinesTitleHint => 'e.g. Post a promo video';

  @override
  String get routinesHowOften => 'How often';

  @override
  String get routinesEveryDay => 'Every day';

  @override
  String get routinesWeekdays => 'Weekdays';

  @override
  String get routinesPickDays => 'Pick days';

  @override
  String get routinesPickOneDay => 'Pick at least one day.';

  @override
  String get routinesGoal => 'Goal';

  @override
  String get routinesNone => 'None';

  @override
  String get routinesDeleteTitle => 'Delete this routine?';

  @override
  String get routinesDeleteMessage =>
      'Its history goes too. Your weekly reviews will no longer show it.';

  @override
  String get routinesDelete => 'Delete';

  @override
  String get routinesDone => 'Done';

  @override
  String get routinesAdd => 'Add';

  @override
  String routinesReviewTally(int done, int due) {
    return '$done/$due';
  }

  @override
  String get proBenefitGoalsShort => 'Unlimited goals';

  @override
  String get proBenefitGoals => 'Work on every goal at once';

  @override
  String get proBenefitDaysShort => 'Unlimited days';

  @override
  String get proBenefitDays => 'Plan and reflect every day, no limit';

  @override
  String get proBenefitRoutinesShort => 'Routines';

  @override
  String get proBenefitRoutines =>
      'Unlimited daily routines, tracked week by week';

  @override
  String get proBenefitInsightsShort => 'Insights';

  @override
  String get proBenefitInsights =>
      'See what keeps getting pushed, week by week';

  @override
  String get proBenefitPromptsShort => 'Your prompts';

  @override
  String get proBenefitPrompts => 'Ask yourself your own reflection questions';

  @override
  String get proBenefitAiShort => 'AI summaries';

  @override
  String get proBenefitAi => 'A private summary of your week, on your phone';

  @override
  String get proUpsellTitle => 'Turn every goal into real progress';

  @override
  String get proUpsellBody =>
      'More goals, unlimited planning days, and insights from your reflections.';

  @override
  String get proSeePlans => 'See Pro plans';

  @override
  String get proMemberUnlocked => 'Everything in Pro is unlocked';

  @override
  String get proTestingTitle => 'Unlocked for testing';

  @override
  String get proTestingDetail =>
      'Every Pro feature is open in this debug build.';

  @override
  String get proBadgeTesting => 'Testing';

  @override
  String get proBadgeActive => 'Active';

  @override
  String get proBadgeTrial => 'Free trial';

  @override
  String get proBadgeEnding => 'Ending';

  @override
  String get proYearlyPlan => 'Yearly plan';

  @override
  String get proMonthlyPlan => 'Monthly plan';

  @override
  String proTrialRenewsYearly(String date) {
    return 'Free trial until $date, then renews yearly';
  }

  @override
  String proTrialRenewsMonthly(String date) {
    return 'Free trial until $date, then renews monthly';
  }

  @override
  String proTrialEnds(String date) {
    return 'Free trial ends $date';
  }

  @override
  String proRenews(String date) {
    return 'Renews $date';
  }

  @override
  String proEnds(String date) {
    return 'Ends $date';
  }

  @override
  String get weekThisWeek => 'This week';

  @override
  String get weekNextWeek => 'Next week';

  @override
  String get weekTapToGoToThisWeek => 'Tap to go to this week';

  @override
  String get weekUpcoming => 'Upcoming';

  @override
  String get weekReviewBanner => 'Weekly review & plan · 15 min';

  @override
  String get weekIntentionLabel => 'Intention';

  @override
  String get weekIntentionHint => 'What is this week about?';

  @override
  String get weekPrioritiesLabel => 'Priorities';

  @override
  String get weekAdd => 'Add';

  @override
  String get weekNoPriorities =>
      'No priorities yet. Pick 1–3 outcomes that would make this week a win.';

  @override
  String get weekDaysLabel => 'Days';

  @override
  String get weekJournalButton => 'Journal';

  @override
  String get weekReflectButton => 'Reflect';

  @override
  String get weekAddTask => 'Add task';

  @override
  String get weekReviewed => 'Week reviewed';

  @override
  String get weekOpen => 'Open';

  @override
  String get weekReviewThisWeek => 'Review this week';

  @override
  String weekPriorityTasks(int done, int total) {
    return '$done/$total tasks';
  }

  @override
  String weekPriorityDoneDefinition(String definition) {
    return 'Done: $definition';
  }

  @override
  String weekLaterHeader(int count) {
    return 'Later · $count';
  }

  @override
  String get weekLaterEmpty => 'Ideas and tasks without a day land here.';

  @override
  String get weekPrioritySheetNewTitle => 'New weekly priority';

  @override
  String get weekPrioritySheetEditTitle => 'Edit priority';

  @override
  String get weekPrioritySheetSubtitle =>
      'An outcome you can finish this week.';

  @override
  String get weekPriorityForGoal => 'For goal';

  @override
  String get weekPriorityNoGoal => 'No goal';

  @override
  String get weekPriorityTitleHint => 'e.g. Ship the landing page';

  @override
  String get weekPrioritySuggest => 'Suggest priorities';

  @override
  String get weekPriorityDoneLabel => 'Done looks like… (optional)';

  @override
  String get weekPriorityDoneHint => 'e.g. Live with pricing and a signup form';

  @override
  String get weekPriorityDeleteTitle => 'Delete this priority?';

  @override
  String get weekPriorityDeleteMessage => 'Tasks linked to it are kept.';

  @override
  String get weekDelete => 'Delete';

  @override
  String get weekSave => 'Save';

  @override
  String weekPriorityLimit(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'Keep it to $max priorities a week. Fewer is better.',
      one: 'Keep it to 1 priority a week. Fewer is better.',
    );
    return '$_temp0';
  }

  @override
  String get reviewStepLookBack => 'Look back';

  @override
  String get reviewStepEntries => 'Your entries';

  @override
  String get reviewStepWrite => 'Write';

  @override
  String get reviewStepPlan => 'Plan next week';

  @override
  String reviewNextStep(String step) {
    return 'Next: $step';
  }

  @override
  String get reviewFinish => 'Finish review';

  @override
  String get reviewDoneSnack => 'Week reviewed. Next week is planned.';

  @override
  String reviewWeekOfTitle(String week) {
    return 'Week of $week';
  }

  @override
  String reviewPlanTitle(String week) {
    return 'Plan $week';
  }

  @override
  String get reviewDone => 'Done';

  @override
  String get reviewLookBackTitle => 'How did the week go?';

  @override
  String get reviewStatFocusDone => 'focus done';

  @override
  String get reviewStatAllTasks => 'all tasks';

  @override
  String get reviewStatDaysReflected => 'days reflected';

  @override
  String get reviewNoPriorities => 'No priorities were set this week.';

  @override
  String get reviewKeptPushed => 'Kept getting pushed';

  @override
  String get reviewKeptPushedHint =>
      'These were carried over again and again. Too big, unclear, or not important?';

  @override
  String reviewKeptPushedPro(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks kept getting pushed. See which with Pro insights.',
      one: '1 task kept getting pushed. See which with Pro insights.',
    );
    return '$_temp0';
  }

  @override
  String get reviewDropped => 'Dropped';

  @override
  String get reviewMoodAndDecisions => 'Mood & decisions';

  @override
  String reviewMoodAverage(String value) {
    return 'Mood $value of 5';
  }

  @override
  String reviewSteadyDays(int steady, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'Steady $steady of $total days',
      one: 'Steady $steady of 1 day',
    );
    return '$_temp0';
  }

  @override
  String reviewLowestMood(String day, String note) {
    return 'Lowest: $day — $note';
  }

  @override
  String reviewDecisionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count decisions',
      one: '1 decision',
    );
    return '$_temp0';
  }

  @override
  String reviewDecisionsLongTerm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count thought long term',
      one: '1 thought long term',
    );
    return '$_temp0';
  }

  @override
  String reviewDecisionsRushed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rushed',
      one: '1 rushed',
    );
    return '$_temp0';
  }

  @override
  String get reviewSegmentDone => 'Done';

  @override
  String get reviewSegmentNotYet => 'Not yet';

  @override
  String get reviewEntriesTitle => 'What the week taught you';

  @override
  String get reviewSummaryHeader => 'Summary (on your device)';

  @override
  String get reviewSummarize => 'Summarize my week';

  @override
  String get reviewSummarizeRetry => 'Couldn\'t summarize. Try again';

  @override
  String get reviewNoEntries =>
      'No learnings, mistakes or improvements this week. That\'s what the evening reflection is for. Even two lines a day add up.';

  @override
  String reviewSectionCount(String label, int count) {
    return '$label · $count';
  }

  @override
  String get reviewWriteTitle => 'Your weekly reflection';

  @override
  String get reviewWritePrompt =>
      'What moved the needle? What wasted your time? What will you stop, start or keep doing?';

  @override
  String get reviewWriteHint => 'This week…';

  @override
  String get reviewPlanIntentionHint => 'What will make this week a win?';

  @override
  String reviewPlanPrioritiesHeader(int count, int max) {
    return 'Priorities · $count/$max';
  }

  @override
  String get reviewPlanPrioritiesHint =>
      '1–3 outcomes per goal that you can finish this week.';

  @override
  String reviewPriorityForGoal(String goal) {
    return 'Priority for \"$goal\"';
  }

  @override
  String get reviewAddPriority => 'Add priority';

  @override
  String get reviewUnfinished => 'Unfinished from last week';

  @override
  String get reviewCarryOver => 'Carry over';

  @override
  String get reviewImprovementsNoted => 'Improvements you noted';

  @override
  String get reviewImprovementsHint => 'Put one into practice this week.';

  @override
  String reviewTaskForDay(String day) {
    return 'Task for $day';
  }

  @override
  String get goalsTitle => 'Goals';

  @override
  String get goalsSubtitle => 'A few goals, pursued for real.';

  @override
  String get goalsEmpty =>
      'What are you working toward?\nA business, a skill, a change in your life.';

  @override
  String get goalsAddGoal => 'Add a goal';

  @override
  String get goalsCompletedArchived => 'Completed & archived';

  @override
  String get goalsStatusCompleted => 'Completed';

  @override
  String get goalsStatusArchived => 'Archived';

  @override
  String goalsWeeksLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks left',
      one: '1 week left',
    );
    return '$_temp0';
  }

  @override
  String get goalsTargetPassed => 'Target date passed';

  @override
  String goalsFocusTasksDone(int percent) {
    return '$percent% focus tasks done';
  }

  @override
  String get goalsNoPriorityThisWeek => 'No priority for this goal this week.';

  @override
  String get goalsMenuEdit => 'Edit';

  @override
  String get goalsMenuComplete => 'Mark completed';

  @override
  String get goalsMenuArchive => 'Archive';

  @override
  String get goalsMenuReactivate => 'Make active again';

  @override
  String get goalsMenuDelete => 'Delete';

  @override
  String get goalsDeleteTitle => 'Delete this goal?';

  @override
  String get goalsDeleteMessage =>
      'Its priorities and journal entries are kept, just no longer linked to a goal.';

  @override
  String goalsTargetWithWeeksLeft(String date, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'Target $date · $weeks weeks left',
      one: 'Target $date · 1 week left',
    );
    return '$_temp0';
  }

  @override
  String get goalsWhyItMatters => 'Why it matters';

  @override
  String get goalsSuccessLooksLike => 'Success looks like';

  @override
  String get goalsMetricWeeksWorked => 'weeks worked on';

  @override
  String get goalsMetricWeeksWithWin => 'weeks with a win';

  @override
  String get goalsMetricFocusDone => 'focus done';

  @override
  String goalsMetricPercent(int percent) {
    return '$percent%';
  }

  @override
  String goalsLessonsHeader(int count) {
    return 'Lessons · $count';
  }

  @override
  String get goalsLessonsSubtitle =>
      'Everything you\'ve learned, got wrong and improved on this goal.';

  @override
  String get goalsFilterAll => 'All';

  @override
  String get goalsLessonsEmpty =>
      'Nothing yet. Your evening reflections will fill this in.';

  @override
  String get goalsWeeklyPriorities => 'Weekly priorities';

  @override
  String get goalsNoWeeklyPriorities => 'No weekly priorities yet.';

  @override
  String get goalsSheetNewTitle => 'New goal';

  @override
  String get goalsSheetEditTitle => 'Edit goal';

  @override
  String get goalsFieldGoal => 'Goal';

  @override
  String get goalsFieldGoalHint => 'e.g. Get my first 10 paying customers';

  @override
  String get goalsFieldWhy => 'Why it matters (optional)';

  @override
  String get goalsFieldSuccess => 'Success looks like… (optional)';

  @override
  String get goalsFieldSuccessHint => 'How will you know you got there?';

  @override
  String get goalsTargetDate => 'Target date';

  @override
  String goalsTargetDateSubtitle(String date, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$date · $weeks weeks from now',
      one: '$date · 1 week from now',
    );
    return '$_temp0';
  }

  @override
  String get goalsCreate => 'Create goal';

  @override
  String get goalsSave => 'Save';
}
