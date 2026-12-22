// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Finnish (`fi`).
class AppLocalizationsFi extends AppLocalizations {
  AppLocalizationsFi([String locale = 'fi']) : super(locale);

  @override
  String get appTitle => 'Kinwii';

  @override
  String get onboardingCategoryBusiness => 'Rakenna yritys';

  @override
  String get onboardingCategorySkill => 'Opi uusi taito';

  @override
  String get onboardingCategoryFitness => 'Kohota kuntoa';

  @override
  String get onboardingCategoryCareer => 'Kehitä uraani';

  @override
  String get onboardingCategoryMoney => 'Raha';

  @override
  String get onboardingCategoryOther => 'Jotain muuta';

  @override
  String get onboardingSuggestBusiness1 =>
      'Saan ensimmäiset 10 maksavaa asiakasta';

  @override
  String get onboardingSuggestBusiness2 => 'Julkaisen tuotteeni';

  @override
  String get onboardingSuggestBusiness3 => 'Nostan kuukausitulot 1 000 euroon';

  @override
  String get onboardingSuggestSkill1 => 'Opin puhumaan espanjaa';

  @override
  String get onboardingSuggestSkill2 => 'Julkaisen ensimmäisen sovellukseni';

  @override
  String get onboardingSuggestSkill3 =>
      'Opin soittamaan 10 kappaletta kitaralla';

  @override
  String get onboardingSuggestFitness1 => 'Juoksen 10 km';

  @override
  String get onboardingSuggestFitness2 => 'Treenaan 3 kertaa viikossa';

  @override
  String get onboardingSuggestFitness3 => 'Pudotan 5 kg terveellisesti';

  @override
  String get onboardingSuggestCareer1 => 'Saan ylennyksen';

  @override
  String get onboardingSuggestCareer2 => 'Löydän uuden työn, josta pidän';

  @override
  String get onboardingSuggestCareer3 => 'Vedän ensimmäisen ison projektini';

  @override
  String get onboardingSuggestMoney1 => 'Säästän kolmen kuukauden puskurin';

  @override
  String get onboardingSuggestMoney2 => 'Maksan luottokorttivelkani pois';

  @override
  String get onboardingSuggestMoney3 => 'Aloitan kuukausisijoittamisen';

  @override
  String get onboardingSuggestOther1 => 'Kirjoitan kirjan';

  @override
  String get onboardingSuggestOther2 => 'Kirjoitan joka päivä';

  @override
  String get onboardingSuggestOther3 => 'Saan tutkintoni valmiiksi';

  @override
  String get onboardingStruggleBusy => 'Teen paljon, mutta en pääse eteenpäin';

  @override
  String get onboardingStruggleBusyBenefit => 'Kolme fokustehtävää päivässä';

  @override
  String get onboardingStruggleBusyDetail =>
      'Jokainen liittyy viikon prioriteettiin, joten kiire muuttuu edistykseksi.';

  @override
  String get onboardingStruggleFading =>
      'Tavoitteeni hiipuvat parissa viikossa';

  @override
  String get onboardingStruggleFadingBenefit => 'Tavoitteesi joka viikossa';

  @override
  String get onboardingStruggleFadingDetail =>
      'Jokainen viikko alkaa tavoitteestasi ja sen syystä, joten se pysyy näkyvissä.';

  @override
  String get onboardingStruggleMidweek =>
      'Suunnitelmani hajoavat viikon puolivälissä';

  @override
  String get onboardingStruggleMidweekBenefit =>
      'Suunnitelmat joustavat, eivät hajoa';

  @override
  String get onboardingStruggleMidweekDetail =>
      'Kesken jääneet tehtävät siirtyvät eteenpäin, ja viikkokatsaus näyttää, mikä lipsuu yhä uudelleen.';

  @override
  String get onboardingStruggleMistakes => 'Teen samoja virheitä yhä uudelleen';

  @override
  String get onboardingStruggleMistakesBenefit => 'Virheistä tulee parannuksia';

  @override
  String get onboardingStruggleMistakesDetail =>
      'Viisi minuuttia joka ilta muuttaa sen, mikä meni pieleen, huomisen tehtäväksi.';

  @override
  String get onboardingStruggleJournal =>
      'Päiväkirjani on pelkkää tekstimassaa';

  @override
  String get onboardingStruggleJournalBenefit => 'Päiväkirja, josta on hyötyä';

  @override
  String get onboardingStruggleJournalDetail =>
      'Oivallukset, virheet ja parannukset lajiteltuina ja haettavina tavoitteittain.';

  @override
  String get onboardingStruggleOverwhelm =>
      'Liikaa tekemistä, en tiedä mistä aloittaa';

  @override
  String get onboardingStruggleOverwhelmBenefit =>
      'Tiedät aina seuraavan askeleen';

  @override
  String get onboardingStruggleOverwhelmDetail =>
      'Valitse päivän fokus viikon prioriteeteista sekunneissa.';

  @override
  String get onboardingWelcomeTitle => 'Työstätkö jotain vaikeaa?';

  @override
  String get onboardingWelcomeBody =>
      'Kinwii muuttaa ison tavoitteen siksi, mitä teet tänään, ja auttaa sinua kehittymään vähän joka ilta.';

  @override
  String get onboardingWelcomePrivacy =>
      'Yksityinen: kaikki pysyy puhelimessasi. Ei tiliä.';

  @override
  String get onboardingGetStarted => 'Aloita';

  @override
  String get onboardingRestoreBackup => 'Palauta varmuuskopiosta';

  @override
  String get onboardingCategoryTitle => 'Mitä kohti olet menossa?';

  @override
  String get onboardingCategorySubtitle =>
      'Valitse lähin. Voit muuttaa kaiken myöhemmin.';

  @override
  String get onboardingGoalTitle => 'Nimeä tavoitteesi';

  @override
  String get onboardingGoalSubtitle =>
      'Jotain, minkä haluat saada valmiiksi noin 12 viikossa.';

  @override
  String get onboardingGoalHint => 'Tavoitteeni on…';

  @override
  String onboardingGoalTarget(String date) {
    return 'Tavoitepäivä: $date';
  }

  @override
  String get onboardingChange => 'Muuta';

  @override
  String get onboardingContinue => 'Jatka';

  @override
  String get onboardingWhyTitle => 'Miksi tämä on sinulle tärkeää?';

  @override
  String get onboardingWhySubtitle =>
      'Vaikeina päivinä syysi pitää sinut liikkeellä. Näytämme sen tavoitteesi kohdalla.';

  @override
  String get onboardingWhyHint => 'Koska…';

  @override
  String get onboardingWhyOption1 => 'Haluan olla oma pomoni';

  @override
  String get onboardingWhyOption2 => 'Haluan näyttää, että pystyn siihen';

  @override
  String get onboardingWhyOption3 => 'Haluan enemmän vapautta';

  @override
  String get onboardingWhyOption4 => 'Haluan olla ylpeä itsestäni';

  @override
  String get onboardingSkip => 'Ohita';

  @override
  String get onboardingReflectTitle => 'Miten haluat pohtia päivääsi?';

  @override
  String get onboardingReflectSubtitle =>
      'Joka ilta noin 5 minuuttia. Voit vaihtaa tapaa milloin vain.';

  @override
  String get onboardingReflectPrompts => 'Vastaa muutamaan kysymykseen';

  @override
  String get onboardingReflectPromptsDetail =>
      'Millainen mielialani oli? Mitä opin? Mikä meni pieleen? Mitä teen toisin? Mitä päätin?';

  @override
  String get onboardingReflectFree => 'Kirjoita vapaasti';

  @override
  String get onboardingReflectFreeDetail =>
      'Tyhjä sivu, kuin päiväkirja. Kinwii poimii siitä oivalluksesi, virheesi ja parannuksesi.';

  @override
  String get onboardingFirstWeekTitle => 'Ensimmäinen viikkosi';

  @override
  String onboardingFirstWeekSubtitle(String goal) {
    return 'Tavoitteelle ”$goal”. Muokkaa mitä vain.';
  }

  @override
  String onboardingThisWeeksPriorities(String week) {
    return 'TÄMÄN VIIKON PRIORITEETIT · $week';
  }

  @override
  String get onboardingAddPriority => 'Lisää prioriteetti';

  @override
  String get onboardingTodaysFirstFocus => 'TÄMÄN PÄIVÄN ENSIMMÄINEN FOKUS';

  @override
  String get onboardingFirstTaskHint =>
      'Pienin seuraava askel, jonka voit ottaa tänään';

  @override
  String get onboardingCommitWeek => 'Sitoudun tähän viikkoon';

  @override
  String get onboardingAddOnePriority =>
      'Lisää tälle viikolle vähintään yksi prioriteetti.';

  @override
  String get onboardingStrugglesTitle => 'Mikä on ollut esteenä?';

  @override
  String get onboardingStrugglesSubtitle =>
      'Valitse kaikki, jotka kuulostavat sinulta.';

  @override
  String get onboardingMirrorNone =>
      'Vaikeat tavoitteet eivät kaadu yrityksen puutteeseen.';

  @override
  String get onboardingMirrorMany => 'Et ole laiska. Sinulta puuttuu sykli.';

  @override
  String get onboardingMirrorOne => 'Se ei ole tahdonvoiman ongelma.';

  @override
  String get onboardingMirrorBody =>
      'Isot tavoitteet katoavat ”joskus” ja tämän päivän väliin. Ja jokaisen päivän opit häviävät, ellet kirjoita niitä ylös sinne, missä käytät niitä.';

  @override
  String get onboardingMirrorLoop =>
      'Kinwii pyörittää tätä sykliä kanssasi: suunnittele viikko, keskity joka päivä, pohdi joka ilta ja vie oppimasi huomiseen.';

  @override
  String get onboardingBuildPlan => 'Tee suunnitelmani';

  @override
  String get onboardingLoopPlan => 'Suunnittele';

  @override
  String get onboardingLoopDo => 'Tee';

  @override
  String get onboardingLoopReflect => 'Pohdi';

  @override
  String get onboardingLoopImprove => 'Kehity';

  @override
  String onboardingPlanGoalLabel(String date) {
    return 'TAVOITE · $date MENNESSÄ';
  }

  @override
  String onboardingPlanBecause(String why) {
    return 'Koska $why';
  }

  @override
  String get onboardingPlanThisWeek => 'TÄLLÄ VIIKOLLA';

  @override
  String get onboardingPlanTodaysFocus => 'TÄMÄN PÄIVÄN FOKUS';

  @override
  String get onboardingPlanTonight => 'TÄNÄ ILTANA';

  @override
  String get onboardingPlanReflectTitle => '5 minuuttia pohdintaan';

  @override
  String get onboardingPlanReflectDetail =>
      'Mitä opit, mikä meni pieleen, mitä teet toisin';

  @override
  String get onboardingPlanReady => 'Suunnitelmasi on valmis';

  @override
  String get onboardingPlanReadySubtitle =>
      'Tavoitteestasi siihen, mitä teet tänään, yhdellä linjalla.';

  @override
  String get onboardingBenefitsTitleDefault => 'Mikä muuttuu tästä päivästä';

  @override
  String get onboardingBenefitsTitle => 'Mikä muuttuu sinulle';

  @override
  String get onboardingBenefitsSubtitle =>
      'Kerroit, mikä on esteenä. Näin Kinwii auttaa siinä.';

  @override
  String get onboardingBenefitsPrivacy => 'Kaikki pysyy puhelimessasi.';

  @override
  String get onboardingRemindersTitle => 'Milloin saamme muistuttaa sinua?';

  @override
  String get onboardingRemindersSubtitle =>
      'Lyhyt muistutus suunnitella ja toinen pohtia. Siinä koko tapa.';

  @override
  String get onboardingReminderPlan => 'Suunnittele päiväsi';

  @override
  String get onboardingReminderPlanDetail => 'Valitse päivän fokus';

  @override
  String get onboardingReminderReflect => 'Pohdi';

  @override
  String get onboardingReminderReflectDetail =>
      'Oivallukset, virheet, parannukset';

  @override
  String get onboardingRemindersWeekly =>
      'Lisäksi viikkokatsauksen muistutus sunnuntai-iltana.';

  @override
  String get onboardingTurnOnReminders => 'Ota muistutukset käyttöön';

  @override
  String get onboardingNotNow => 'Ei nyt';

  @override
  String get settingsTitle => 'Asetukset';

  @override
  String get settingsNotificationsDenied =>
      'Kinwiin ilmoitukset ovat pois päältä. Ota ne käyttöön Asetuksissa.';

  @override
  String get settingsReminders => 'Muistutukset';

  @override
  String get settingsNotificationsOff =>
      'Kinwiin ilmoitukset ovat pois päältä.';

  @override
  String get settingsOpenSettings => 'Avaa Asetukset';

  @override
  String get settingsRemindersFooter =>
      'Lyhyt muistutus suunnitella päiväsi, toinen pohtia ja yksi viikkokatsausta varten.';

  @override
  String get settingsReminderPlan => 'Suunnittele päiväsi';

  @override
  String get settingsReminderEvening => 'Illan pohdinta';

  @override
  String get settingsReminderWeekly => 'Viikkokatsaus';

  @override
  String get settingsReminderWeeklyDay => 'Sunnuntaisin';

  @override
  String get settingsReflection => 'Pohdinta';

  @override
  String get settingsReflectionFooter =>
      'Merkitse mielialasi ja vastaa joka ilta neljään kysymykseen, tai kirjoita vapaasti ja anna Kinwiin poimia oivalluksesi, virheesi, parannuksesi ja päätöksesi.';

  @override
  String get settingsReflectionStyle => 'Pohdintatapa';

  @override
  String get settingsReflectionStylePrompts => 'Kysymykset';

  @override
  String get settingsReflectionStyleFree => 'Vapaa teksti';

  @override
  String get settingsReflectionPrompts => 'Pohdintakysymykset';

  @override
  String get settingsPrivacy => 'Yksityisyys';

  @override
  String get settingsPrivacyLockOn =>
      'Kinwii pyytää avattaessa Face ID:tä tai pääsykoodia.';

  @override
  String get settingsPrivacyLockOnAndroid =>
      'Kinwiin avaaminen vaatii sormenjäljen, kasvot tai näytön lukituksen.';

  @override
  String get settingsPrivacyLockUnavailable =>
      'Aseta puhelimeen pääsykoodi, niin voit lukita Kinwiin.';

  @override
  String get settingsPrivacyAi =>
      'Tekoäly toimii tässä puhelimessa, eikä mitään kirjoittamaasi lähetetä minnekään.';

  @override
  String get settingsPrivacyUsage =>
      'Käyttötiedot kertovat, mitä näkymiä käytetään, eivät koskaan sitä, mitä kirjoitat.';

  @override
  String get settingsLockFaceId => 'Lukitse Face ID:llä';

  @override
  String get settingsLockAndroid => 'Lukitse Kinwii';

  @override
  String get settingsOnDeviceAi => 'Laitteen tekoäly';

  @override
  String get settingsAiUnavailable => 'Ei saatavilla tässä puhelimessa';

  @override
  String get settingsShareUsage => 'Jaa käyttötiedot';

  @override
  String get settingsYourData => 'Tietosi';

  @override
  String get settingsDataFooter =>
      'Kaikki pysyy tässä puhelimessa ja sisältyy laitteesi iCloud- tai Google-varmuuskopioon. Voit viedä kopion milloin vain.';

  @override
  String get settingsExport => 'Vie tietoni';

  @override
  String get settingsImport => 'Tuo varmuuskopiosta';

  @override
  String get settingsSupport => 'Tuki';

  @override
  String get settingsSendFeedback => 'Lähetä palautetta';

  @override
  String get settingsRate => 'Arvioi Kinwii';

  @override
  String get settingsShare => 'Jaa Kinwii';

  @override
  String get settingsShareText =>
      'Kinwii: suunnittele viikkosi, keskity päivääsi, opi jokaisesta päivästä.';

  @override
  String get settingsAbout => 'Tietoja';

  @override
  String get settingsTerms => 'Käyttöehdot';

  @override
  String get settingsPrivacyPolicy => 'Tietosuojakäytäntö';

  @override
  String get settingsFooterTagline =>
      'Päiväkirjasi pysyy tässä puhelimessa. Ei tiliä, ei mainoksia.';

  @override
  String get settingsRestorePurchases => 'Palauta ostot';

  @override
  String get settingsRedeemCode => 'Lunasta koodi';

  @override
  String settingsFreeDaysUsed(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other:
          'Kaikki $total ilmaista suunnittelupäivää käytetty · 1 tavoite ilmaisversiossa',
      one: 'Ilmainen suunnittelupäivä käytetty · 1 tavoite ilmaisversiossa',
    );
    return '$_temp0';
  }

  @override
  String settingsFreeDaysLeft(int left, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other:
          '$left/$total ilmaista suunnittelupäivää jäljellä · 1 tavoite ilmaisversiossa',
      one:
          '1/$total ilmainen suunnittelupäivä jäljellä · 1 tavoite ilmaisversiossa',
    );
    return '$_temp0';
  }

  @override
  String get settingsTesting => 'Testaus';

  @override
  String get settingsTestingFooter =>
      'Vain testiversioissa. Avaa kaikki Pro-ominaisuudet ilman ostoa.';

  @override
  String get settingsTestingUnlock => 'Avaa Pro';

  @override
  String get settingsProRestored => 'Kinwii Pro on palautettu.';

  @override
  String get settingsProNotFound =>
      'Tälle tilille ei löytynyt Kinwii Pro -ostoa.';

  @override
  String get settingsRestoreFailed =>
      'Ostojen palautus ei onnistunut. Yritä myöhemmin uudelleen.';

  @override
  String get settingsStylePromptsTitle => 'Vastaa kysymyksiin';

  @override
  String get settingsStylePromptsDetail =>
      'Neljä kysymystä: mitä opit, mikä meni pieleen, mitä teet toisin ja mitä päätit.';

  @override
  String get settingsStyleFreeTitle => 'Kirjoita vapaasti';

  @override
  String get settingsStyleFreeDetail =>
      'Tyhjä sivu. Kinwii poimii siitä oivallukset, virheet ja parannukset.';

  @override
  String settingsNoMailApp(String email) {
    return 'Sähköpostisovellusta ei löytynyt. Kirjoita osoitteeseen $email mistä tahansa sähköpostisovelluksesta.';
  }

  @override
  String get settingsBackupSubject => 'Kinwii-varmuuskopio';

  @override
  String settingsExportFailed(String error) {
    return 'Vienti epäonnistui: $error';
  }

  @override
  String get settingsPromptsIntro =>
      'Neljä kysymystä, joihin vastaat joka ilta: oivallus, virhe, parannus ja päätös.';

  @override
  String get settingsReset => 'Palauta';

  @override
  String get settingsSave => 'Tallenna';

  @override
  String get settingsImportTitle => 'Tuodaanko varmuuskopio?';

  @override
  String get settingsImportMessage =>
      'Tämä korvaa kaiken Kinwiissä nyt olevan varmuuskopion sisällöllä.';

  @override
  String get settingsImportAction => 'Valitse tiedosto';

  @override
  String get settingsImported => 'Varmuuskopio tuotu.';

  @override
  String settingsImportFailed(String error) {
    return 'Tuonti epäonnistui: $error';
  }

  @override
  String get lockTitle => 'Päiväkirjasi on lukittu';

  @override
  String get lockUnlock => 'Avaa';

  @override
  String get shellTabToday => 'Tänään';

  @override
  String get shellTabWeek => 'Viikko';

  @override
  String get shellTabGoals => 'Tavoitteet';

  @override
  String get shellTabJournal => 'Päiväkirja';

  @override
  String get reflectStepCloseDay => 'Päätä päivä';

  @override
  String get reflectStepWrite => 'Kirjoita';

  @override
  String get reflectStepTomorrow => 'Huominen';

  @override
  String get reflectTitleToday => 'Pohdi päivääsi';

  @override
  String get reflectNext => 'Seuraava';

  @override
  String get reflectFinish => 'Päätä pohdinta';

  @override
  String get reflectSavedSnack => 'Tallennettu. Huominen on valmis.';

  @override
  String get reflectModeFreeWrite => 'Vapaa teksti';

  @override
  String get reflectModePrompts => 'Kysymykset';

  @override
  String get reflectNoTasks => 'Ei tehtäviä tänään.';

  @override
  String reflectDoneOfTotal(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done/$total tehty',
      one: '$done/1 tehty',
    );
    return '$_temp0';
  }

  @override
  String reflectFocusDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fokusta',
      one: '1 fokus',
    );
    return '$_temp0';
  }

  @override
  String get reflectAllClosed => 'Kaikki on hoidettu. Hienoa.';

  @override
  String get reflectOpenTasksHelp =>
      'Päätä, mitä jäljelle jääneille tapahtuu. Siirtäminen on ihan ok. Jos siirrät samaa asiaa joka päivä, se kertoo jotain.';

  @override
  String reflectCarriedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'siirretty $count×',
      one: 'siirretty 1×',
    );
    return '$_temp0';
  }

  @override
  String get reflectTaskDone => 'Tehty';

  @override
  String get reflectTaskTomorrow => 'Huomenna';

  @override
  String get reflectTaskDrop => 'Luovu';

  @override
  String get reflectDropTitle => 'Luovutko tästä tehtävästä?';

  @override
  String get reflectDropHint => 'Miksi? (valinnainen)';

  @override
  String get reflectDoneToday => 'Tehty tänään';

  @override
  String get reflectHintLearning => 'Kirjoita niin paljon kuin haluat…';

  @override
  String get reflectHintMistake => 'Ole rehellinen, älä ankara…';

  @override
  String get reflectHintImprovement => 'Ensi kerralla aion…';

  @override
  String get reflectHintDecision =>
      'Ohita, jos todellista päätöstä ei tänään ollut…';

  @override
  String get reflectSaveAndAddAnother => 'Tallenna ja lisää uusi';

  @override
  String get reflectNotesToday => 'Tänään kirjatut muistiinpanot';

  @override
  String get reflectFreeWriteTitle => 'Kirjoita vapaasti päivästäsi.';

  @override
  String get reflectFreeWriteSubtitle =>
      'Mitä tapahtui, mitä opit, mikä meni pieleen, mitä muuttaisit.';

  @override
  String get reflectFreeWriteHint => 'Tänään…';

  @override
  String get reflectSortButton => 'Poimi oivallukset, virheet ja parannukset';

  @override
  String get reflectSortNothing =>
      'Mitään selvää ei löytynyt poimittavaksi. Voit lisätä kohtia käsin alla.';

  @override
  String get reflectSuggestedOnDevice => 'Ehdotettu laitteellasi';

  @override
  String get reflectSuggestedFromWords => 'Ehdotettu sanojesi perusteella';

  @override
  String get reflectSuggestionsHelp =>
      'Vaihda tyyppiä napauttamalla sitä. Poista rasti kaikesta, mikä ei osu.';

  @override
  String get reflectDiscard => 'Hylkää';

  @override
  String reflectSaveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tallenna $count',
      one: 'Tallenna 1',
    );
    return '$_temp0';
  }

  @override
  String get reflectSavedFromToday => 'Tallennettu tänään';

  @override
  String get reflectAdd => 'Lisää';

  @override
  String get reflectNothingYet => 'Ei vielä mitään.';

  @override
  String get reflectSetUpTomorrowTitle => 'Valmistele huominen';

  @override
  String reflectSetUpDay(String day) {
    return 'Valmistele päivä $day';
  }

  @override
  String get reflectTomorrowHelp =>
      'Muuta se, mitä teet toisin, joksikin, minkä oikeasti teet.';

  @override
  String get reflectYourImprovements => 'Parannuksesi';

  @override
  String get reflectMakeTask => 'Tehtäväksi';

  @override
  String get reflectTaskForTomorrow => 'Tehtävä huomiselle';

  @override
  String reflectTaskForDay(String day) {
    return 'Tehtävä päivälle $day';
  }

  @override
  String get reflectAddTask => 'Lisää tehtävä';

  @override
  String get reflectNothingPlanned => 'Ei vielä suunniteltua.';

  @override
  String get reflectMoodQuestion => 'Millainen mielialasi oli tänään?';

  @override
  String get reflectMoodLow => 'Huono';

  @override
  String get reflectMoodDown => 'Vaisu';

  @override
  String get reflectMoodOkay => 'Ok';

  @override
  String get reflectMoodGood => 'Hyvä';

  @override
  String get reflectMoodGreat => 'Mahtava';

  @override
  String reflectMoodSemantics(String mood) {
    return 'Mieliala: $mood';
  }

  @override
  String get reflectSteadyQuestion => 'Pysyinkö rauhallisena paineen alla?';

  @override
  String get reflectSteadyYes => 'Kyllä';

  @override
  String get reflectSteadyMostly => 'Enimmäkseen';

  @override
  String get reflectSteadyNo => 'En';

  @override
  String get reflectMoodNoteHint => 'Mikä vaikutti mielialaasi? (valinnainen)';

  @override
  String get journalHintLearning => 'Mitä opit tai oivalsit?';

  @override
  String get journalHintMistake =>
      'Mikä meni pieleen? Ole rehellinen, älä ankara.';

  @override
  String get journalHintImprovement => 'Mitä teet toisin?';

  @override
  String get journalHintNote => 'Jotain muistamisen arvoista';

  @override
  String get journalHintDecision => 'Mitä päätit ja miksi?';

  @override
  String get journalDelete => 'Poista';

  @override
  String get journalSave => 'Tallenna';

  @override
  String get journalMetaLongTerm => 'pitkäjänteinen';

  @override
  String get journalMetaRushed => 'hätäinen';

  @override
  String get journalMetaTurnedIntoTask => 'muutettu tehtäväksi';

  @override
  String get journalThoughtItThrough => 'Mietin asiaa:';

  @override
  String get journalLongTerm => 'Pitkäjänteisesti';

  @override
  String get journalRushed => 'Hätäisesti';

  @override
  String get journalReflect => 'Pohdi';

  @override
  String get journalEditReflection => 'Muokkaa';

  @override
  String journalTasksDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tehtävät · $count tehty',
      one: 'Tehtävät · 1 tehty',
    );
    return '$_temp0';
  }

  @override
  String journalTaskDropped(String title, String reason) {
    return '$title — luovuttu: $reason';
  }

  @override
  String get journalMood => 'Mieliala';

  @override
  String get journalSteadyYes => 'rauhallinen';

  @override
  String get journalSteadyMostly => 'enimmäkseen rauhallinen';

  @override
  String get journalSteadyNo => 'ei rauhallinen';

  @override
  String get journalSectionJournal => 'Päiväkirja';

  @override
  String get journalAddEntry => 'Lisää merkintä';

  @override
  String get journalTitle => 'Päiväkirja';

  @override
  String get journalSearchHint => 'Hae kaikesta kirjoittamastasi';

  @override
  String get journalWeeklyReviews => 'Viikkokatsaukset';

  @override
  String get journalNothingMatches => 'Ei osumia.';

  @override
  String get journalEmpty =>
      'Pohdintasi tallentuvat tänne.\nKirjoita ensimmäinen tänä iltana.';

  @override
  String journalMoreEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ $count lisää',
      one: '+ 1 lisää',
    );
    return '$_temp0';
  }

  @override
  String get journalWeeklyEmpty => 'Viikkokatsauksesi tallentuvat tänne.';

  @override
  String journalWeekOf(String date) {
    return 'Viikko $date';
  }

  @override
  String journalQuoted(String text) {
    return '”$text”';
  }

  @override
  String get aiPriorityBusiness1 => 'Juttele 5 mahdollisen asiakkaan kanssa';

  @override
  String get aiPriorityBusiness2 => 'Julkaise yksi pieni osa tuotteesta';

  @override
  String get aiPriorityBusiness3 => 'Luo yksi tapa tavoittaa uusia ihmisiä';

  @override
  String get aiPrioritySkill1 => 'Harjoittele 4 keskittynyttä kertaa';

  @override
  String get aiPrioritySkill2 => 'Käy läpi yksi oppitunti, luku tai moduuli';

  @override
  String get aiPrioritySkill3 => 'Tee taidolla yksi pieni juttu';

  @override
  String get aiPriorityFitness1 => 'Tee 3 treeniä';

  @override
  String get aiPriorityFitness2 => 'Nuku yli 7 tuntia viitenä yönä';

  @override
  String get aiPriorityFitness3 =>
      'Suunnittele ja valmista terveellisiä aterioita';

  @override
  String get aiPriorityCareer1 => 'Saa valmiiksi yksi näkyvä työ';

  @override
  String get aiPriorityCareer2 => 'Käy yksi urakeskustelu';

  @override
  String get aiPriorityCareer3 => 'Opi yksi asia, joka vie sinua eteenpäin';

  @override
  String get aiPriorityMoney1 => 'Käy läpi kaikki viime viikon menot';

  @override
  String get aiPriorityMoney2 => 'Siirrä rahaa säästöön tai velanmaksuun';

  @override
  String get aiPriorityMoney3 => 'Karsi tai neuvottele uudelleen yksi kulu';

  @override
  String aiPriorityAny1(String goal) {
    return 'Ota ensimmäinen konkreettinen askel: ”$goal”';
  }

  @override
  String get aiPriorityAny2 => 'Varaa sille 3 keskittynyttä työjaksoa';

  @override
  String get aiPriorityAny3 => 'Poista yksi asia, joka on tiellä';

  @override
  String get aiKeywordsLearning =>
      'opin|oppinut|opittu|opetus|tajusin|tajunnut|huomasin|huomannut|ymmärsin|ymmärtänyt|oivalsin|oivallu|selvisi|paljastui|havaitsin';

  @override
  String get aiKeywordsMistake =>
      'virhe|väärin|pieleen|epäonnistu|moka|mokasin|olisi pitänyt|ei olisi pitänyt|unohdin|unohtui|hukkasin|tuhlasin|lykkäsin|vitkastel|en ehtinyt|liian myöhään|häiriinty';

  @override
  String get aiKeywordsImprovement =>
      'ensi kerralla|huomenna|aion|tästä lähtien|jatkossa|minun pitää|minun täytyy|pitäisi|yritän|aloitan|suunnittelen|teen sen';

  @override
  String get aiKeywordsDecision =>
      'päätin|päätös|päätöksen|päättänyt|päädyin|valitsin|valinnut|sitouduin|sitoutunut|ratkaisin';

  @override
  String get aiTaskPrefixes =>
      'ensi kerralla|huomenna|jatkossa|tästä lähtien|aion|minun pitää|minun täytyy|minun pitäisi|yritän';

  @override
  String get notifyMorningTitle => 'Suunnittele päiväsi';

  @override
  String get notifyMorningBody =>
      'Valitse päivän fokus. Kaksi minuuttia riittää.';

  @override
  String get notifyEveningTitle => 'Pohdinnan aika';

  @override
  String get notifyEveningBody => 'Mitä opit tänään? Mitä teet toisin?';

  @override
  String get notifyWeeklyTitle => 'Viikkokatsaus';

  @override
  String get notifyWeeklyBody =>
      'Katso viikkoasi taaksepäin ja suunnittele seuraava.';

  @override
  String get notifyChannelName => 'Kinwii-muistutukset';

  @override
  String get notifyChannelDescription =>
      'Muistutukset suunnitteluun, pohdintaan ja viikkokatsaukseen';

  @override
  String get entryKindLearning => 'Oivallus';

  @override
  String get entryKindLearnings => 'Oivallukset';

  @override
  String get entryKindMistake => 'Virhe';

  @override
  String get entryKindMistakes => 'Virheet';

  @override
  String get entryKindImprovement => 'Parannus';

  @override
  String get entryKindImprovements => 'Parannukset';

  @override
  String get entryKindNote => 'Muistiinpano';

  @override
  String get entryKindNotes => 'Muistiinpanot';

  @override
  String get entryKindDecision => 'Päätös';

  @override
  String get entryKindDecisions => 'Päätökset';

  @override
  String get commonCancel => 'Kumoa';

  @override
  String get commonSave => 'Tallenna';

  @override
  String get commonDelete => 'Poista';

  @override
  String get routineEveryDay => 'Joka päivä';

  @override
  String get routineWeekdays => 'Arkipäivisin';

  @override
  String get routineWeekends => 'Viikonloppuisin';

  @override
  String get listSeparator => ', ';

  @override
  String get lockReason => 'Avaa Kinwii-päiväkirjasi';

  @override
  String get backupNotKinwii => 'Tämä tiedosto ei ole Kinwii-varmuuskopio.';

  @override
  String get promptDefaultLearned => 'Mitä opin tänään?';

  @override
  String get promptDefaultMistake =>
      'Mikä meni pieleen tai minkä virheen tein?';

  @override
  String get promptDefaultDifferently => 'Mitä teen toisin?';

  @override
  String get promptDefaultDecided =>
      'Mitä päätin tänään? Ajattelinko pitkällä tähtäimellä?';

  @override
  String get todaySectionPlan => 'Suunnitelma';

  @override
  String get todayIntentionHint => 'Päivän aikomus (valinnainen)';

  @override
  String get todayFocusTitle => 'Fokus';

  @override
  String todayFocusCount(int count, int max) {
    return '$count/$max';
  }

  @override
  String todayFocusEmpty(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other:
          'Valitse enintään $max asiaa, jotka vievät tavoitteitasi eteenpäin tänään.',
      one: 'Valitse yksi asia, joka vie tavoitteitasi eteenpäin tänään.',
    );
    return '$_temp0';
  }

  @override
  String get todayAddFocusTask => 'Lisää fokustehtävä';

  @override
  String get todayOtherTasks => 'Muut tehtävät';

  @override
  String get todayAddTask => 'Lisää tehtävä';

  @override
  String get todaySectionCapture => 'Kirjaa';

  @override
  String todayCaptureCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tänään',
    );
    return '$_temp0';
  }

  @override
  String get todayCaptureHint =>
      'Kirjaa se ylös heti, kun se tapahtuu. Se odottaa sinua illan pohdinnassa.';

  @override
  String get todaySectionReflect => 'Pohdi';

  @override
  String get todayDaysReflectedTooltip => 'Pohditut päivät tällä viikolla';

  @override
  String todayReflectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pohdittu',
      one: '1 pohdittu',
    );
    return '$_temp0';
  }

  @override
  String get todaySetPriorities =>
      'Aseta tämän viikon prioriteetit, niin päivän fokuksella on suunta.';

  @override
  String get todayThisWeek => 'Tällä viikolla:';

  @override
  String todayOverdueTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tehtävää jäi aiemmin kesken',
      one: '1 tehtävä jäi aiemmin kesken',
    );
    return '$_temp0';
  }

  @override
  String get todayOverdueHint => 'Päätä, mitä kullekin tapahtuu.';

  @override
  String todayOverdueDayCarried(String day, int count) {
    return '$day · siirretty $count×';
  }

  @override
  String get todayOverdueToday => 'Tänään';

  @override
  String get todayOverdueLater => 'Myöhemmin';

  @override
  String get todayOverdueDrop => 'Luovu';

  @override
  String todayDropTitle(String title) {
    return 'Luovutko tehtävästä ”$title”?';
  }

  @override
  String get todayDropHint => 'Miksi? (valinnainen)';

  @override
  String get todayReflected => 'Pohdittu';

  @override
  String todayReflectedLearnings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count oivallusta',
      one: '1 oivallus',
    );
    return '$_temp0';
  }

  @override
  String todayReflectedMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count virhettä',
      one: '1 virhe',
    );
    return '$_temp0';
  }

  @override
  String todayReflectedImprovements(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parannusta',
      one: '1 parannus',
    );
    return '$_temp0';
  }

  @override
  String todayReflectedDecisions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count päätöstä',
      one: '1 päätös',
    );
    return '$_temp0';
  }

  @override
  String get todayEdit => 'Muokkaa';

  @override
  String get todayReflectTitle => 'Pohdi päivääsi';

  @override
  String get todayReflectSubtitle =>
      'Oivallukset, virheet, mitä teet toisin · 5 min';

  @override
  String todayFreeDaysUsed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Olet käyttänyt $count ilmaista suunnittelupäivääsi.',
      one: 'Olet käyttänyt ilmaisen suunnittelupäiväsi.',
    );
    return '$_temp0';
  }

  @override
  String todayFreeDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ilmaista suunnittelupäivää jäljellä.',
      one: '1 ilmainen suunnittelupäivä jäljellä.',
    );
    return '$_temp0';
  }

  @override
  String get todaySeePro => 'Katso Pro';

  @override
  String tasksCarried(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'siirretty $count×',
    );
    return '$_temp0';
  }

  @override
  String tasksDroppedReason(String reason) {
    return 'Luovuttu: $reason';
  }

  @override
  String get tasksMenuTomorrow => 'Siirrä huomiseen';

  @override
  String get tasksMenuPickDay => 'Siirrä päivälle…';

  @override
  String get tasksMenuLater => 'Myöhemmin (ei päivää)';

  @override
  String get tasksMenuDrop => 'Luovu…';

  @override
  String get tasksDelete => 'Poista';

  @override
  String get tasksDropTitle => 'Luovutko tästä tehtävästä?';

  @override
  String get tasksDropHint => 'Miksi? (valinnainen, auttaa viikkokatsauksessa)';

  @override
  String get tasksDropAction => 'Luovu';

  @override
  String get tasksEditTitle => 'Muokkaa tehtävää';

  @override
  String get tasksNewTitle => 'Uusi tehtävä';

  @override
  String get tasksTitleHint => 'Mitä pitää tehdä?';

  @override
  String get tasksNotesHint => 'Muistiinpanot';

  @override
  String get tasksAddNotes => 'Lisää muistiinpanoja';

  @override
  String get tasksFocusTask => 'Fokustehtävä';

  @override
  String tasksFocusFull(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sinulla on jo $count fokustehtävää tälle päivälle',
      one: 'Sinulla on jo 1 fokustehtävä tälle päivälle',
    );
    return '$_temp0';
  }

  @override
  String tasksFocusSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Yksi niistä $count asiasta, joilla on eniten väliä',
      one: 'Se yksi asia, jolla on eniten väliä',
    );
    return '$_temp0';
  }

  @override
  String get tasksWeeklyPriority => 'Viikon prioriteetti';

  @override
  String get tasksNone => 'Ei mitään';

  @override
  String get tasksWhen => 'Milloin';

  @override
  String get tasksDone => 'Valmis';

  @override
  String get tasksAdd => 'Lisää';

  @override
  String get tasksToday => 'Tänään';

  @override
  String get tasksTomorrow => 'Huomenna';

  @override
  String get tasksPickDay => 'Valitse päivä';

  @override
  String get tasksLater => 'Myöhemmin';

  @override
  String get routinesTitle => 'Rutiinit';

  @override
  String routinesDoneCount(int done, int total) {
    return '$done/$total';
  }

  @override
  String get routinesEmpty =>
      'Asioita, joita teet yhä uudelleen, kuten videon julkaisu tai tunti hakukoneoptimointia. Merkitse ne tehdyiksi joka päivä; ne eivät koskaan kasaannu.';

  @override
  String get routinesNoneToday => 'Ei rutiineja tänään.';

  @override
  String get routinesAddRoutine => 'Lisää rutiini';

  @override
  String routinesWeekSemantics(int done, int due) {
    String _temp0 = intl.Intl.pluralLogic(
      due,
      locale: localeName,
      other: '$done/$due päivää tällä viikolla',
      one: '$done/1 päivä tällä viikolla',
    );
    return '$_temp0';
  }

  @override
  String get routinesEditTitle => 'Muokkaa rutiinia';

  @override
  String get routinesNewTitle => 'Uusi rutiini';

  @override
  String get routinesSheetIntro =>
      'Jotain, mitä teet yhä uudelleen. Näkyy Tänään-välilehdellä eikä koskaan siirry seuraavaan päivään.';

  @override
  String get routinesTitleHint => 'esim. Julkaise mainosvideo';

  @override
  String get routinesHowOften => 'Kuinka usein';

  @override
  String get routinesEveryDay => 'Joka päivä';

  @override
  String get routinesWeekdays => 'Arkipäivisin';

  @override
  String get routinesPickDays => 'Valitse päivät';

  @override
  String get routinesPickOneDay => 'Valitse vähintään yksi päivä.';

  @override
  String get routinesGoal => 'Tavoite';

  @override
  String get routinesNone => 'Ei mitään';

  @override
  String get routinesDeleteTitle => 'Poistetaanko tämä rutiini?';

  @override
  String get routinesDeleteMessage =>
      'Myös sen historia poistuu. Viikkokatsauksesi eivät enää näytä sitä.';

  @override
  String get routinesDelete => 'Poista';

  @override
  String get routinesDone => 'Valmis';

  @override
  String get routinesAdd => 'Lisää';

  @override
  String routinesReviewTally(int done, int due) {
    return '$done/$due';
  }

  @override
  String get proBenefitGoalsShort => 'Rajattomasti tavoitteita';

  @override
  String get proBenefitGoals => 'Työstä kaikkia tavoitteitasi kerralla';

  @override
  String get proBenefitDaysShort => 'Rajattomasti päiviä';

  @override
  String get proBenefitDays => 'Suunnittele ja pohdi joka päivä ilman rajoja';

  @override
  String get proBenefitRoutinesShort => 'Rutiinit';

  @override
  String get proBenefitRoutines =>
      'Rajattomasti päivittäisiä rutiineja, seurattuna viikoittain';

  @override
  String get proBenefitInsightsShort => 'Havainnot';

  @override
  String get proBenefitInsights => 'Näe, mikä siirtyy viikosta toiseen';

  @override
  String get proBenefitPromptsShort => 'Omat kysymykset';

  @override
  String get proBenefitPrompts => 'Esitä itsellesi omat pohdintakysymyksesi';

  @override
  String get proBenefitAiShort => 'Tekoälyyhteenvedot';

  @override
  String get proBenefitAi => 'Yksityinen yhteenveto viikostasi, puhelimessasi';

  @override
  String get proUpsellTitle => 'Muuta jokainen tavoite todeksi edistykseksi';

  @override
  String get proUpsellBody =>
      'Enemmän tavoitteita, rajattomasti suunnittelupäiviä ja havaintoja pohdinnoistasi.';

  @override
  String get proSeePlans => 'Katso Pro-tilaukset';

  @override
  String get proMemberUnlocked => 'Kaikki Pro-ominaisuudet ovat käytössä';

  @override
  String get proTestingTitle => 'Avattu testausta varten';

  @override
  String get proTestingDetail =>
      'Kaikki Pro-ominaisuudet ovat auki tässä testiversiossa.';

  @override
  String get proBadgeTesting => 'Testaus';

  @override
  String get proBadgeActive => 'Voimassa';

  @override
  String get proBadgeTrial => 'Kokeilu';

  @override
  String get proBadgeEnding => 'Päättyy';

  @override
  String get proYearlyPlan => 'Vuositilaus';

  @override
  String get proMonthlyPlan => 'Kuukausitilaus';

  @override
  String proTrialRenewsYearly(String date) {
    return 'Ilmainen kokeilu $date asti, sitten uusiutuu vuosittain';
  }

  @override
  String proTrialRenewsMonthly(String date) {
    return 'Ilmainen kokeilu $date asti, sitten uusiutuu kuukausittain';
  }

  @override
  String proTrialEnds(String date) {
    return 'Ilmainen kokeilu päättyy $date';
  }

  @override
  String proRenews(String date) {
    return 'Uusiutuu $date';
  }

  @override
  String proEnds(String date) {
    return 'Päättyy $date';
  }

  @override
  String get weekThisWeek => 'Tämä viikko';

  @override
  String get weekNextWeek => 'Ensi viikko';

  @override
  String get weekTapToGoToThisWeek => 'Siirry tähän viikkoon napauttamalla';

  @override
  String get weekUpcoming => 'Tulossa';

  @override
  String get weekReviewBanner => 'Viikkokatsaus ja suunnittelu · 15 min';

  @override
  String get weekIntentionLabel => 'Aikomus';

  @override
  String get weekIntentionHint => 'Mistä tässä viikossa on kyse?';

  @override
  String get weekPrioritiesLabel => 'Prioriteetit';

  @override
  String get weekAdd => 'Lisää';

  @override
  String get weekNoPriorities =>
      'Ei vielä prioriteetteja. Valitse 1–3 tulosta, jotka tekisivät tästä viikosta onnistuneen.';

  @override
  String get weekDaysLabel => 'Päivät';

  @override
  String get weekJournalButton => 'Päiväkirja';

  @override
  String get weekReflectButton => 'Pohdi';

  @override
  String get weekAddTask => 'Lisää tehtävä';

  @override
  String get weekReviewed => 'Viikko käyty läpi';

  @override
  String get weekOpen => 'Avaa';

  @override
  String get weekReviewThisWeek => 'Käy viikko läpi';

  @override
  String weekPriorityTasks(int done, int total) {
    return '$done/$total tehtävää';
  }

  @override
  String weekPriorityDoneDefinition(String definition) {
    return 'Valmis, kun: $definition';
  }

  @override
  String weekLaterHeader(int count) {
    return 'Myöhemmin · $count';
  }

  @override
  String get weekLaterEmpty => 'Ideat ja tehtävät ilman päivää päätyvät tänne.';

  @override
  String get weekPrioritySheetNewTitle => 'Uusi viikon prioriteetti';

  @override
  String get weekPrioritySheetEditTitle => 'Muokkaa prioriteettia';

  @override
  String get weekPrioritySheetSubtitle =>
      'Tulos, jonka voit saada valmiiksi tällä viikolla.';

  @override
  String get weekPriorityForGoal => 'Tavoite';

  @override
  String get weekPriorityNoGoal => 'Ei tavoitetta';

  @override
  String get weekPriorityTitleHint => 'esim. Julkaise laskeutumissivu';

  @override
  String get weekPrioritySuggest => 'Ehdota prioriteetteja';

  @override
  String get weekPriorityDoneLabel => 'Valmis, kun… (valinnainen)';

  @override
  String get weekPriorityDoneHint =>
      'esim. Julkaistu, hinnoittelu ja tilauslomake mukana';

  @override
  String get weekPriorityDeleteTitle => 'Poistetaanko tämä prioriteetti?';

  @override
  String get weekPriorityDeleteMessage => 'Siihen liitetyt tehtävät säilyvät.';

  @override
  String get weekDelete => 'Poista';

  @override
  String get weekSave => 'Tallenna';

  @override
  String weekPriorityLimit(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'Pidä viikossa enintään $max prioriteettia. Vähemmän on parempi.',
      one: 'Pidä viikossa 1 prioriteetti. Vähemmän on parempi.',
    );
    return '$_temp0';
  }

  @override
  String get reviewStepLookBack => 'Katse taaksepäin';

  @override
  String get reviewStepEntries => 'Merkintäsi';

  @override
  String get reviewStepWrite => 'Kirjoita';

  @override
  String get reviewStepPlan => 'Suunnittele ensi viikko';

  @override
  String reviewNextStep(String step) {
    return 'Seuraavaksi: $step';
  }

  @override
  String get reviewFinish => 'Päätä katsaus';

  @override
  String get reviewDoneSnack =>
      'Viikko käyty läpi. Ensi viikko on suunniteltu.';

  @override
  String reviewWeekOfTitle(String week) {
    return 'Viikko $week';
  }

  @override
  String reviewPlanTitle(String week) {
    return 'Suunnittele viikko $week';
  }

  @override
  String get reviewDone => 'Valmis';

  @override
  String get reviewLookBackTitle => 'Miten viikko meni?';

  @override
  String get reviewStatFocusDone => 'fokus tehty';

  @override
  String get reviewStatAllTasks => 'kaikki tehtävät';

  @override
  String get reviewStatDaysReflected => 'pohdittua päivää';

  @override
  String get reviewNoPriorities => 'Tälle viikolle ei asetettu prioriteetteja.';

  @override
  String get reviewKeptPushed => 'Siirtyi yhä uudelleen';

  @override
  String get reviewKeptPushedHint =>
      'Näitä siirrettiin yhä uudelleen. Liian isoja, epäselviä vai ei tärkeitä?';

  @override
  String reviewKeptPushedPro(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count tehtävää siirtyi yhä uudelleen. Näe mitkä Pro-havainnoilla.',
      one: '1 tehtävä siirtyi yhä uudelleen. Näe mikä Pro-havainnoilla.',
    );
    return '$_temp0';
  }

  @override
  String get reviewDropped => 'Luovuttu';

  @override
  String get reviewMoodAndDecisions => 'Mieliala ja päätökset';

  @override
  String reviewMoodAverage(String value) {
    return 'Mieliala $value/5';
  }

  @override
  String reviewSteadyDays(int steady, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'Rauhallinen $steady/$total päivänä',
      one: 'Rauhallinen $steady/1 päivänä',
    );
    return '$_temp0';
  }

  @override
  String reviewLowestMood(String day, String note) {
    return 'Matalin: $day — $note';
  }

  @override
  String reviewDecisionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count päätöstä',
      one: '1 päätös',
    );
    return '$_temp0';
  }

  @override
  String reviewDecisionsLongTerm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pitkäjänteistä',
      one: '1 pitkäjänteinen',
    );
    return '$_temp0';
  }

  @override
  String reviewDecisionsRushed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hätäistä',
      one: '1 hätäinen',
    );
    return '$_temp0';
  }

  @override
  String get reviewSegmentDone => 'Tehty';

  @override
  String get reviewSegmentNotYet => 'Ei vielä';

  @override
  String get reviewEntriesTitle => 'Mitä viikko opetti sinulle';

  @override
  String get reviewSummaryHeader => 'Yhteenveto (laitteellasi)';

  @override
  String get reviewSummarize => 'Tee viikostani yhteenveto';

  @override
  String get reviewSummarizeRetry =>
      'Yhteenveto ei onnistunut. Yritä uudelleen';

  @override
  String get reviewNoEntries =>
      'Ei oivalluksia, virheitä tai parannuksia tällä viikolla. Siihen illan pohdinta on. Kaksikin riviä päivässä kertyy.';

  @override
  String reviewSectionCount(String label, int count) {
    return '$label · $count';
  }

  @override
  String get reviewWriteTitle => 'Viikkopohdintasi';

  @override
  String get reviewWritePrompt =>
      'Mikä vei oikeasti eteenpäin? Mikä vei aikaasi turhaan? Mitä lopetat, aloitat tai jatkat?';

  @override
  String get reviewWriteHint => 'Tällä viikolla…';

  @override
  String get reviewPlanIntentionHint =>
      'Mikä tekee tästä viikosta onnistuneen?';

  @override
  String reviewPlanPrioritiesHeader(int count, int max) {
    return 'Prioriteetit · $count/$max';
  }

  @override
  String get reviewPlanPrioritiesHint =>
      '1–3 tulosta tavoitetta kohden, jotka voit saada valmiiksi tällä viikolla.';

  @override
  String reviewPriorityForGoal(String goal) {
    return 'Prioriteetti: ”$goal”';
  }

  @override
  String get reviewAddPriority => 'Lisää prioriteetti';

  @override
  String get reviewUnfinished => 'Kesken viime viikolta';

  @override
  String get reviewCarryOver => 'Siirrä';

  @override
  String get reviewImprovementsNoted => 'Kirjaamasi parannukset';

  @override
  String get reviewImprovementsHint => 'Ota yksi käyttöön tällä viikolla.';

  @override
  String reviewTaskForDay(String day) {
    return 'Tehtävä päivälle $day';
  }

  @override
  String get goalsTitle => 'Tavoitteet';

  @override
  String get goalsSubtitle => 'Muutama tavoite, tosissaan.';

  @override
  String get goalsEmpty =>
      'Mitä kohti olet menossa?\nYritys, taito, muutos elämässäsi.';

  @override
  String get goalsAddGoal => 'Lisää tavoite';

  @override
  String get goalsCompletedArchived => 'Saavutetut ja arkistoidut';

  @override
  String get goalsStatusCompleted => 'Saavutettu';

  @override
  String get goalsStatusArchived => 'Arkistoitu';

  @override
  String goalsWeeksLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count viikkoa jäljellä',
      one: '1 viikko jäljellä',
    );
    return '$_temp0';
  }

  @override
  String get goalsTargetPassed => 'Tavoitepäivä on mennyt';

  @override
  String goalsFocusTasksDone(int percent) {
    return '$percent % fokustehtävistä tehty';
  }

  @override
  String get goalsNoPriorityThisWeek =>
      'Tällä tavoitteella ei ole prioriteettia tällä viikolla.';

  @override
  String get goalsMenuEdit => 'Muokkaa';

  @override
  String get goalsMenuComplete => 'Merkitse saavutetuksi';

  @override
  String get goalsMenuArchive => 'Arkistoi';

  @override
  String get goalsMenuReactivate => 'Aktivoi uudelleen';

  @override
  String get goalsMenuDelete => 'Poista';

  @override
  String get goalsDeleteTitle => 'Poistetaanko tämä tavoite?';

  @override
  String get goalsDeleteMessage =>
      'Sen prioriteetit ja päiväkirjamerkinnät säilyvät, mutta niitä ei enää liitetä tavoitteeseen.';

  @override
  String goalsTargetWithWeeksLeft(String date, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'Tavoitepäivä $date · $weeks viikkoa jäljellä',
      one: 'Tavoitepäivä $date · 1 viikko jäljellä',
    );
    return '$_temp0';
  }

  @override
  String get goalsWhyItMatters => 'Miksi tämä on tärkeää';

  @override
  String get goalsSuccessLooksLike => 'Onnistuminen näyttää tältä';

  @override
  String get goalsMetricWeeksWorked => 'työstettyä viikkoa';

  @override
  String get goalsMetricWeeksWithWin => 'onnistunutta viikkoa';

  @override
  String get goalsMetricFocusDone => 'fokus tehty';

  @override
  String goalsMetricPercent(int percent) {
    return '$percent %';
  }

  @override
  String goalsLessonsHeader(int count) {
    return 'Opit · $count';
  }

  @override
  String get goalsLessonsSubtitle =>
      'Kaikki, mitä olet oppinut, tehnyt väärin ja parantanut tämän tavoitteen parissa.';

  @override
  String get goalsFilterAll => 'Kaikki';

  @override
  String get goalsLessonsEmpty =>
      'Ei vielä mitään. Iltapohdintasi täyttävät tämän.';

  @override
  String get goalsWeeklyPriorities => 'Viikon prioriteetit';

  @override
  String get goalsNoWeeklyPriorities => 'Ei vielä viikon prioriteetteja.';

  @override
  String get goalsSheetNewTitle => 'Uusi tavoite';

  @override
  String get goalsSheetEditTitle => 'Muokkaa tavoitetta';

  @override
  String get goalsFieldGoal => 'Tavoite';

  @override
  String get goalsFieldGoalHint =>
      'esim. Saan ensimmäiset 10 maksavaa asiakasta';

  @override
  String get goalsFieldWhy => 'Miksi tämä on tärkeää (valinnainen)';

  @override
  String get goalsFieldSuccess => 'Onnistuminen näyttää tältä… (valinnainen)';

  @override
  String get goalsFieldSuccessHint => 'Mistä tiedät, että olet perillä?';

  @override
  String get goalsTargetDate => 'Tavoitepäivä';

  @override
  String goalsTargetDateSubtitle(String date, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$date · $weeks viikon päästä',
      one: '$date · 1 viikon päästä',
    );
    return '$_temp0';
  }

  @override
  String get goalsCreate => 'Luo tavoite';

  @override
  String get goalsSave => 'Tallenna';
}
