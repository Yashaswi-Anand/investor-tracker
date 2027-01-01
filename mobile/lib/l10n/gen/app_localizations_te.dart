// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Telugu (`te`).
class AppLocalizationsTe extends AppLocalizations {
  AppLocalizationsTe([String locale = 'te']) : super(locale);

  @override
  String get appTitle => 'IPO Investor';

  @override
  String get retry => 'మళ్లీ ప్రయత్నించండి';

  @override
  String get close => 'మూసివేయి';

  @override
  String get later => 'తర్వాత';

  @override
  String get next => 'తదుపరి';

  @override
  String get skip => 'స్కిప్';

  @override
  String get getStarted => 'ప్రారంభించండి';

  @override
  String get goHome => 'హోమ్‌కి వెళ్లండి';

  @override
  String get openInBrowser => 'బ్రౌజర్‌లో తెరవండి';

  @override
  String get maintenanceTitle => 'కాసేపట్లో వస్తాం';

  @override
  String get maintenanceMessage =>
      'మేము IPO Investor ను అప్‌డేట్ చేస్తున్నాం. కొన్ని నిమిషాల తర్వాత మళ్లీ చూడండి.';

  @override
  String get forceUpdateTitle => 'అప్‌డేట్ అవసరం';

  @override
  String get forceUpdateMessage =>
      'ఈ వెర్షన్‌కు ఇకపై సపోర్ట్ లేదు. IPO లను ట్రాక్ చేయడానికి అప్‌డేట్ చేయండి.';

  @override
  String get updateNow => 'ఇప్పుడే అప్‌డేట్ చేయండి';

  @override
  String get softUpdateTitle => 'అప్‌డేట్ అందుబాటులో ఉంది';

  @override
  String softUpdateMessage(String version) {
    return 'వెర్షన్ $version సిద్ధంగా ఉంది, మెరుగుదలలు మరియు ఫిక్స్‌లతో.';
  }

  @override
  String get notFoundTitle => 'పేజీ దొరకలేదు';

  @override
  String get notFoundMessage => 'ఈ లింక్ యాప్‌లో ఏదీ తెరవదు.';

  @override
  String get homeGreeting => 'నేటి IPO లు';

  @override
  String get quickLinksTitle => 'అన్వేషించండి';

  @override
  String get quickLinkIpos => 'అన్ని IPO లు';

  @override
  String get quickLinkIposHint => 'సబ్‌స్క్రిప్షన్, ప్రైస్ బ్యాండ్, తేదీలు';

  @override
  String get quickLinkAllotment => 'అలాట్‌మెంట్';

  @override
  String get quickLinkAllotmentHint => 'మీ PAN స్టేటస్ చూడండి';

  @override
  String get quickLinkNews => 'వార్తలు';

  @override
  String get quickLinkNewsHint => 'ఫైలింగ్‌లు, లిస్టింగ్‌లు';

  @override
  String get staleConfig =>
      'సేవ్ చేసిన కంటెంట్ చూపుతోంది. రిఫ్రెష్ చేయడానికి కిందికి లాగండి.';

  @override
  String get errorNetwork =>
      'కనెక్షన్ లేదు. ఇంటర్నెట్ చెక్ చేసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get errorServer =>
      'సర్వర్ సరిగా స్పందించలేదు. కాసేపటి తర్వాత మళ్లీ ప్రయత్నించండి.';

  @override
  String get errorGeneric => 'ఏదో తప్పు జరిగింది. మళ్లీ ప్రయత్నించండి.';

  @override
  String get onboardingTitle1 => 'ప్రతి IPO, ఒకే చోట';

  @override
  String get onboardingBody1 =>
      'మెయిన్‌బోర్డ్ మరియు SME ఇష్యూలు, తేదీలు, ప్రైస్ బ్యాండ్‌లు, లాట్ సైజ్‌లతో.';

  @override
  String get onboardingTitle2 => 'లైవ్ సబ్‌స్క్రిప్షన్';

  @override
  String get onboardingBody2 =>
      'లైవ్ సబ్‌స్క్రిప్షన్, రోజంతా అప్‌డేట్ అవుతుంది.';

  @override
  String get onboardingTitle3 => 'ఒక్క ట్యాప్‌లో అలాట్‌మెంట్';

  @override
  String get onboardingBody3 =>
      'మీ PAN లను ఒక్కసారి సేవ్ చేస్తే, ప్రతి అలాట్‌మెంట్‌ను యాప్‌లోనే చెక్ చేయండి.';

  @override
  String bannerLabel(String title, int index, int count) {
    return '$title. బ్యానర్ $index / $count.';
  }

  @override
  String get logoLabel => 'IPO Investor లోగో';

  @override
  String get navHome => 'హోమ్';

  @override
  String get navIpos => 'IPO లు';

  @override
  String get iposTitle => 'IPO లు';

  @override
  String get searchHint => 'పేరు, సింబల్ లేదా ధర వెతకండి';

  @override
  String get filterAll => 'అన్నీ';

  @override
  String get statusOpen => 'ఓపెన్';

  @override
  String get statusLive => 'లైవ్';

  @override
  String get statusUpcoming => 'రాబోయేవి';

  @override
  String get statusAllotment => 'అలాట్‌మెంట్';

  @override
  String get statusClosed => 'క్లోజ్డ్';

  @override
  String get statusListed => 'లిస్టెడ్';

  @override
  String get boardAll => 'అన్ని బోర్డులు';

  @override
  String get boardMainboard => 'మెయిన్‌బోర్డ్';

  @override
  String get boardSme => 'SME';

  @override
  String get sortLabel => 'క్రమం';

  @override
  String get sortLive => 'లైవ్ ఇష్యూలు ముందు';

  @override
  String get sortGmp => 'GMP (ఎక్కువ → తక్కువ)';

  @override
  String get sortGmpPercent => 'GMP % (ఎక్కువ → తక్కువ)';

  @override
  String get sortSubscription => 'సబ్‌స్క్రిప్షన్ (ఎక్కువ → తక్కువ)';

  @override
  String get sortClosingSoon => 'త్వరగా ముగిసేవి ముందు (కౌంట్‌డౌన్)';

  @override
  String get sortIssueSize => 'ఇష్యూ సైజ్ (పెద్దది → చిన్నది)';

  @override
  String get sortMinInvestment => 'కనీస పెట్టుబడి (తక్కువ → ఎక్కువ)';

  @override
  String get sortName => 'కంపెనీ (A → Z)';

  @override
  String get hotGmp => 'ఎక్కువ GMP';

  @override
  String get hotMostSubscribed => 'ఎక్కువ సబ్‌స్క్రైబ్ అయినవి';

  @override
  String get settingsPrivacy => 'ప్రైవసీ & డేటా';

  @override
  String get deleteDataTitle => 'అకౌంట్ & డేటా తొలగించండి';

  @override
  String get deleteDataSubtitle => 'మా వద్ద ఉన్న మీ సమాచారాన్ని తొలగించండి';

  @override
  String get settingsPrivacyPolicy => 'ప్రైవసీ పాలసీ';

  @override
  String get settingsPrivacyPolicySubtitle => 'మీ డేటాను మేము ఎలా చూసుకుంటామో';

  @override
  String get settingsTerms => 'నిబంధనలు & షరతులు';

  @override
  String get settingsTermsSubtitle => 'IPO Investor వాడకానికి నియమాలు';

  @override
  String get deleteDataIntro =>
      'ఈ యాప్‌కు సైన్ ఇన్ అవసరం లేదు, కాబట్టి దీనికి సొంత అకౌంట్ లేదు. మా సర్వర్లలో ఉండేది ఈ ఫోన్ నోటిఫికేషన్ రిజిస్ట్రేషన్ మాత్రమే.';

  @override
  String get deleteDeviceTitle => 'ఈ ఫోన్';

  @override
  String get deleteDeviceBody =>
      'మీ పుష్ టోకెన్ మరియు అలర్ట్ ఎంపికలు. వీటిని తొలగిస్తే ఈ ఫోన్‌లో IPO అలర్ట్‌లు వెంటనే ఆగిపోతాయి. తర్వాత మళ్లీ ఆన్ చేసుకోవచ్చు.';

  @override
  String get deleteDeviceAction => 'ఈ ఫోన్ డేటాను తొలగించండి';

  @override
  String get deleteDeviceConfirmTitle => 'ఈ ఫోన్ డేటాను తొలగించాలా?';

  @override
  String get deleteDeviceConfirmBody =>
      'మీ నోటిఫికేషన్ రిజిస్ట్రేషన్ మరియు అలర్ట్ ఎంపికలు మా సర్వర్ల నుండి మరియు ఈ ఫోన్ నుండి తొలగించబడతాయి. దీన్ని వెనక్కి తీసుకోలేరు.';

  @override
  String get deleteDeviceConfirmAction => 'తొలగించు';

  @override
  String get deleteDeviceDone => 'తొలగించబడింది';

  @override
  String get deleteAccountTitle => 'వెబ్‌సైట్ అకౌంట్';

  @override
  String get deleteAccountBody =>
      'మీరు investor.socialriser.com లో సైన్ ఇన్ చేసి ఉంటే, మీ అకౌంట్, సేవ్ చేసిన PAN లు, అలాట్‌మెంట్ హిస్టరీ అక్కడే ఉంటాయి. వెబ్‌సైట్‌లోని మీ అకౌంట్ పేజీ నుండి వాటిని తొలగించండి.';

  @override
  String get deleteAccountAction => 'అకౌంట్ తొలగింపు పేజీ తెరవండి';

  @override
  String get cancel => 'రద్దు';

  @override
  String get filtersButton => 'ఫిల్టర్లు';

  @override
  String filtersActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ఫిల్టర్లు ఆన్',
      one: '1 ఫిల్టర్ ఆన్',
    );
    return '$_temp0';
  }

  @override
  String get filtersClose => 'ఫిల్టర్లు మూసివేయి';

  @override
  String get filterPeriod => 'కాలం';

  @override
  String get periodAll => 'ఎల్లప్పుడూ';

  @override
  String get periodThisWeek => 'ఈ వారం';

  @override
  String get periodLastWeek => 'గత వారం';

  @override
  String get periodThisMonth => 'ఈ నెల';

  @override
  String get periodLastMonth => 'గత నెల';

  @override
  String get filterStatus => 'స్టేటస్';

  @override
  String get filterPickMany => 'కావలసినన్ని ఎంచుకోండి';

  @override
  String get filterBoard => 'బోర్డ్';

  @override
  String get filterTiming => 'సమయం';

  @override
  String get closingToday => 'ఈ రోజు ముగుస్తుంది';

  @override
  String get filterReset => 'రీసెట్';

  @override
  String filterShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count IPO లు చూపు',
      one: '1 IPO చూపు',
      zero: 'ఏ IPO సరిపోలలేదు',
    );
    return '$_temp0';
  }

  @override
  String filterSummary(int shown, int total) {
    return '$total లో $shown IPO లు';
  }

  @override
  String filterRemove(String name) {
    return '$name తీసివేయి';
  }

  @override
  String get noMatches => 'ఈ ఫిల్టర్లకు సరిపోయే IPO లు లేవు.';

  @override
  String get clearFilters => 'ఫిల్టర్లు క్లియర్ చేయి';

  @override
  String get emptyList => 'చూపడానికి ఇంకా IPO లు లేవు.';

  @override
  String offlineList(String time) {
    return 'ఆఫ్‌లైన్. $time నాడు సేవ్ చేసిన జాబితా చూపుతోంది.';
  }

  @override
  String get opensToday => 'ఈ రోజు ఓపెన్';

  @override
  String get opensTomorrow => 'రేపు ఓపెన్';

  @override
  String opensInDays(int count) {
    return '$count రోజుల్లో ఓపెన్';
  }

  @override
  String get lastDay => 'చివరి రోజు';

  @override
  String get ringToOpen => 'తెరవడానికి';

  @override
  String get ringToList => 'లిస్టింగ్‌కు';

  @override
  String get splitFresh => 'ఫ్రెష్';

  @override
  String get splitOfs => 'OFS';

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count రోజులు మిగిలాయి',
      one: '1 రోజు మిగిలింది',
    );
    return '$_temp0';
  }

  @override
  String get listsToday => 'ఈ రోజు లిస్టింగ్';

  @override
  String get listsTomorrow => 'రేపు లిస్టింగ్';

  @override
  String listsInDays(int count) {
    return '$count రోజుల్లో లిస్టింగ్';
  }

  @override
  String get labelGmp => 'GMP';

  @override
  String get labelSubscription => 'సబ్‌స్క్రిప్షన్';

  @override
  String get labelPriceBand => 'ప్రైస్ బ్యాండ్';

  @override
  String get labelIssueSize => 'ఇష్యూ సైజ్';

  @override
  String get labelLotSize => 'లాట్ సైజ్';

  @override
  String get labelMinInvestment => 'కనీస పెట్టుబడి';

  @override
  String get labelEstListing => 'అంచనా లిస్టింగ్';

  @override
  String get labelListedAt => 'లిస్టయిన ధర';

  @override
  String get labelFaceValue => 'ఫేస్ వాల్యూ';

  @override
  String get labelRegistrar => 'రిజిస్ట్రార్';

  @override
  String get labelListingAt => 'లిస్టింగ్ ధర';

  @override
  String get labelFreshIssue => 'ఫ్రెష్ ఇష్యూ';

  @override
  String get labelOfferForSale => 'ఆఫర్ ఫర్ సేల్';

  @override
  String get labelIssueType => 'ఇష్యూ రకం';

  @override
  String get labelSector => 'సెక్టార్';

  @override
  String get labelPromoters => 'ప్రమోటర్లు';

  @override
  String shareCount(String count) {
    return '$count షేర్లు';
  }

  @override
  String minLotsNote(int lots, String shares) {
    String _temp0 = intl.Intl.pluralLogic(
      lots,
      locale: localeName,
      other: '$lots లాట్లు',
      one: '1 లాట్',
    );
    return '$_temp0 · $shares షేర్లు';
  }

  @override
  String get sectionIssueDetails => 'ఇష్యూ వివరాలు';

  @override
  String get sectionTimetable => 'టైమ్‌టేబుల్';

  @override
  String get sectionGmpHistory => 'GMP హిస్టరీ';

  @override
  String get sectionSubscription => 'సబ్‌స్క్రిప్షన్';

  @override
  String get sectionFinancials => 'ఆర్థిక వివరాలు';

  @override
  String sectionAbout(String name) {
    return '$name గురించి';
  }

  @override
  String get sectionStrengths => 'బలాలు';

  @override
  String get sectionRisks => 'రిస్క్‌లు';

  @override
  String get sectionLeadManagers => 'లీడ్ మేనేజర్లు';

  @override
  String get stepOpen => 'ఓపెన్';

  @override
  String get stepClose => 'క్లోజ్';

  @override
  String get stepAllotment => 'అలాట్‌మెంట్';

  @override
  String get stepRefunds => 'రీఫండ్‌లు';

  @override
  String get stepDemat => 'డీమ్యాట్ క్రెడిట్';

  @override
  String get stepListing => 'లిస్టింగ్';

  @override
  String get datesTba => 'తేదీలు ఇంకా ప్రకటించలేదు.';

  @override
  String get gmpEmpty => 'ఇంకా GMP నమోదు కాలేదు.';

  @override
  String get gmpDisclaimer =>
      'GMP అనధికారికం, సూచన మాత్రమే. ఇది లిస్టింగ్ ధరకు హామీ కాదు.';

  @override
  String gmpChartLabel(int count, String first, String last) {
    return 'GMP చార్ట్, $count రోజులు. మొదటిది ₹$first, తాజాది ₹$last.';
  }

  @override
  String gmpUpdated(String time) {
    return '$time నాడు అప్‌డేట్ అయింది';
  }

  @override
  String gmpSinceYesterday(String delta) {
    return 'నిన్నటి నుండి $delta';
  }

  @override
  String get subscriptionEmpty =>
      'బిడ్డింగ్ మొదలయ్యాక సబ్‌స్క్రిప్షన్ వివరాలు కనిపిస్తాయి.';

  @override
  String get catQib => 'QIB';

  @override
  String get catNii => 'NII / HNI';

  @override
  String get catRetail => 'రిటైల్';

  @override
  String get catEmployee => 'ఉద్యోగులు';

  @override
  String get catTotal => 'మొత్తం';

  @override
  String get finRevenue => 'ఆదాయం';

  @override
  String get finProfit => 'లాభం';

  @override
  String get finAssets => 'ఆస్తులు';

  @override
  String get finNetWorth => 'నెట్ వర్త్';

  @override
  String get finEbitda => 'EBITDA';

  @override
  String get finBorrowing => 'అప్పులు';

  @override
  String get finUnit => 'గణాంకాలు ₹ కోట్లలో';

  @override
  String get actionShare => 'షేర్';

  @override
  String get actionCheckAllotment => 'అలాట్‌మెంట్ చెక్ చేయండి';

  @override
  String get actionRegistrar => 'రిజిస్ట్రార్ వెబ్‌సైట్';

  @override
  String get seeAll => 'అన్నీ చూడండి';

  @override
  String get seeMore => 'మరిన్ని చూడండి';

  @override
  String get seeLess => 'తక్కువ చూడండి';

  @override
  String get homeOpenNow => 'ఇప్పుడు ఓపెన్';

  @override
  String get homeUpcoming => 'రాబోయేవి';

  @override
  String get homeNoneOpen => 'ఈ రోజు ఏ ఇష్యూ ఓపెన్ కాదు';

  @override
  String get homeNoneUpcoming => 'ఇంకా ఏదీ ప్రకటించలేదు';

  @override
  String homeNext(String name) {
    return 'తదుపరి: $name';
  }

  @override
  String get homeTopGmp => 'టాప్ GMP';

  @override
  String get homeTopSubscribed => 'ఎక్కువ సబ్‌స్క్రైబ్ అయినవి';

  @override
  String get homeAllotment => 'రాబోయే అలాట్‌మెంట్';

  @override
  String get allotToday => 'ఈ రోజు';

  @override
  String get allotTomorrow => 'రేపు';

  @override
  String allotInDays(int count) {
    return '$count రోజుల్లో';
  }

  @override
  String get homeLiveTitle => 'లైవ్ మరియు రాబోయేవి';

  @override
  String get homeListedTitle => 'ఇటీవల లిస్టయినవి';

  @override
  String listedOn(String date) {
    return 'లిస్టింగ్ $date';
  }

  @override
  String get labelIssuePrice => 'ఇష్యూ ధర';

  @override
  String get labelListingGain => 'లిస్టింగ్ లాభం';

  @override
  String get labelListingLoss => 'లిస్టింగ్ నష్టం';

  @override
  String get ipoNotFound => 'ఈ IPO మా జాబితాలో లేదు.';

  @override
  String get loading => 'లోడ్ అవుతోంది';

  @override
  String get navNews => 'వార్తలు';

  @override
  String get newsTitle => 'IPO వార్తలు';

  @override
  String get newsKicker => 'రోజంతా అప్‌డేట్ అవుతుంది';

  @override
  String get newsLede => 'భారత IPO లలో ఈ రోజు ఏం జరుగుతోందో, సులభంగా.';

  @override
  String get newsUnavailable => 'ఇంకా వార్తలు లేవు. కాసేపటి తర్వాత చూడండి.';

  @override
  String get newsDisclaimer =>
      'వ్యాసాలను IPO Investor నివేదికల్లోని వాస్తవాలు, మా సొంత IPO డేటా ఆధారంగా రాస్తుంది. ఇక్కడ ఏదీ పెట్టుబడి సలహా కాదు.';

  @override
  String get newsReadStory => 'ఇంకా చదవండి';

  @override
  String get newsJustNow => 'ఇప్పుడే';

  @override
  String newsMinutesAgo(int count) {
    return '$count నిమిషాల క్రితం';
  }

  @override
  String newsHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count గంటల క్రితం',
      one: '1 గంట క్రితం',
    );
    return '$_temp0';
  }

  @override
  String newsDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count రోజుల క్రితం',
      one: '1 రోజు క్రితం',
    );
    return '$_temp0';
  }

  @override
  String get newsInTheNews => 'వార్తల్లో';

  @override
  String get newsAll => 'అన్నీ';

  @override
  String get newsCompanies => 'వార్తల్లోని కంపెనీలు';

  @override
  String get homeNewsTitle => 'తాజా వార్తలు';

  @override
  String newsOffline(String time) {
    return 'ఆఫ్‌లైన్. $time నాడు సేవ్ చేసిన హెడ్‌లైన్లు చూపుతోంది.';
  }

  @override
  String get notifTitle => 'నోటిఫికేషన్లు';

  @override
  String get notifTooltip => 'సెట్టింగ్‌లు';

  @override
  String get notifAlertsTitle => 'IPO అలర్ట్‌లు';

  @override
  String get notifOnHere => 'ఈ ఫోన్‌లో ఆన్‌లో ఉంది.';

  @override
  String get notifPitch => 'యాప్ తెరవకుండానే ముఖ్యమైన రోజుల్లో అలర్ట్ పొందండి.';

  @override
  String get notifUnavailable => 'ఈ బిల్డ్‌లో నోటిఫికేషన్లు ఇంకా సెటప్ కాలేదు.';

  @override
  String get notifBlocked =>
      'IPO Investor కు నోటిఫికేషన్లు బ్లాక్ చేయబడ్డాయి. మీ ఫోన్ సెట్టింగ్‌లలో అనుమతించి, తిరిగి రండి.';

  @override
  String get notifOpenSettings => 'సెట్టింగ్‌లు తెరవండి';

  @override
  String get notifAsks => 'దీన్ని ఆన్ చేసినప్పుడు మీ ఫోన్ అనుమతి అడుగుతుంది.';

  @override
  String get notifNewIpo => 'కొత్త IPO ప్రకటన';

  @override
  String get notifNewIpoHint => 'రాబోయే IPO మొదటిసారి కనిపించినప్పుడు.';

  @override
  String get notifOpen => 'IPO ఓపెన్';

  @override
  String get notifOpenHint => 'బిడ్డింగ్ మొదలయ్యే రోజు.';

  @override
  String get notifClosing => 'ఈ రోజు ముగుస్తుంది';

  @override
  String get notifClosingHint => 'అప్లై చేయడానికి చివరి రోజు.';

  @override
  String get notifAllotment => 'అలాట్‌మెంట్ తేదీ';

  @override
  String get notifAllotmentHint =>
      'అలాట్‌మెంట్ ఖరారయ్యే రోజు, చెక్ చేసే లింక్‌తో.';

  @override
  String get notifListing => 'లిస్టింగ్ తేదీ';

  @override
  String get notifListingHint => 'షేర్లు లిస్ట్ అయ్యే ఉదయం.';

  @override
  String get notifResult => 'లిస్టింగ్ లాభం లేదా నష్టం';

  @override
  String get notifResultHint =>
      'తెలిశాక, ఇష్యూ ధరతో పోలిస్తే అసలు లిస్టింగ్ ధర.';

  @override
  String get notifSavedHere => 'ఈ ఫోన్‌లో సేవ్ అయింది.';

  @override
  String get notifSaveFailed =>
      'సేవ్ కాలేదు. కనెక్షన్ చెక్ చేసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get notifDeviceId => 'డివైస్ ID (సపోర్ట్ కోసం)';

  @override
  String get notifView => 'చూడండి';

  @override
  String get notifHistoryTitle => 'ఇటీవలి అలర్ట్‌లు';

  @override
  String get notifHistoryHint => 'యాప్‌కు పంపిన చివరి 15 అలర్ట్‌లు.';

  @override
  String get notifHistoryEmpty => 'ఇంకా అలర్ట్‌లు పంపలేదు.';

  @override
  String get notifHistoryError => 'ఇటీవలి అలర్ట్‌లు లోడ్ కాలేదు.';

  @override
  String get notifHistoryRetry => 'మళ్లీ ప్రయత్నించండి';

  @override
  String get notifHistoryTooltip => 'నోటిఫికేషన్లు';

  @override
  String get notifHistoryPageTitle => 'నోటిఫికేషన్లు';

  @override
  String get settingsTitle => 'సెట్టింగ్‌లు';

  @override
  String get settingsNotifications => 'నోటిఫికేషన్లు';

  @override
  String get settingsAppearance => 'రూపం';

  @override
  String get settingsTheme => 'థీమ్';

  @override
  String get settingsThemeSystem => 'సిస్టమ్';

  @override
  String get settingsThemeLight => 'లైట్';

  @override
  String get settingsThemeDark => 'డార్క్';

  @override
  String get settingsThemeHint =>
      'సిస్టమ్ మీ ఫోన్ లైట్ లేదా డార్క్ మోడ్‌ను అనుసరిస్తుంది.';

  @override
  String get settingsAbout => 'గురించి';

  @override
  String get settingsVersion => 'యాప్ వెర్షన్';

  @override
  String get splashTagline =>
      'IPO తేదీలు, ప్రైస్ బ్యాండ్, సబ్‌స్క్రిప్షన్ ఒకే చోట';

  @override
  String get splashChipDates => 'IPO తేదీలు';

  @override
  String get splashChipGmp => 'ప్రైస్ బ్యాండ్';

  @override
  String get splashChipSubscription => 'సబ్‌స్క్రిప్షన్';

  @override
  String get notifToday => 'ఈ రోజు';

  @override
  String get notifYesterday => 'నిన్న';

  @override
  String get playUpdateReady => 'అప్‌డేట్ సిద్ధం';

  @override
  String get playUpdateRestart => 'రీస్టార్ట్';

  @override
  String get newsArticleDisclaimer =>
      'ఈ వ్యాసం సమాచారం కోసం మాత్రమే, పెట్టుబడి సలహా కాదు.';

  @override
  String get newsViewIpo => 'IPO వివరాలు చూడండి';

  @override
  String get newsArticleMissing => 'ఈ వ్యాసం ప్రస్తుతం అందుబాటులో లేదు.';

  @override
  String get sectionApplicationSizes => 'అప్లికేషన్ సైజ్‌లు';

  @override
  String get sectionAllotmentChance => 'అలాట్‌మెంట్ అవకాశం';

  @override
  String get sectionDocuments => 'ఆఫర్ డాక్యుమెంట్లు';

  @override
  String get sectionRegistrarContact => 'రిజిస్ట్రార్ సంప్రదింపు';

  @override
  String get rungRetailMin => 'రిటైల్ (కనిష్ఠం)';

  @override
  String get rungRetailMax => 'రిటైల్ (గరిష్ఠం)';

  @override
  String get rungIndividualMin => 'వ్యక్తిగత (కనిష్ఠం)';

  @override
  String get rungShniMin => 'sHNI (కనిష్ఠం)';

  @override
  String get rungShniMax => 'sHNI (గరిష్ఠం)';

  @override
  String get rungBhniMin => 'bHNI (కనిష్ఠం)';

  @override
  String get ladderLots => 'లాట్లు';

  @override
  String get ladderShares => 'షేర్లు';

  @override
  String get ladderAmount => 'మొత్తం';

  @override
  String get ladderFoot =>
      'బ్యాండ్ పై ధర ప్రకారం. రిటైల్ ₹2 లక్షల వరకు, sHNI ₹2–10 లక్షలు, bHNI ₹10 లక్షల పైన.';

  @override
  String get ladderFootSme =>
      'బ్యాండ్ పై ధర ప్రకారం. SME లో వ్యక్తులు కనిష్ఠానికి మాత్రమే అప్లై చేస్తారు; అంతకంటే ఎక్కువ HNI (sHNI ₹10 లక్షల వరకు).';

  @override
  String get catShni => 'sNII · ₹2L–₹10L';

  @override
  String get catBhni => 'bNII · ₹10L పైన';

  @override
  String get catEmployeeShort => 'ఉద్యోగులు';

  @override
  String get catShareholder => 'షేర్‌హోల్డర్';

  @override
  String get bookBid => 'బిడ్';

  @override
  String get bookApplications => 'అప్లికేషన్లు';

  @override
  String get bookDemand => 'డిమాండ్';

  @override
  String get bookTitle => 'కేటగిరీ వారీ బిడ్డింగ్';

  @override
  String bookFootNse(String at) {
    return 'NSE లో బిడ్లు, $at నాటికి. sNII మరియు bNII NII లో భాగాలు. డిమాండ్ బ్యాండ్ పై ధర వద్ద.';
  }

  @override
  String bookFootAll(String at) {
    return 'NSE మరియు BSE లో బిడ్లు, $at నాటికి. sNII మరియు bNII NII లో భాగాలు. డిమాండ్ బ్యాండ్ పై ధర వద్ద.';
  }

  @override
  String chanceOneIn(String count) {
    return 'కనీసం $count లో 1';
  }

  @override
  String get chanceAll => 'ప్రతి చెల్లుబాటు అయ్యే అప్లికేషన్‌కు షేర్లు రావాలి';

  @override
  String get chanceHigh => 'ఎక్కువ';

  @override
  String get chanceGood => 'మంచిది';

  @override
  String get chanceLow => 'తక్కువ';

  @override
  String get chanceVeryLow => 'చాలా తక్కువ';

  @override
  String get chanceRetail => 'రిటైల్';

  @override
  String get chanceShni => 'sHNI';

  @override
  String get docRhp => 'రెడ్ హెర్రింగ్ ప్రాస్పెక్టస్';

  @override
  String get docRatios => 'ఇష్యూ ధర ఆధారం';

  @override
  String get docAnchor => 'యాంకర్ కేటాయింపు';

  @override
  String get docForms => 'అప్లికేషన్ ఫారం';

  @override
  String get labelContact => 'సంప్రదింపు';

  @override
  String get labelAddress => 'చిరునామా';

  @override
  String get zoneIndividual => 'వ్యక్తిగత';

  @override
  String get zoneBhni => 'bHNI';

  @override
  String get demandShareTitle => 'డబ్బు ఎక్కడ ఉంది';

  @override
  String get demandTotal => 'మొత్తం డిమాండ్';

  @override
  String applicationsCount(String count) {
    return '$count అప్లికేషన్లు';
  }

  @override
  String get chanceNoteAll =>
      'కనీస అప్లికేషన్‌కు ప్రతి కేటగిరీ సబ్‌స్క్రిప్షన్ ఆధారంగా లెక్కించారు. కొందరు ఒకటి కంటే ఎక్కువ లాట్లకు బిడ్ చేస్తారు కాబట్టి నిజమైన అవకాశం కొంచెం మెరుగ్గా ఉంటుంది.';

  @override
  String lotsExact(String count) {
    return '$count లాట్లు';
  }

  @override
  String lotsRange(String from, String to) {
    return '$from–$to లాట్లు';
  }

  @override
  String lotsFrom(String count) {
    return '$count+ లాట్లు';
  }

  @override
  String get sortPrice => 'ధర (ఎక్కువ → తక్కువ)';

  @override
  String get sortOpenDate => 'ఓపెన్ తేదీ (తాజాది ముందు)';

  @override
  String get sortCloseDate => 'క్లోజ్ తేదీ (తాజాది ముందు)';

  @override
  String get sortAllotmentDate => 'అలాట్‌మెంట్ తేదీ (తాజాది ముందు)';

  @override
  String get sortListingDate => 'లిస్టింగ్ తేదీ (తాజాది ముందు)';

  @override
  String get applicationsTitle => 'అప్లికేషన్లు';

  @override
  String applicationsUpTo(String count) {
    return '≤ $count';
  }

  @override
  String get applicationsReported => 'NSE నివేదించినట్లు';

  @override
  String applicationsMinimum(String lots) {
    return 'అతి చిన్న అప్లికేషన్: $lots';
  }

  @override
  String get applicationsFoot =>
      '≤ అంటే గరిష్ఠంగా ఉండగల సంఖ్య: బిడ్ చేసిన షేర్లను ఆ కేటగిరీలోని అతి చిన్న అప్లికేషన్‌తో భాగించగా వచ్చేది. ఎక్కువ బిడ్ చేసినవారు ఉంటే నిజమైన సంఖ్య తక్కువ.';

  @override
  String get sectionKeyIndicators => 'కీలక సూచికలు';

  @override
  String get kpiRoe => 'ROE';

  @override
  String get kpiRoce => 'ROCE';

  @override
  String get kpiRonw => 'RoNW';

  @override
  String get kpiDebtEquity => 'డెట్ / ఈక్విటీ';

  @override
  String get kpiPatMargin => 'PAT మార్జిన్';

  @override
  String get kpiEbitdaMargin => 'EBITDA మార్జిన్';

  @override
  String get kpiPriceToBook => 'ప్రైస్ టు బుక్';

  @override
  String get kpiNegative => 'నెగటివ్';

  @override
  String get valuationTitle => 'వాల్యుయేషన్';

  @override
  String get valuationPre => 'ఇష్యూకు ముందు';

  @override
  String get valuationPost => 'ఇష్యూ తర్వాత';

  @override
  String get valuationEps => 'EPS';

  @override
  String get valuationPe => 'P/E';

  @override
  String get valuationPromoter => 'ప్రమోటర్ హోల్డింగ్';

  @override
  String get valuationMarketCap => 'మార్కెట్ క్యాప్';

  @override
  String get peersTitle => 'లిస్టెడ్ పీర్స్, RHP నుండి';

  @override
  String get peersPe => 'P/E';

  @override
  String get peersRonw => 'RoNW';

  @override
  String get peersEps => 'EPS';

  @override
  String get peersThisIpo => 'ఈ IPO';

  @override
  String get peersNoPe => 'RHP లో ఇష్యూయర్‌కు P/E లేదు';

  @override
  String get kpiFoot =>
      'కంపెనీ తన ఆఫర్ డాక్యుమెంట్‌లో పేర్కొన్న విధంగా. ఇవి ఇష్యూయర్ సొంత గణాంకాలు, రేటింగ్ కాదు.';

  @override
  String get settingsHelpTitle => 'సహాయం & ఫీడ్‌బ్యాక్';

  @override
  String get settingsRateApp => 'యాప్‌కు రేటింగ్ ఇవ్వండి';

  @override
  String get settingsRateAppSubtitle =>
      'Google Play లో రివ్యూ ఇతరులు మమ్మల్ని కనుగొనడానికి సహాయపడుతుంది';

  @override
  String get settingsShareApp => 'యాప్‌ను షేర్ చేయండి';

  @override
  String get settingsShareAppSubtitle => 'IPO Investor ను స్నేహితునికి పంపండి';

  @override
  String settingsShareMessage(String url) {
    return 'IPO సబ్‌స్క్రిప్షన్, అలాట్‌మెంట్ అవకాశాలు, లిస్టింగ్ తేదీలను ఒకే యాప్‌లో ట్రాక్ చేయండి: $url';
  }

  @override
  String get settingsFaq => 'FAQ లు';

  @override
  String get settingsFaqSubtitle =>
      'సబ్‌స్క్రిప్షన్, అలాట్‌మెంట్ మరియు మరిన్ని, వివరంగా';

  @override
  String get settingsSupport => 'సహాయం & సపోర్ట్';

  @override
  String get settingsSupportSubtitle => 'తప్పు గణాంకం లేదా సమస్యను తెలియజేయండి';

  @override
  String get liveTitle => 'లైవ్ చూడండి';

  @override
  String get livePhaseOpen => 'లైవ్';

  @override
  String get livePhasePreOpen => 'ప్రీ-ఓపెన్';

  @override
  String get livePhaseBefore => '9:15 AM కు ఓపెన్';

  @override
  String get livePhaseClosed => 'మార్కెట్ క్లోజ్';

  @override
  String get livePhaseWeekend => 'వారాంతం సెలవు';

  @override
  String liveUpdated(String time) {
    return '$time నాటికి';
  }

  @override
  String liveStale(String time) {
    return 'మా వద్ద ఉన్న చివరి ధర, $time నుండి';
  }

  @override
  String get liveOpen => 'ఓపెన్';

  @override
  String get liveHigh => 'రోజు గరిష్ఠం';

  @override
  String get liveLow => 'రోజు కనిష్ఠం';

  @override
  String get livePrevClose => 'గత క్లోజ్';

  @override
  String get liveVolume => 'వాల్యూమ్';

  @override
  String get liveListingHigh => 'లిస్టింగ్ తర్వాత గరిష్ఠం';

  @override
  String get liveListingLow => 'లిస్టింగ్ తర్వాత కనిష్ఠం';

  @override
  String liveVsIssue(String change, String price) {
    return 'ఇష్యూ ధర $price తో పోలిస్తే $change';
  }

  @override
  String get liveRange5m => '5 నిమి';

  @override
  String get liveRange15m => '15 నిమి';

  @override
  String get liveRangeDaily => 'రోజువారీ';

  @override
  String get liveNoChart => 'స్టాక్ ట్రేడ్ అయ్యాక చార్ట్ నిండుతుంది.';

  @override
  String get liveUnavailable => 'లైవ్ ధర ప్రస్తుతం అందుబాటులో లేదు.';

  @override
  String get liveFoot =>
      'NSE లో చివరి ట్రేడ్ ధర. మార్కెట్ ఓపెన్‌గా ఉన్నప్పుడు ప్రతి 30 సెకన్లకు రిఫ్రెష్ అవుతుంది.';

  @override
  String get settingsLanguage => 'భాష';

  @override
  String get settingsLanguageSystem => 'ఫోన్ భాష';

  @override
  String get updateYourVersion => 'మీ వెర్షన్';

  @override
  String get updateNewVersion => 'కొత్త వెర్షన్';

  @override
  String get updatePointQuick => 'ఒక నిమిషం కంటే తక్కువ సమయం పడుతుంది';

  @override
  String get updatePointSafe => 'మీ అలర్ట్‌లు, సెట్టింగ్‌లు అలాగే ఉంటాయి';

  @override
  String get updatePointFree => 'Google Play లో ఉచితం';

  @override
  String get playUpdateReadyMessage =>
      'ఇన్‌స్టాల్ పూర్తి చేయడానికి రీస్టార్ట్ చేయండి.';

  @override
  String get adLabel => 'ప్రకటన';

  @override
  String get adChoices => 'ప్రకటనల ఎంపికలు';

  @override
  String get adTesterOn => 'ఈ ఫోన్‌లో టెస్ట్ ప్రకటనలు ఆన్‌లో ఉన్నాయి';

  @override
  String get adTesterOff => 'ఈ ఫోన్‌లో టెస్ట్ ప్రకటనలు ఆఫ్‌లో ఉన్నాయి';
}
