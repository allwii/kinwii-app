// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Kinwii';

  @override
  String get onboardingCategoryBusiness => 'Créer une entreprise';

  @override
  String get onboardingCategorySkill => 'Maîtriser une compétence';

  @override
  String get onboardingCategoryFitness => 'Me remettre en forme';

  @override
  String get onboardingCategoryCareer => 'Évoluer dans ma carrière';

  @override
  String get onboardingCategoryMoney => 'Argent';

  @override
  String get onboardingCategoryOther => 'Autre chose';

  @override
  String get onboardingSuggestBusiness1 =>
      'Trouver mes 10 premiers clients payants';

  @override
  String get onboardingSuggestBusiness2 => 'Lancer mon produit';

  @override
  String get onboardingSuggestBusiness3 =>
      'Atteindre 1 000 € de chiffre d’affaires mensuel';

  @override
  String get onboardingSuggestSkill1 => 'Tenir une conversation en espagnol';

  @override
  String get onboardingSuggestSkill2 => 'Publier ma première app';

  @override
  String get onboardingSuggestSkill3 => 'Jouer 10 morceaux à la guitare';

  @override
  String get onboardingSuggestFitness1 => 'Courir un 10 km';

  @override
  String get onboardingSuggestFitness2 => 'Faire du sport 3 fois par semaine';

  @override
  String get onboardingSuggestFitness3 => 'Perdre 5 kg sainement';

  @override
  String get onboardingSuggestCareer1 => 'Obtenir une promotion';

  @override
  String get onboardingSuggestCareer2 =>
      'Décrocher un nouveau poste qui me plaît';

  @override
  String get onboardingSuggestCareer3 => 'Mener mon premier grand projet';

  @override
  String get onboardingSuggestMoney1 =>
      'Mettre de côté 3 mois d’épargne de précaution';

  @override
  String get onboardingSuggestMoney2 => 'Rembourser ma carte de crédit';

  @override
  String get onboardingSuggestMoney3 => 'Investir chaque mois';

  @override
  String get onboardingSuggestOther1 => 'Écrire un livre';

  @override
  String get onboardingSuggestOther2 => 'Écrire tous les jours';

  @override
  String get onboardingSuggestOther3 => 'Terminer mon diplôme';

  @override
  String get onboardingStruggleBusy => 'Toujours occupé, mais je n’avance pas';

  @override
  String get onboardingStruggleBusyBenefit => 'Trois tâches clés par jour';

  @override
  String get onboardingStruggleBusyDetail =>
      'Chacune est liée à une priorité de la semaine : vos efforts deviennent des progrès.';

  @override
  String get onboardingStruggleFading =>
      'Mes objectifs s’essoufflent au bout de quelques semaines';

  @override
  String get onboardingStruggleFadingBenefit =>
      'Votre objectif, chaque semaine';

  @override
  String get onboardingStruggleFadingDetail =>
      'Chaque semaine part de votre objectif et de vos raisons : il ne sort jamais de votre champ de vision.';

  @override
  String get onboardingStruggleMidweek =>
      'Mes plans s’effondrent en milieu de semaine';

  @override
  String get onboardingStruggleMidweekBenefit =>
      'Des plans qui plient sans rompre';

  @override
  String get onboardingStruggleMidweekDetail =>
      'Les tâches non terminées sont reportées, et la revue de la semaine montre ce qui glisse sans cesse.';

  @override
  String get onboardingStruggleMistakes =>
      'Je refais toujours les mêmes erreurs';

  @override
  String get onboardingStruggleMistakesBenefit =>
      'Vos erreurs deviennent des améliorations';

  @override
  String get onboardingStruggleMistakesDetail =>
      'Cinq minutes chaque soir transforment ce qui n’a pas marché en tâche pour demain.';

  @override
  String get onboardingStruggleJournal =>
      'Mon journal est un bloc de texte illisible';

  @override
  String get onboardingStruggleJournalBenefit => 'Un journal vraiment utile';

  @override
  String get onboardingStruggleJournalDetail =>
      'Leçons, erreurs et améliorations, classées et consultables par objectif.';

  @override
  String get onboardingStruggleOverwhelm =>
      'Trop de choses à faire, je ne sais pas par où commencer';

  @override
  String get onboardingStruggleOverwhelmBenefit =>
      'Toujours savoir quoi faire ensuite';

  @override
  String get onboardingStruggleOverwhelmDetail =>
      'Choisissez en quelques secondes l’essentiel du jour parmi les priorités de la semaine.';

  @override
  String get onboardingWelcomeTitle =>
      'Vous travaillez sur quelque chose de difficile ?';

  @override
  String get onboardingWelcomeBody =>
      'Kinwii transforme un grand objectif en actions pour aujourd’hui, et vous aide à progresser un peu chaque soir.';

  @override
  String get onboardingWelcomePrivacy =>
      'Privé : tout reste sur votre téléphone. Aucun compte.';

  @override
  String get onboardingGetStarted => 'Commencer';

  @override
  String get onboardingRestoreBackup => 'Restaurer une sauvegarde';

  @override
  String get onboardingCategoryTitle => 'Quel est votre objectif ?';

  @override
  String get onboardingCategorySubtitle =>
      'Choisissez le plus proche. Vous pourrez tout modifier plus tard.';

  @override
  String get onboardingGoalTitle => 'Nommez votre objectif';

  @override
  String get onboardingGoalSubtitle =>
      'Quelque chose à accomplir en 12 semaines environ.';

  @override
  String get onboardingGoalHint => 'Mon objectif est de…';

  @override
  String onboardingGoalTarget(String date) {
    return 'Échéance : $date';
  }

  @override
  String get onboardingChange => 'Modifier';

  @override
  String get onboardingContinue => 'Continuer';

  @override
  String get onboardingWhyTitle => 'Pourquoi est-ce important pour vous ?';

  @override
  String get onboardingWhySubtitle =>
      'Les jours difficiles, vos raisons vous font tenir. Nous les afficherons avec votre objectif.';

  @override
  String get onboardingWhyHint => 'Parce que…';

  @override
  String get onboardingWhyOption1 => 'Je veux être mon propre patron';

  @override
  String get onboardingWhyOption2 => 'Je veux prouver que j’en suis capable';

  @override
  String get onboardingWhyOption3 => 'Je veux plus de liberté';

  @override
  String get onboardingWhyOption4 => 'Je veux être fier de moi';

  @override
  String get onboardingSkip => 'Passer';

  @override
  String get onboardingReflectTitle => 'Comment aimez-vous faire le bilan ?';

  @override
  String get onboardingReflectSubtitle =>
      'Chaque soir, cela prend environ 5 minutes. Vous pouvez changer à tout moment.';

  @override
  String get onboardingReflectPrompts => 'Répondre à quelques questions';

  @override
  String get onboardingReflectPromptsDetail =>
      'Comment était mon humeur ? Qu’ai-je appris ? Qu’est-ce qui n’a pas marché ? Que vais-je faire autrement ? Qu’ai-je décidé ?';

  @override
  String get onboardingReflectFree => 'Écrire librement';

  @override
  String get onboardingReflectFreeDetail =>
      'Une page blanche, comme un journal. Kinwii en extrait vos leçons, vos erreurs et vos améliorations.';

  @override
  String get onboardingFirstWeekTitle => 'Votre première semaine';

  @override
  String onboardingFirstWeekSubtitle(String goal) {
    return 'Pour « $goal ». Tout est modifiable.';
  }

  @override
  String onboardingThisWeeksPriorities(String week) {
    return 'PRIORITÉS DE LA SEMAINE · $week';
  }

  @override
  String get onboardingAddPriority => 'Ajouter une priorité';

  @override
  String get onboardingTodaysFirstFocus => 'PREMIÈRE TÂCHE CLÉ DU JOUR';

  @override
  String get onboardingFirstTaskHint =>
      'Le plus petit pas possible aujourd’hui';

  @override
  String get onboardingCommitWeek => 'Je m’engage pour cette semaine';

  @override
  String get onboardingAddOnePriority =>
      'Ajoutez au moins une priorité pour cette semaine.';

  @override
  String get onboardingStrugglesTitle => 'Qu’est-ce qui vous freine ?';

  @override
  String get onboardingStrugglesSubtitle =>
      'Choisissez tout ce qui vous ressemble.';

  @override
  String get onboardingMirrorNone =>
      'Les objectifs difficiles n’échouent pas par manque d’effort.';

  @override
  String get onboardingMirrorMany =>
      'Vous n’êtes pas paresseux. Il vous manque une boucle.';

  @override
  String get onboardingMirrorOne => 'Ce n’est pas une question de volonté.';

  @override
  String get onboardingMirrorBody =>
      'Les grands objectifs se perdent entre « un jour » et aujourd’hui. Et les leçons de chaque journée s’envolent si vous ne les notez pas là où vous vous en servirez.';

  @override
  String get onboardingMirrorLoop =>
      'Kinwii fait tourner cette boucle avec vous : planifier la semaine, vous concentrer chaque jour, faire le bilan chaque soir et emporter ce que vous avez appris dans le lendemain.';

  @override
  String get onboardingBuildPlan => 'Créer mon plan';

  @override
  String get onboardingLoopPlan => 'Planifier';

  @override
  String get onboardingLoopDo => 'Agir';

  @override
  String get onboardingLoopReflect => 'Réfléchir';

  @override
  String get onboardingLoopImprove => 'Progresser';

  @override
  String onboardingPlanGoalLabel(String date) {
    return 'OBJECTIF · D’ICI LE $date';
  }

  @override
  String onboardingPlanBecause(String why) {
    return 'Parce que $why';
  }

  @override
  String get onboardingPlanThisWeek => 'CETTE SEMAINE';

  @override
  String get onboardingPlanTodaysFocus => 'TÂCHE CLÉ DU JOUR';

  @override
  String get onboardingPlanTonight => 'CE SOIR';

  @override
  String get onboardingPlanReflectTitle => '5 minutes de bilan';

  @override
  String get onboardingPlanReflectDetail =>
      'Ce que vous avez appris, ce qui n’a pas marché, ce que vous ferez autrement';

  @override
  String get onboardingPlanReady => 'Votre plan est prêt';

  @override
  String get onboardingPlanReadySubtitle =>
      'De votre objectif à ce que vous faites aujourd’hui, d’un seul fil.';

  @override
  String get onboardingBenefitsTitleDefault => 'Ce qui change dès aujourd’hui';

  @override
  String get onboardingBenefitsTitle => 'Ce qui change pour vous';

  @override
  String get onboardingBenefitsSubtitle =>
      'Vous nous avez dit ce qui vous freine. Voici ce que Kinwii y apporte.';

  @override
  String get onboardingBenefitsPrivacy => 'Tout reste sur votre téléphone.';

  @override
  String get onboardingRemindersTitle => 'Quand vous faire signe ?';

  @override
  String get onboardingRemindersSubtitle =>
      'Un petit rappel pour planifier, un autre pour faire le bilan. C’est toute l’habitude.';

  @override
  String get onboardingReminderPlan => 'Planifier la journée';

  @override
  String get onboardingReminderPlanDetail => 'Choisir l’essentiel du jour';

  @override
  String get onboardingReminderReflect => 'Bilan';

  @override
  String get onboardingReminderReflectDetail =>
      'Leçons, erreurs, améliorations';

  @override
  String get onboardingRemindersWeekly =>
      'Et un rappel pour la revue de la semaine, le dimanche soir.';

  @override
  String get onboardingTurnOnReminders => 'Activer les rappels';

  @override
  String get onboardingNotNow => 'Plus tard';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get settingsNotificationsDenied =>
      'Les notifications sont désactivées pour Kinwii. Activez-les dans Réglages.';

  @override
  String get settingsReminders => 'Rappels';

  @override
  String get settingsNotificationsOff =>
      'Les notifications sont désactivées pour Kinwii.';

  @override
  String get settingsOpenSettings => 'Ouvrir Réglages';

  @override
  String get settingsRemindersFooter =>
      'Un petit rappel pour planifier la journée, un pour le bilan du soir et un pour la revue de la semaine.';

  @override
  String get settingsReminderPlan => 'Planifier la journée';

  @override
  String get settingsReminderEvening => 'Bilan du soir';

  @override
  String get settingsReminderWeekly => 'Revue de la semaine';

  @override
  String get settingsReminderWeeklyDay => 'Le dimanche';

  @override
  String get settingsReflection => 'Bilan';

  @override
  String get settingsReflectionFooter =>
      'Notez votre humeur et répondez à quatre questions chaque soir, ou écrivez librement et laissez Kinwii en extraire vos leçons, erreurs, améliorations et décisions.';

  @override
  String get settingsReflectionStyle => 'Style de bilan';

  @override
  String get settingsReflectionStylePrompts => 'Questions';

  @override
  String get settingsReflectionStyleFree => 'Écriture libre';

  @override
  String get settingsReflectionPrompts => 'Questions du bilan';

  @override
  String get settingsPrivacy => 'Confidentialité';

  @override
  String get settingsPrivacyLockOn =>
      'Kinwii demande Face ID ou votre code à l’ouverture.';

  @override
  String get settingsPrivacyLockOnAndroid =>
      'L\'ouverture de Kinwii demande votre empreinte, votre visage ou le verrouillage de l\'écran.';

  @override
  String get settingsPrivacyLockUnavailable =>
      'Définissez un code sur ce téléphone pour verrouiller Kinwii.';

  @override
  String get settingsPrivacyAi =>
      'L’IA fonctionne sur ce téléphone : rien de ce que vous écrivez n’est envoyé.';

  @override
  String get settingsPrivacyUsage =>
      'Les données d’utilisation indiquent quels écrans sont utilisés, jamais ce que vous écrivez.';

  @override
  String get settingsLockFaceId => 'Verrouiller avec Face ID';

  @override
  String get settingsLockAndroid => 'Verrouiller Kinwii';

  @override
  String get settingsOnDeviceAi => 'IA sur l’appareil';

  @override
  String get settingsAiUnavailable => 'Non disponible sur ce téléphone';

  @override
  String get settingsShareUsage => 'Partager les données d’utilisation';

  @override
  String get settingsYourData => 'Vos données';

  @override
  String get settingsDataFooter =>
      'Tout reste sur ce téléphone et figure dans la sauvegarde iCloud ou Google de votre appareil. Exportez une copie à tout moment.';

  @override
  String get settingsExport => 'Exporter mes données';

  @override
  String get settingsImport => 'Importer une sauvegarde';

  @override
  String get settingsSupport => 'Assistance';

  @override
  String get settingsSendFeedback => 'Envoyer un avis';

  @override
  String get settingsRate => 'Noter Kinwii';

  @override
  String get settingsShare => 'Partager Kinwii';

  @override
  String get settingsShareText =>
      'Kinwii : planifiez votre semaine, concentrez-vous sur l’essentiel, apprenez de chaque journée.';

  @override
  String get settingsAbout => 'À propos';

  @override
  String get settingsTerms => 'Conditions d’utilisation';

  @override
  String get settingsPrivacyPolicy => 'Politique de confidentialité';

  @override
  String get settingsFooterTagline =>
      'Votre journal reste sur ce téléphone. Aucun compte, aucune pub.';

  @override
  String get settingsRestorePurchases => 'Restaurer les achats';

  @override
  String get settingsRedeemCode => 'Utiliser un code';

  @override
  String settingsFreeDaysUsed(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other:
          'Vos $total jours de planification gratuits sont utilisés · 1 objectif avec l’offre gratuite',
      one:
          'Votre jour de planification gratuit est utilisé · 1 objectif avec l’offre gratuite',
    );
    return '$_temp0';
  }

  @override
  String settingsFreeDaysLeft(int left, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other:
          '$left jours de planification gratuits restants sur $total · 1 objectif avec l’offre gratuite',
      one:
          '1 jour de planification gratuit restant sur $total · 1 objectif avec l’offre gratuite',
    );
    return '$_temp0';
  }

  @override
  String get settingsTesting => 'Tests';

  @override
  String get settingsTestingFooter =>
      'Versions de test uniquement. Débloque toutes les fonctions Pro sans achat.';

  @override
  String get settingsTestingUnlock => 'Débloquer Pro';

  @override
  String get settingsProRestored => 'Kinwii Pro est restauré.';

  @override
  String get settingsProNotFound =>
      'Aucun achat Kinwii Pro trouvé pour ce compte.';

  @override
  String get settingsRestoreFailed =>
      'Impossible de restaurer les achats. Réessayez plus tard.';

  @override
  String get settingsStylePromptsTitle => 'Répondre aux questions';

  @override
  String get settingsStylePromptsDetail =>
      'Quatre questions : ce que vous avez appris, ce qui n’a pas marché, ce que vous ferez autrement et ce que vous avez décidé.';

  @override
  String get settingsStyleFreeTitle => 'Écrire librement';

  @override
  String get settingsStyleFreeDetail =>
      'Une page blanche. Kinwii en extrait les leçons, les erreurs et les améliorations.';

  @override
  String settingsNoMailApp(String email) {
    return 'Aucune app de messagerie trouvée. Écrivez à $email depuis n’importe quelle app de messagerie.';
  }

  @override
  String get settingsBackupSubject => 'Sauvegarde Kinwii';

  @override
  String settingsExportFailed(String error) {
    return 'Échec de l’exportation : $error';
  }

  @override
  String get settingsPromptsIntro =>
      'Les quatre questions auxquelles vous répondez chaque soir : une leçon, une erreur, une amélioration, une décision.';

  @override
  String get settingsReset => 'Réinitialiser';

  @override
  String get settingsSave => 'Enregistrer';

  @override
  String get settingsImportTitle => 'Importer une sauvegarde ?';

  @override
  String get settingsImportMessage =>
      'Tout le contenu actuel de Kinwii sera remplacé par celui de la sauvegarde.';

  @override
  String get settingsImportAction => 'Choisir un fichier';

  @override
  String get settingsImported => 'Sauvegarde importée.';

  @override
  String settingsImportFailed(String error) {
    return 'Échec de l’importation : $error';
  }

  @override
  String get lockTitle => 'Votre journal est verrouillé';

  @override
  String get lockUnlock => 'Déverrouiller';

  @override
  String get shellTabToday => 'Aujourd’hui';

  @override
  String get shellTabWeek => 'Semaine';

  @override
  String get shellTabGoals => 'Objectifs';

  @override
  String get shellTabJournal => 'Journal';

  @override
  String get reflectStepCloseDay => 'Clore la journée';

  @override
  String get reflectStepWrite => 'Écrire';

  @override
  String get reflectStepTomorrow => 'Préparer demain';

  @override
  String get reflectTitleToday => 'Bilan du jour';

  @override
  String get reflectNext => 'Suivant';

  @override
  String get reflectFinish => 'Terminer le bilan';

  @override
  String get reflectSavedSnack => 'Enregistré. Demain est prêt.';

  @override
  String get reflectModeFreeWrite => 'Écriture libre';

  @override
  String get reflectModePrompts => 'Questions';

  @override
  String get reflectNoTasks => 'Aucune tâche aujourd’hui.';

  @override
  String reflectDoneOfTotal(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done sur $total faites',
      one: '$done sur 1 faite',
    );
    return '$_temp0';
  }

  @override
  String reflectFocusDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clés',
      one: '1 clé',
    );
    return '$_temp0';
  }

  @override
  String get reflectAllClosed => 'Tout est bouclé. Bien joué.';

  @override
  String get reflectOpenTasksHelp =>
      'Décidez du sort de ce qui reste. Reporter, c’est normal. Reporter la même chose tous les jours, c’est un signal.';

  @override
  String reflectCarriedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'reportée $count×',
      one: 'reportée 1×',
    );
    return '$_temp0';
  }

  @override
  String get reflectTaskDone => 'Faite';

  @override
  String get reflectTaskTomorrow => 'Demain';

  @override
  String get reflectTaskDrop => 'Abandonner';

  @override
  String get reflectDropTitle => 'Abandonner cette tâche ?';

  @override
  String get reflectDropHint => 'Pourquoi ? (facultatif)';

  @override
  String get reflectDoneToday => 'Fait aujourd’hui';

  @override
  String get reflectHintLearning => 'Écrivez autant que vous voulez…';

  @override
  String get reflectHintMistake => 'Soyez honnête, pas sévère…';

  @override
  String get reflectHintImprovement => 'La prochaine fois, je vais…';

  @override
  String get reflectHintDecision =>
      'Laissez vide s’il n’y a pas eu de vraie décision aujourd’hui…';

  @override
  String get reflectSaveAndAddAnother => 'Enregistrer et en ajouter un autre';

  @override
  String get reflectNotesToday => 'Notes prises aujourd’hui';

  @override
  String get reflectFreeWriteTitle => 'Écrivez librement sur votre journée.';

  @override
  String get reflectFreeWriteSubtitle =>
      'Ce qui s’est passé, ce que vous avez appris, ce qui n’a pas marché, ce que vous changeriez.';

  @override
  String get reflectFreeWriteHint => 'Aujourd’hui…';

  @override
  String get reflectSortButton => 'Extraire leçons, erreurs et améliorations';

  @override
  String get reflectSortNothing =>
      'Rien de clair à extraire. Vous pouvez ajouter des éléments vous-même ci-dessous.';

  @override
  String get reflectSuggestedOnDevice => 'Suggéré sur votre appareil';

  @override
  String get reflectSuggestedFromWords => 'Suggéré à partir de vos mots';

  @override
  String get reflectSuggestionsHelp =>
      'Touchez une étiquette pour la changer. Décochez ce qui ne convient pas.';

  @override
  String get reflectDiscard => 'Ignorer';

  @override
  String reflectSaveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enregistrer $count',
      one: 'Enregistrer 1',
    );
    return '$_temp0';
  }

  @override
  String get reflectSavedFromToday => 'Enregistré aujourd’hui';

  @override
  String get reflectAdd => 'Ajouter';

  @override
  String get reflectNothingYet => 'Rien pour l’instant.';

  @override
  String get reflectSetUpTomorrowTitle => 'Préparer demain';

  @override
  String reflectSetUpDay(String day) {
    return 'Préparer $day';
  }

  @override
  String get reflectTomorrowHelp =>
      'Transformez ce que vous ferez autrement en quelque chose que vous ferez vraiment.';

  @override
  String get reflectYourImprovements => 'Vos améliorations';

  @override
  String get reflectMakeTask => 'En faire une tâche';

  @override
  String get reflectTaskForTomorrow => 'Tâche pour demain';

  @override
  String reflectTaskForDay(String day) {
    return 'Tâche pour $day';
  }

  @override
  String get reflectAddTask => 'Ajouter la tâche';

  @override
  String get reflectNothingPlanned => 'Rien de prévu pour l’instant.';

  @override
  String get reflectMoodQuestion => 'Comment était votre humeur aujourd’hui ?';

  @override
  String get reflectMoodLow => 'Mal';

  @override
  String get reflectMoodDown => 'Bof';

  @override
  String get reflectMoodOkay => 'Correct';

  @override
  String get reflectMoodGood => 'Bien';

  @override
  String get reflectMoodGreat => 'Super';

  @override
  String reflectMoodSemantics(String mood) {
    return 'Humeur : $mood';
  }

  @override
  String get reflectSteadyQuestion => 'Suis-je resté calme sous la pression ?';

  @override
  String get reflectSteadyYes => 'Oui';

  @override
  String get reflectSteadyMostly => 'Plutôt';

  @override
  String get reflectSteadyNo => 'Non';

  @override
  String get reflectMoodNoteHint =>
      'Qu’est-ce qui a joué sur votre humeur ? (facultatif)';

  @override
  String get journalHintLearning => 'Qu’avez-vous appris ou compris ?';

  @override
  String get journalHintMistake =>
      'Qu’est-ce qui n’a pas marché ? Soyez honnête, pas sévère.';

  @override
  String get journalHintImprovement => 'Que ferez-vous autrement ?';

  @override
  String get journalHintNote => 'Tout ce qui mérite d’être retenu';

  @override
  String get journalHintDecision => 'Qu’avez-vous décidé, et pourquoi ?';

  @override
  String get journalDelete => 'Supprimer';

  @override
  String get journalSave => 'Enregistrer';

  @override
  String get journalMetaLongTerm => 'pensée à long terme';

  @override
  String get journalMetaRushed => 'précipitée';

  @override
  String get journalMetaTurnedIntoTask => 'transformée en tâche';

  @override
  String get journalThoughtItThrough => 'J’ai réfléchi :';

  @override
  String get journalLongTerm => 'À long terme';

  @override
  String get journalRushed => 'Dans l’urgence';

  @override
  String get journalReflect => 'Bilan';

  @override
  String get journalEditReflection => 'Modifier';

  @override
  String journalTasksDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tâches · $count faites',
      one: 'Tâches · 1 faite',
    );
    return '$_temp0';
  }

  @override
  String journalTaskDropped(String title, String reason) {
    return '$title — abandonnée : $reason';
  }

  @override
  String get journalMood => 'Humeur';

  @override
  String get journalSteadyYes => 'resté calme';

  @override
  String get journalSteadyMostly => 'plutôt calme';

  @override
  String get journalSteadyNo => 'pas calme';

  @override
  String get journalSectionJournal => 'Journal';

  @override
  String get journalAddEntry => 'Ajouter une entrée';

  @override
  String get journalTitle => 'Journal';

  @override
  String get journalSearchHint => 'Chercher dans tout ce que vous avez écrit';

  @override
  String get journalWeeklyReviews => 'Revues de la semaine';

  @override
  String get journalNothingMatches => 'Aucun résultat.';

  @override
  String get journalEmpty =>
      'Vos bilans seront rangés ici.\nÉcrivez le premier ce soir.';

  @override
  String journalMoreEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ $count autres',
      one: '+ 1 autre',
    );
    return '$_temp0';
  }

  @override
  String get journalWeeklyEmpty =>
      'Vos revues de la semaine seront rangées ici.';

  @override
  String journalWeekOf(String date) {
    return 'Semaine du $date';
  }

  @override
  String journalQuoted(String text) {
    return '« $text »';
  }

  @override
  String get aiPriorityBusiness1 => 'Parler à 5 clients potentiels';

  @override
  String get aiPriorityBusiness2 => 'Livrer une petite partie du produit';

  @override
  String get aiPriorityBusiness3 =>
      'Mettre en place un moyen de toucher de nouvelles personnes';

  @override
  String get aiPrioritySkill1 => 'Faire 4 séances de pratique concentrée';

  @override
  String get aiPrioritySkill2 => 'Terminer une leçon, un chapitre ou un module';

  @override
  String get aiPrioritySkill3 => 'Créer une petite chose avec cette compétence';

  @override
  String get aiPriorityFitness1 => 'Faire 3 séances de sport';

  @override
  String get aiPriorityFitness2 => 'Dormir 7 h ou plus 5 nuits';

  @override
  String get aiPriorityFitness3 => 'Prévoir et préparer des repas sains';

  @override
  String get aiPriorityCareer1 => 'Terminer un travail qui se voit';

  @override
  String get aiPriorityCareer2 => 'Avoir une conversation sur ma carrière';

  @override
  String get aiPriorityCareer3 => 'Apprendre une chose qui me fait progresser';

  @override
  String get aiPriorityMoney1 =>
      'Passer en revue les dépenses de la semaine dernière';

  @override
  String get aiPriorityMoney2 =>
      'Verser de l’argent à l’épargne ou sur une dette';

  @override
  String get aiPriorityMoney3 => 'Supprimer ou renégocier une dépense';

  @override
  String aiPriorityAny1(String goal) {
    return 'Faire le premier pas concret vers « $goal »';
  }

  @override
  String get aiPriorityAny2 => 'Bloquer 3 séances de travail concentré';

  @override
  String get aiPriorityAny3 => 'Éliminer un obstacle';

  @override
  String get aiKeywordsLearning =>
      'appris|apprend|compris|réalisé|rendu compte|remarqué|découvert|constaté|leçon|retenu|en fait|j’ai vu que|j\'ai vu que';

  @override
  String get aiKeywordsMistake =>
      'erreur|raté|échoué|échec|oublié|aurais dû|n’aurais pas dû|n\'aurais pas dû|perdu du temps|procrastin|trop tard|distrait|pas réussi|manqué|mal géré';

  @override
  String get aiKeywordsImprovement =>
      'la prochaine fois|demain|je vais|je ferai|désormais|à l’avenir|à l\'avenir|je devrais|il faut que|je dois|je compte|dorénavant|commencer à';

  @override
  String get aiKeywordsDecision =>
      'décidé|décide de|décision|choisi|opté|je m’engage|je m\'engage|résolu|tranché|engagé à';

  @override
  String get aiTaskPrefixes =>
      'la prochaine fois|demain|je vais|je ferai|je devrais|je dois|il faut que je|désormais|à l’avenir|à l\'avenir|dorénavant';

  @override
  String get notifyMorningTitle => 'Planifiez votre journée';

  @override
  String get notifyMorningBody =>
      'Choisissez l’essentiel du jour. Deux minutes suffisent.';

  @override
  String get notifyEveningTitle => 'L’heure du bilan';

  @override
  String get notifyEveningBody =>
      'Qu’avez-vous appris aujourd’hui ? Que ferez-vous autrement ?';

  @override
  String get notifyWeeklyTitle => 'Revue de la semaine';

  @override
  String get notifyWeeklyBody =>
      'Repensez à votre semaine et préparez la suivante.';

  @override
  String get notifyChannelName => 'Rappels Kinwii';

  @override
  String get notifyChannelDescription =>
      'Rappels de planification, de bilan et de revue de la semaine';

  @override
  String get entryKindLearning => 'Leçon';

  @override
  String get entryKindLearnings => 'Leçons';

  @override
  String get entryKindMistake => 'Erreur';

  @override
  String get entryKindMistakes => 'Erreurs';

  @override
  String get entryKindImprovement => 'Amélioration';

  @override
  String get entryKindImprovements => 'Améliorations';

  @override
  String get entryKindNote => 'Note';

  @override
  String get entryKindNotes => 'Notes';

  @override
  String get entryKindDecision => 'Décision';

  @override
  String get entryKindDecisions => 'Décisions';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonDelete => 'Supprimer';

  @override
  String get routineEveryDay => 'Tous les jours';

  @override
  String get routineWeekdays => 'En semaine';

  @override
  String get routineWeekends => 'Le week-end';

  @override
  String get listSeparator => ', ';

  @override
  String get lockReason => 'Déverrouillez votre journal Kinwii';

  @override
  String get backupNotKinwii => 'Ce fichier n’est pas une sauvegarde Kinwii.';

  @override
  String get promptDefaultLearned => 'Qu’ai-je appris aujourd’hui ?';

  @override
  String get promptDefaultMistake =>
      'Qu’est-ce qui n’a pas marché, ou quelle erreur ai-je faite ?';

  @override
  String get promptDefaultDifferently => 'Que vais-je faire autrement ?';

  @override
  String get promptDefaultDecided =>
      'Qu’ai-je décidé aujourd’hui ? Ai-je pensé à long terme ?';

  @override
  String get todaySectionPlan => 'Planifier';

  @override
  String get todayIntentionHint => 'Intention du jour (facultatif)';

  @override
  String get todayFocusTitle => 'Tâches clés';

  @override
  String todayFocusCount(int count, int max) {
    return '$count sur $max';
  }

  @override
  String todayFocusEmpty(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other:
          'Choisissez jusqu’à $max choses qui font avancer vos objectifs aujourd’hui.',
      one: 'Choisissez 1 chose qui fait avancer vos objectifs aujourd’hui.',
    );
    return '$_temp0';
  }

  @override
  String get todayAddFocusTask => 'Ajouter une tâche clé';

  @override
  String get todayOtherTasks => 'Autres tâches';

  @override
  String get todayAddTask => 'Ajouter une tâche';

  @override
  String get todaySectionCapture => 'Noter';

  @override
  String todayCaptureCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aujourd’hui',
      one: '$count aujourd’hui',
    );
    return '$_temp0';
  }

  @override
  String get todayCaptureHint =>
      'Notez-le sur le moment. Vous le retrouverez dans le bilan de ce soir.';

  @override
  String get todaySectionReflect => 'Bilan';

  @override
  String get todayDaysReflectedTooltip => 'Jours avec bilan cette semaine';

  @override
  String todayReflectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bilans',
      one: '$count bilan',
    );
    return '$_temp0';
  }

  @override
  String get todaySetPriorities =>
      'Fixez les priorités de la semaine pour donner une direction à vos tâches clés.';

  @override
  String get todayThisWeek => 'Cette semaine :';

  @override
  String todayOverdueTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tâches restées en suspens',
      one: '1 tâche restée en suspens',
    );
    return '$_temp0';
  }

  @override
  String get todayOverdueHint => 'Décidez du sort de chacune.';

  @override
  String todayOverdueDayCarried(String day, int count) {
    return '$day · reportée $count×';
  }

  @override
  String get todayOverdueToday => 'Aujourd’hui';

  @override
  String get todayOverdueLater => 'Plus tard';

  @override
  String get todayOverdueDrop => 'Abandonner';

  @override
  String todayDropTitle(String title) {
    return 'Abandonner « $title » ?';
  }

  @override
  String get todayDropHint => 'Pourquoi ? (facultatif)';

  @override
  String get todayReflected => 'Bilan fait';

  @override
  String todayReflectedLearnings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count leçons',
      one: '1 leçon',
    );
    return '$_temp0';
  }

  @override
  String todayReflectedMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count erreurs',
      one: '1 erreur',
    );
    return '$_temp0';
  }

  @override
  String todayReflectedImprovements(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count améliorations',
      one: '1 amélioration',
    );
    return '$_temp0';
  }

  @override
  String todayReflectedDecisions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count décisions',
      one: '1 décision',
    );
    return '$_temp0';
  }

  @override
  String get todayEdit => 'Modifier';

  @override
  String get todayReflectTitle => 'Faire le bilan du jour';

  @override
  String get todayReflectSubtitle =>
      'Leçons, erreurs, ce que vous ferez autrement · 5 min';

  @override
  String todayFreeDaysUsed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vous avez utilisé vos $count jours de planification gratuits.',
      one: 'Vous avez utilisé votre jour de planification gratuit.',
    );
    return '$_temp0';
  }

  @override
  String todayFreeDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il reste $count jours de planification gratuits.',
      one: 'Il reste 1 jour de planification gratuit.',
    );
    return '$_temp0';
  }

  @override
  String get todaySeePro => 'Voir Pro';

  @override
  String tasksCarried(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'reportée $count×',
      one: 'reportée $count×',
    );
    return '$_temp0';
  }

  @override
  String tasksDroppedReason(String reason) {
    return 'Abandonnée : $reason';
  }

  @override
  String get tasksMenuTomorrow => 'Reporter à demain';

  @override
  String get tasksMenuPickDay => 'Déplacer à un autre jour…';

  @override
  String get tasksMenuLater => 'Plus tard (sans date)';

  @override
  String get tasksMenuDrop => 'Abandonner…';

  @override
  String get tasksDelete => 'Supprimer';

  @override
  String get tasksDropTitle => 'Abandonner cette tâche ?';

  @override
  String get tasksDropHint =>
      'Pourquoi ? (facultatif, utile pour la revue de la semaine)';

  @override
  String get tasksDropAction => 'Abandonner';

  @override
  String get tasksEditTitle => 'Modifier la tâche';

  @override
  String get tasksNewTitle => 'Nouvelle tâche';

  @override
  String get tasksTitleHint => 'Que faut-il faire ?';

  @override
  String get tasksNotesHint => 'Notes';

  @override
  String get tasksAddNotes => 'Ajouter des notes';

  @override
  String get tasksFocusTask => 'Tâche clé';

  @override
  String tasksFocusFull(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vous avez déjà $count tâches clés ce jour-là',
      one: 'Vous avez déjà 1 tâche clé ce jour-là',
    );
    return '$_temp0';
  }

  @override
  String tasksFocusSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'L’une des $count choses qui comptent le plus',
      one: 'La chose qui compte le plus',
    );
    return '$_temp0';
  }

  @override
  String get tasksWeeklyPriority => 'Priorité de la semaine';

  @override
  String get tasksNone => 'Aucune';

  @override
  String get tasksWhen => 'Quand';

  @override
  String get tasksDone => 'OK';

  @override
  String get tasksAdd => 'Ajouter';

  @override
  String get tasksToday => 'Aujourd’hui';

  @override
  String get tasksTomorrow => 'Demain';

  @override
  String get tasksPickDay => 'Choisir';

  @override
  String get tasksLater => 'Plus tard';

  @override
  String get routinesTitle => 'Routines';

  @override
  String routinesDoneCount(int done, int total) {
    return '$done sur $total';
  }

  @override
  String get routinesEmpty =>
      'Ce que vous faites encore et encore, comme publier une vidéo ou passer une heure sur votre site. Cochez-les chaque jour : elles ne s’accumulent jamais.';

  @override
  String get routinesNoneToday => 'Aucune routine aujourd’hui.';

  @override
  String get routinesAddRoutine => 'Ajouter une routine';

  @override
  String routinesWeekSemantics(int done, int due) {
    String _temp0 = intl.Intl.pluralLogic(
      due,
      locale: localeName,
      other: '$done jours sur $due cette semaine',
      one: '$done jour sur 1 cette semaine',
    );
    return '$_temp0';
  }

  @override
  String get routinesEditTitle => 'Modifier la routine';

  @override
  String get routinesNewTitle => 'Nouvelle routine';

  @override
  String get routinesSheetIntro =>
      'Quelque chose que vous faites régulièrement. Elle apparaît dans Aujourd’hui et n’est jamais reportée.';

  @override
  String get routinesTitleHint => 'ex. : Publier une vidéo promo';

  @override
  String get routinesHowOften => 'Fréquence';

  @override
  String get routinesEveryDay => 'Tous les jours';

  @override
  String get routinesWeekdays => 'En semaine';

  @override
  String get routinesPickDays => 'Choisir les jours';

  @override
  String get routinesPickOneDay => 'Choisissez au moins un jour.';

  @override
  String get routinesGoal => 'Objectif';

  @override
  String get routinesNone => 'Aucun';

  @override
  String get routinesDeleteTitle => 'Supprimer cette routine ?';

  @override
  String get routinesDeleteMessage =>
      'Son historique sera aussi supprimé. Vos revues de la semaine ne l’afficheront plus.';

  @override
  String get routinesDelete => 'Supprimer';

  @override
  String get routinesDone => 'OK';

  @override
  String get routinesAdd => 'Ajouter';

  @override
  String routinesReviewTally(int done, int due) {
    return '$done/$due';
  }

  @override
  String get proBenefitGoalsShort => 'Objectifs illimités';

  @override
  String get proBenefitGoals => 'Travaillez sur tous vos objectifs à la fois';

  @override
  String get proBenefitDaysShort => 'Jours illimités';

  @override
  String get proBenefitDays =>
      'Planifiez et faites le bilan chaque jour, sans limite';

  @override
  String get proBenefitRoutinesShort => 'Routines';

  @override
  String get proBenefitRoutines =>
      'Routines quotidiennes illimitées, suivies semaine après semaine';

  @override
  String get proBenefitInsightsShort => 'Analyses';

  @override
  String get proBenefitInsights =>
      'Voyez ce qui est sans cesse repoussé, semaine après semaine';

  @override
  String get proBenefitPromptsShort => 'Vos questions';

  @override
  String get proBenefitPrompts => 'Posez-vous vos propres questions de bilan';

  @override
  String get proBenefitAiShort => 'Résumés IA';

  @override
  String get proBenefitAi =>
      'Un résumé privé de votre semaine, sur votre téléphone';

  @override
  String get proUpsellTitle => 'Faites de chaque objectif un vrai progrès';

  @override
  String get proUpsellBody =>
      'Plus d’objectifs, des jours de planification illimités et des analyses tirées de vos bilans.';

  @override
  String get proSeePlans => 'Voir les offres Pro';

  @override
  String get proMemberUnlocked => 'Tout Pro est débloqué';

  @override
  String get proTestingTitle => 'Débloqué pour les tests';

  @override
  String get proTestingDetail =>
      'Toutes les fonctions Pro sont ouvertes dans cette version de débogage.';

  @override
  String get proBadgeTesting => 'Test';

  @override
  String get proBadgeActive => 'Actif';

  @override
  String get proBadgeTrial => 'Essai gratuit';

  @override
  String get proBadgeEnding => 'Se termine';

  @override
  String get proYearlyPlan => 'Abonnement annuel';

  @override
  String get proMonthlyPlan => 'Abonnement mensuel';

  @override
  String proTrialRenewsYearly(String date) {
    return 'Essai gratuit jusqu’au $date, puis renouvellement annuel';
  }

  @override
  String proTrialRenewsMonthly(String date) {
    return 'Essai gratuit jusqu’au $date, puis renouvellement mensuel';
  }

  @override
  String proTrialEnds(String date) {
    return 'L’essai gratuit se termine le $date';
  }

  @override
  String proRenews(String date) {
    return 'Renouvellement le $date';
  }

  @override
  String proEnds(String date) {
    return 'Se termine le $date';
  }

  @override
  String get weekThisWeek => 'Cette semaine';

  @override
  String get weekNextWeek => 'Semaine prochaine';

  @override
  String get weekTapToGoToThisWeek => 'Touchez pour revenir à cette semaine';

  @override
  String get weekUpcoming => 'À venir';

  @override
  String get weekReviewBanner => 'Revue et plan de la semaine · 15 min';

  @override
  String get weekIntentionLabel => 'Intention';

  @override
  String get weekIntentionHint => 'De quoi parle cette semaine ?';

  @override
  String get weekPrioritiesLabel => 'Priorités';

  @override
  String get weekAdd => 'Ajouter';

  @override
  String get weekNoPriorities =>
      'Aucune priorité pour l’instant. Choisissez 1 à 3 résultats qui feraient de cette semaine une réussite.';

  @override
  String get weekDaysLabel => 'Jours';

  @override
  String get weekJournalButton => 'Journal';

  @override
  String get weekReflectButton => 'Bilan';

  @override
  String get weekAddTask => 'Ajouter une tâche';

  @override
  String get weekReviewed => 'Semaine passée en revue';

  @override
  String get weekOpen => 'Ouvrir';

  @override
  String get weekReviewThisWeek => 'Faire la revue maintenant';

  @override
  String weekPriorityTasks(int done, int total) {
    return '$done/$total tâches';
  }

  @override
  String weekPriorityDoneDefinition(String definition) {
    return 'Fait : $definition';
  }

  @override
  String weekLaterHeader(int count) {
    return 'Plus tard · $count';
  }

  @override
  String get weekLaterEmpty =>
      'Les idées et les tâches sans date atterrissent ici.';

  @override
  String get weekPrioritySheetNewTitle => 'Nouvelle priorité de la semaine';

  @override
  String get weekPrioritySheetEditTitle => 'Modifier la priorité';

  @override
  String get weekPrioritySheetSubtitle =>
      'Un résultat que vous pouvez atteindre cette semaine.';

  @override
  String get weekPriorityForGoal => 'Pour l’objectif';

  @override
  String get weekPriorityNoGoal => 'Aucun objectif';

  @override
  String get weekPriorityTitleHint => 'ex. : Mettre en ligne la page d’accueil';

  @override
  String get weekPrioritySuggest => 'Suggérer des priorités';

  @override
  String get weekPriorityDoneLabel => 'Ce sera fait quand… (facultatif)';

  @override
  String get weekPriorityDoneHint =>
      'ex. : En ligne avec les tarifs et un formulaire d’inscription';

  @override
  String get weekPriorityDeleteTitle => 'Supprimer cette priorité ?';

  @override
  String get weekPriorityDeleteMessage =>
      'Les tâches qui y sont liées sont conservées.';

  @override
  String get weekDelete => 'Supprimer';

  @override
  String get weekSave => 'Enregistrer';

  @override
  String weekPriorityLimit(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'Tenez-vous-en à $max priorités par semaine. Moins, c’est mieux.',
      one: 'Tenez-vous-en à 1 priorité par semaine. Moins, c’est mieux.',
    );
    return '$_temp0';
  }

  @override
  String get reviewStepLookBack => 'Regard en arrière';

  @override
  String get reviewStepEntries => 'Vos entrées';

  @override
  String get reviewStepWrite => 'Écrire';

  @override
  String get reviewStepPlan => 'Planifier la suite';

  @override
  String reviewNextStep(String step) {
    return 'Suivant : $step';
  }

  @override
  String get reviewFinish => 'Terminer la revue';

  @override
  String get reviewDoneSnack =>
      'Semaine passée en revue. La suivante est planifiée.';

  @override
  String reviewWeekOfTitle(String week) {
    return 'Semaine du $week';
  }

  @override
  String reviewPlanTitle(String week) {
    return 'Planifier $week';
  }

  @override
  String get reviewDone => 'OK';

  @override
  String get reviewLookBackTitle => 'Comment s’est passée la semaine ?';

  @override
  String get reviewStatFocusDone => 'clés faites';

  @override
  String get reviewStatAllTasks => 'toutes tâches';

  @override
  String get reviewStatDaysReflected => 'jours de bilan';

  @override
  String get reviewNoPriorities =>
      'Aucune priorité n’a été fixée cette semaine.';

  @override
  String get reviewKeptPushed => 'Sans cesse repoussé';

  @override
  String get reviewKeptPushedHint =>
      'Ces tâches ont été reportées encore et encore. Trop grosses, floues ou pas importantes ?';

  @override
  String reviewKeptPushedPro(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count tâches ont été sans cesse repoussées. Voyez lesquelles avec les analyses Pro.',
      one:
          '1 tâche a été sans cesse repoussée. Voyez laquelle avec les analyses Pro.',
    );
    return '$_temp0';
  }

  @override
  String get reviewDropped => 'Abandonnées';

  @override
  String get reviewMoodAndDecisions => 'Humeur et décisions';

  @override
  String reviewMoodAverage(String value) {
    return 'Humeur $value sur 5';
  }

  @override
  String reviewSteadyDays(int steady, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'Calme $steady jours sur $total',
      one: 'Calme $steady jour sur 1',
    );
    return '$_temp0';
  }

  @override
  String reviewLowestMood(String day, String note) {
    return 'Le plus bas : $day — $note';
  }

  @override
  String reviewDecisionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count décisions',
      one: '1 décision',
    );
    return '$_temp0';
  }

  @override
  String reviewDecisionsLongTerm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pensées à long terme',
      one: '1 pensée à long terme',
    );
    return '$_temp0';
  }

  @override
  String reviewDecisionsRushed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count précipitées',
      one: '1 précipitée',
    );
    return '$_temp0';
  }

  @override
  String get reviewSegmentDone => 'Fait';

  @override
  String get reviewSegmentNotYet => 'Pas encore';

  @override
  String get reviewEntriesTitle => 'Ce que la semaine vous a appris';

  @override
  String get reviewSummaryHeader => 'Résumé (sur votre appareil)';

  @override
  String get reviewSummarize => 'Résumer ma semaine';

  @override
  String get reviewSummarizeRetry => 'Résumé impossible. Réessayer';

  @override
  String get reviewNoEntries =>
      'Aucune leçon, erreur ni amélioration cette semaine. C’est à ça que sert le bilan du soir. Même deux lignes par jour, ça compte.';

  @override
  String reviewSectionCount(String label, int count) {
    return '$label · $count';
  }

  @override
  String get reviewWriteTitle => 'Votre bilan de la semaine';

  @override
  String get reviewWritePrompt =>
      'Qu’est-ce qui vous a vraiment fait avancer ? Qu’est-ce qui vous a fait perdre du temps ? Qu’allez-vous arrêter, commencer ou continuer ?';

  @override
  String get reviewWriteHint => 'Cette semaine…';

  @override
  String get reviewPlanIntentionHint =>
      'Qu’est-ce qui ferait de cette semaine une réussite ?';

  @override
  String reviewPlanPrioritiesHeader(int count, int max) {
    return 'Priorités · $count/$max';
  }

  @override
  String get reviewPlanPrioritiesHint =>
      '1 à 3 résultats par objectif, atteignables cette semaine.';

  @override
  String reviewPriorityForGoal(String goal) {
    return 'Priorité pour « $goal »';
  }

  @override
  String get reviewAddPriority => 'Ajouter une priorité';

  @override
  String get reviewUnfinished => 'Inachevé la semaine dernière';

  @override
  String get reviewCarryOver => 'Reporter';

  @override
  String get reviewImprovementsNoted => 'Vos améliorations notées';

  @override
  String get reviewImprovementsHint =>
      'Mettez-en une en pratique cette semaine.';

  @override
  String reviewTaskForDay(String day) {
    return 'Tâche pour $day';
  }

  @override
  String get goalsTitle => 'Objectifs';

  @override
  String get goalsSubtitle => 'Peu d’objectifs, vraiment poursuivis.';

  @override
  String get goalsEmpty =>
      'Quel est votre objectif ?\nUne entreprise, une compétence, un changement de vie.';

  @override
  String get goalsAddGoal => 'Ajouter un objectif';

  @override
  String get goalsCompletedArchived => 'Atteints et archivés';

  @override
  String get goalsStatusCompleted => 'Atteint';

  @override
  String get goalsStatusArchived => 'Archivé';

  @override
  String goalsWeeksLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semaines restantes',
      one: '1 semaine restante',
    );
    return '$_temp0';
  }

  @override
  String get goalsTargetPassed => 'Échéance dépassée';

  @override
  String goalsFocusTasksDone(int percent) {
    return '$percent % des tâches clés faites';
  }

  @override
  String get goalsNoPriorityThisWeek =>
      'Aucune priorité pour cet objectif cette semaine.';

  @override
  String get goalsMenuEdit => 'Modifier';

  @override
  String get goalsMenuComplete => 'Marquer comme atteint';

  @override
  String get goalsMenuArchive => 'Archiver';

  @override
  String get goalsMenuReactivate => 'Réactiver';

  @override
  String get goalsMenuDelete => 'Supprimer';

  @override
  String get goalsDeleteTitle => 'Supprimer cet objectif ?';

  @override
  String get goalsDeleteMessage =>
      'Ses priorités et ses entrées de journal sont conservées, simplement plus liées à un objectif.';

  @override
  String goalsTargetWithWeeksLeft(String date, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'Échéance : $date · $weeks semaines restantes',
      one: 'Échéance : $date · 1 semaine restante',
    );
    return '$_temp0';
  }

  @override
  String get goalsWhyItMatters => 'Pourquoi c’est important';

  @override
  String get goalsSuccessLooksLike => 'À quoi ressemble la réussite';

  @override
  String get goalsMetricWeeksWorked => 'semaines de travail';

  @override
  String get goalsMetricWeeksWithWin => 'semaines réussies';

  @override
  String get goalsMetricFocusDone => 'clés faites';

  @override
  String goalsMetricPercent(int percent) {
    return '$percent %';
  }

  @override
  String goalsLessonsHeader(int count) {
    return 'Leçons · $count';
  }

  @override
  String get goalsLessonsSubtitle =>
      'Tout ce que vous avez appris, raté et amélioré sur cet objectif.';

  @override
  String get goalsFilterAll => 'Tout';

  @override
  String get goalsLessonsEmpty =>
      'Rien pour l’instant. Vos bilans du soir rempliront cette section.';

  @override
  String get goalsWeeklyPriorities => 'Priorités de la semaine';

  @override
  String get goalsNoWeeklyPriorities =>
      'Aucune priorité de la semaine pour l’instant.';

  @override
  String get goalsSheetNewTitle => 'Nouvel objectif';

  @override
  String get goalsSheetEditTitle => 'Modifier l’objectif';

  @override
  String get goalsFieldGoal => 'Objectif';

  @override
  String get goalsFieldGoalHint =>
      'ex. : Trouver mes 10 premiers clients payants';

  @override
  String get goalsFieldWhy => 'Pourquoi c’est important (facultatif)';

  @override
  String get goalsFieldSuccess => 'À quoi ressemble la réussite… (facultatif)';

  @override
  String get goalsFieldSuccessHint => 'Comment saurez-vous que vous y êtes ?';

  @override
  String get goalsTargetDate => 'Échéance';

  @override
  String goalsTargetDateSubtitle(String date, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$date · dans $weeks semaines',
      one: '$date · dans 1 semaine',
    );
    return '$_temp0';
  }

  @override
  String get goalsCreate => 'Créer l’objectif';

  @override
  String get goalsSave => 'Enregistrer';
}
