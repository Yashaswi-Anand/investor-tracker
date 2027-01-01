// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class AppLocalizationsTa extends AppLocalizations {
  AppLocalizationsTa([String locale = 'ta']) : super(locale);

  @override
  String get appTitle => 'IPO Investor';

  @override
  String get retry => 'மீண்டும் முயற்சி';

  @override
  String get close => 'மூடு';

  @override
  String get later => 'பிறகு';

  @override
  String get next => 'அடுத்து';

  @override
  String get skip => 'தவிர்';

  @override
  String get getStarted => 'தொடங்குங்கள்';

  @override
  String get goHome => 'முகப்புக்குச் செல்';

  @override
  String get openInBrowser => 'பிரவுசரில் திற';

  @override
  String get maintenanceTitle => 'விரைவில் திரும்புவோம்';

  @override
  String get maintenanceMessage =>
      'IPO Investor ஐ புதுப்பித்து வருகிறோம். சில நிமிடங்களில் மீண்டும் பாருங்கள்.';

  @override
  String get forceUpdateTitle => 'அப்டேட் தேவை';

  @override
  String get forceUpdateMessage =>
      'இந்த வெர்ஷன் இனி ஆதரிக்கப்படாது. IPO களைத் தொடர அப்டேட் செய்யுங்கள்.';

  @override
  String get updateNow => 'இப்போது அப்டேட்';

  @override
  String get softUpdateTitle => 'அப்டேட் உள்ளது';

  @override
  String softUpdateMessage(String version) {
    return 'வெர்ஷன் $version தயார், திருத்தங்களுடன்.';
  }

  @override
  String get notFoundTitle => 'பக்கம் கிடைக்கவில்லை';

  @override
  String get notFoundMessage => 'இந்த லிங்க் ஆப்பில் எதையும் திறக்காது.';

  @override
  String get homeGreeting => 'இன்றைய IPO கள்';

  @override
  String get quickLinksTitle => 'ஆராயுங்கள்';

  @override
  String get quickLinkIpos => 'அனைத்து IPO';

  @override
  String get quickLinkIposHint => 'சந்தா, விலை வரம்பு, தேதிகள்';

  @override
  String get quickLinkAllotment => 'அலாட்மென்ட்';

  @override
  String get quickLinkAllotmentHint => 'உங்கள் PAN நிலையைப் பாருங்கள்';

  @override
  String get quickLinkNews => 'செய்திகள்';

  @override
  String get quickLinkNewsHint => 'தாக்கல்கள், பட்டியல்கள்';

  @override
  String get staleConfig => 'சேமித்த உள்ளடக்கம். புதுப்பிக்க கீழே இழுக்கவும்.';

  @override
  String get errorNetwork =>
      'இணைப்பு இல்லை. இணையத்தைச் சரிபார்த்து மீண்டும் முயலுங்கள்.';

  @override
  String get errorServer =>
      'சர்வர் சரியாகப் பதிலளிக்கவில்லை. சிறிது நேரத்தில் முயலுங்கள்.';

  @override
  String get errorGeneric => 'ஏதோ தவறாகிவிட்டது. மீண்டும் முயலுங்கள்.';

  @override
  String get onboardingTitle1 => 'எல்லா IPO உம் ஓரிடத்தில்';

  @override
  String get onboardingBody1 =>
      'மெயின்போர்டு மற்றும் SME வெளியீடுகள், தேதிகள், விலை வரம்பு, லாட் அளவுடன்.';

  @override
  String get onboardingTitle2 => 'நேரடி சந்தா';

  @override
  String get onboardingBody2 => 'நேரடி சந்தா, நாள் முழுவதும் புதுப்பிப்பு.';

  @override
  String get onboardingTitle3 => 'ஒரே தட்டலில் அலாட்மென்ட்';

  @override
  String get onboardingBody3 =>
      'PAN ஐ ஒருமுறை சேமித்து, ஆப்பிலேயே ஒவ்வொரு அலாட்மென்ட்டையும் பாருங்கள்.';

  @override
  String bannerLabel(String title, int index, int count) {
    return '$title. பேனர் $index / $count.';
  }

  @override
  String get logoLabel => 'IPO Investor லோகோ';

  @override
  String get navHome => 'முகப்பு';

  @override
  String get navIpos => 'IPO';

  @override
  String get iposTitle => 'IPO';

  @override
  String get searchHint => 'பெயர், சின்னம் அல்லது விலை தேடுங்கள்';

  @override
  String get filterAll => 'அனைத்தும்';

  @override
  String get statusOpen => 'திறந்துள்ளது';

  @override
  String get statusLive => 'நேரலை';

  @override
  String get statusUpcoming => 'வரவிருக்கும்';

  @override
  String get statusAllotment => 'அலாட்மென்ட்';

  @override
  String get statusClosed => 'முடிந்தது';

  @override
  String get statusListed => 'பட்டியலிடப்பட்டது';

  @override
  String get boardAll => 'அனைத்து போர்டுகள்';

  @override
  String get boardMainboard => 'மெயின்போர்டு';

  @override
  String get boardSme => 'SME';

  @override
  String get sortLabel => 'வரிசை';

  @override
  String get sortLive => 'நேரடி வெளியீடுகள் முதலில்';

  @override
  String get sortGmp => 'GMP (அதிகம் → குறைவு)';

  @override
  String get sortGmpPercent => 'GMP % (அதிகம் → குறைவு)';

  @override
  String get sortSubscription => 'சந்தா (அதிகம் → குறைவு)';

  @override
  String get sortClosingSoon => 'விரைவில் முடிவது முதலில்';

  @override
  String get sortIssueSize => 'வெளியீட்டு அளவு (பெரியது → சிறியது)';

  @override
  String get sortMinInvestment => 'குறைந்தபட்ச முதலீடு (குறைவு → அதிகம்)';

  @override
  String get sortName => 'நிறுவனம் (அ → ஃ)';

  @override
  String get hotGmp => 'அதிக GMP';

  @override
  String get hotMostSubscribed => 'அதிக சந்தா';

  @override
  String get settingsPrivacy => 'தனியுரிமை & தரவு';

  @override
  String get deleteDataTitle => 'கணக்கு & தரவை நீக்கு';

  @override
  String get deleteDataSubtitle => 'எங்களிடம் உள்ள உங்கள் தரவை அகற்றுங்கள்';

  @override
  String get settingsPrivacyPolicy => 'தனியுரிமைக் கொள்கை';

  @override
  String get settingsPrivacyPolicySubtitle =>
      'உங்கள் தரவை எப்படிக் கையாளுகிறோம்';

  @override
  String get settingsTerms => 'விதிமுறைகள் & நிபந்தனைகள்';

  @override
  String get settingsTermsSubtitle => 'IPO Investor பயன்பாட்டு விதிகள்';

  @override
  String get deleteDataIntro =>
      'இந்த ஆப் உள்நுழைவு கேட்பதில்லை, அதனால் தனி கணக்கு இல்லை. எங்கள் சர்வர்களில் இருப்பது இந்த போனின் அறிவிப்புப் பதிவு மட்டுமே.';

  @override
  String get deleteDeviceTitle => 'இந்த போன்';

  @override
  String get deleteDeviceBody =>
      'உங்கள் புஷ் டோக்கன் மற்றும் அலர்ட் தேர்வுகள். நீக்கினால் இந்த போனில் IPO அலர்ட்கள் உடனே நிறுத்தப்படும். பின்னர் மீண்டும் இயக்கலாம்.';

  @override
  String get deleteDeviceAction => 'இந்த போனின் தரவை நீக்கு';

  @override
  String get deleteDeviceConfirmTitle => 'இந்த போனின் தரவை நீக்கவா?';

  @override
  String get deleteDeviceConfirmBody =>
      'உங்கள் அறிவிப்புப் பதிவு மற்றும் அலர்ட் தேர்வுகள் எங்கள் சர்வர்கள் மற்றும் இந்த போனிலிருந்து நீக்கப்படும். இதைத் திரும்பப் பெற முடியாது.';

  @override
  String get deleteDeviceConfirmAction => 'நீக்கு';

  @override
  String get deleteDeviceDone => 'நீக்கப்பட்டது';

  @override
  String get deleteAccountTitle => 'வெப்சைட் கணக்கு';

  @override
  String get deleteAccountBody =>
      'investor.socialriser.com இல் உள்நுழைந்திருந்தால், உங்கள் கணக்கு, சேமித்த PAN கள் மற்றும் அலாட்மென்ட் வரலாறு அங்கே உள்ளன. வெப்சைட்டின் கணக்கு பக்கத்தில் நீக்குங்கள்.';

  @override
  String get deleteAccountAction => 'கணக்கு நீக்கப் பக்கத்தைத் திற';

  @override
  String get cancel => 'ரத்து';

  @override
  String get filtersButton => 'வடிகட்டிகள்';

  @override
  String filtersActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count வடிகட்டிகள் இயக்கத்தில்',
      one: '1 வடிகட்டி இயக்கத்தில்',
    );
    return '$_temp0';
  }

  @override
  String get filtersClose => 'வடிகட்டிகளை மூடு';

  @override
  String get filterPeriod => 'காலம்';

  @override
  String get periodAll => 'எப்போதும்';

  @override
  String get periodThisWeek => 'இந்த வாரம்';

  @override
  String get periodLastWeek => 'கடந்த வாரம்';

  @override
  String get periodThisMonth => 'இந்த மாதம்';

  @override
  String get periodLastMonth => 'கடந்த மாதம்';

  @override
  String get filterStatus => 'நிலை';

  @override
  String get filterPickMany => 'விரும்பியவற்றைத் தேர்ந்தெடுங்கள்';

  @override
  String get filterBoard => 'போர்டு';

  @override
  String get filterTiming => 'நேரம்';

  @override
  String get closingToday => 'இன்று முடிகிறது';

  @override
  String get filterReset => 'மீட்டமை';

  @override
  String filterShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count IPO காட்டு',
      one: '1 IPO காட்டு',
      zero: 'பொருந்தும் IPO இல்லை',
    );
    return '$_temp0';
  }

  @override
  String filterSummary(int shown, int total) {
    return '$total இல் $shown IPO';
  }

  @override
  String filterRemove(String name) {
    return '$name ஐ நீக்கு';
  }

  @override
  String get noMatches => 'இந்த வடிகட்டிகளுக்கு IPO இல்லை.';

  @override
  String get clearFilters => 'வடிகட்டிகளை அழி';

  @override
  String get emptyList => 'காட்ட IPO இன்னும் இல்லை.';

  @override
  String offlineList(String time) {
    return 'ஆஃப்லைன். $time சேமித்த பட்டியல்.';
  }

  @override
  String get opensToday => 'இன்று திறக்கிறது';

  @override
  String get opensTomorrow => 'நாளை திறக்கிறது';

  @override
  String opensInDays(int count) {
    return '$count நாட்களில் திறக்கிறது';
  }

  @override
  String get lastDay => 'கடைசி நாள்';

  @override
  String get ringToOpen => 'திறக்க';

  @override
  String get ringToList => 'பட்டியலிட';

  @override
  String get splitFresh => 'புதிய';

  @override
  String get splitOfs => 'OFS';

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count நாட்கள் மீதம்',
      one: '1 நாள் மீதம்',
    );
    return '$_temp0';
  }

  @override
  String get listsToday => 'இன்று பட்டியலிடப்படும்';

  @override
  String get listsTomorrow => 'நாளை பட்டியலிடப்படும்';

  @override
  String listsInDays(int count) {
    return '$count நாட்களில் பட்டியலிடப்படும்';
  }

  @override
  String get labelGmp => 'GMP';

  @override
  String get labelSubscription => 'சந்தா';

  @override
  String get labelPriceBand => 'விலை வரம்பு';

  @override
  String get labelIssueSize => 'வெளியீட்டு அளவு';

  @override
  String get labelLotSize => 'லாட் அளவு';

  @override
  String get labelMinInvestment => 'குறைந்தபட்ச முதலீடு';

  @override
  String get labelEstListing => 'மதிப்பீட்டு பட்டியல்';

  @override
  String get labelListedAt => 'பட்டியல் விலை';

  @override
  String get labelFaceValue => 'முகமதிப்பு';

  @override
  String get labelRegistrar => 'ரெஜிஸ்ட்ரார்';

  @override
  String get labelListingAt => 'பட்டியல் தேதி';

  @override
  String get labelFreshIssue => 'புதிய வெளியீடு';

  @override
  String get labelOfferForSale => 'விற்பனைக்கான சலுகை';

  @override
  String get labelIssueType => 'வெளியீட்டு வகை';

  @override
  String get labelSector => 'துறை';

  @override
  String get labelPromoters => 'ப்ரோமோட்டர்கள்';

  @override
  String shareCount(String count) {
    return '$count பங்குகள்';
  }

  @override
  String minLotsNote(int lots, String shares) {
    String _temp0 = intl.Intl.pluralLogic(
      lots,
      locale: localeName,
      other: '$lots லாட்',
      one: '1 லாட்',
    );
    return '$_temp0 · $shares பங்குகள்';
  }

  @override
  String get sectionIssueDetails => 'வெளியீட்டு விவரங்கள்';

  @override
  String get sectionTimetable => 'கால அட்டவணை';

  @override
  String get sectionGmpHistory => 'GMP வரலாறு';

  @override
  String get sectionSubscription => 'சந்தா';

  @override
  String get sectionFinancials => 'நிதி நிலை';

  @override
  String sectionAbout(String name) {
    return '$name பற்றி';
  }

  @override
  String get sectionStrengths => 'பலங்கள்';

  @override
  String get sectionRisks => 'அபாயங்கள்';

  @override
  String get sectionLeadManagers => 'லீட் மேனேஜர்கள்';

  @override
  String get stepOpen => 'தொடக்கம்';

  @override
  String get stepClose => 'முடிவு';

  @override
  String get stepAllotment => 'அலாட்மென்ட்';

  @override
  String get stepRefunds => 'ரீஃபண்ட்';

  @override
  String get stepDemat => 'டீமேட் வரவு';

  @override
  String get stepListing => 'பட்டியல்';

  @override
  String get datesTba => 'தேதிகள் இன்னும் அறிவிக்கப்படவில்லை.';

  @override
  String get gmpEmpty => 'GMP பதிவு இன்னும் இல்லை.';

  @override
  String get gmpDisclaimer =>
      'GMP அதிகாரப்பூர்வமற்றது, குறிப்புக்கு மட்டுமே. பட்டியல் விலைக்கு உத்தரவாதம் இல்லை.';

  @override
  String gmpChartLabel(int count, String first, String last) {
    return 'GMP வரைபடம், $count நாட்கள். முதல் ₹$first, சமீபத்தியது ₹$last.';
  }

  @override
  String gmpUpdated(String time) {
    return '$time புதுப்பிக்கப்பட்டது';
  }

  @override
  String gmpSinceYesterday(String delta) {
    return 'நேற்றிலிருந்து $delta';
  }

  @override
  String get subscriptionEmpty => 'ஏலம் தொடங்கியதும் சந்தா விவரங்கள் தெரியும்.';

  @override
  String get catQib => 'QIB';

  @override
  String get catNii => 'NII / HNI';

  @override
  String get catRetail => 'சில்லறை';

  @override
  String get catEmployee => 'ஊழியர்';

  @override
  String get catTotal => 'மொத்தம்';

  @override
  String get finRevenue => 'வருவாய்';

  @override
  String get finProfit => 'லாபம்';

  @override
  String get finAssets => 'சொத்துகள்';

  @override
  String get finNetWorth => 'நிகர மதிப்பு';

  @override
  String get finEbitda => 'EBITDA';

  @override
  String get finBorrowing => 'கடன்கள்';

  @override
  String get finUnit => 'தொகை ₹ கோடியில்';

  @override
  String get actionShare => 'பகிர்';

  @override
  String get actionCheckAllotment => 'அலாட்மென்ட் பார்';

  @override
  String get actionRegistrar => 'ரெஜிஸ்ட்ரார் வெப்சைட்';

  @override
  String get seeAll => 'அனைத்தும் பார்';

  @override
  String get seeMore => 'மேலும் பார்';

  @override
  String get seeLess => 'குறைவாகப் பார்க்க';

  @override
  String get homeOpenNow => 'இப்போது திறந்துள்ளது';

  @override
  String get homeUpcoming => 'வரவிருக்கும்';

  @override
  String get homeNoneOpen => 'இன்று திறந்த வெளியீடு இல்லை';

  @override
  String get homeNoneUpcoming => 'இன்னும் அறிவிப்பு இல்லை';

  @override
  String homeNext(String name) {
    return 'அடுத்து: $name';
  }

  @override
  String get homeTopGmp => 'உயர் GMP';

  @override
  String get homeTopSubscribed => 'அதிக சந்தா';

  @override
  String get homeAllotment => 'வரவிருக்கும் அலாட்மென்ட்';

  @override
  String get allotToday => 'இன்று';

  @override
  String get allotTomorrow => 'நாளை';

  @override
  String allotInDays(int count) {
    return '$count நாட்களில்';
  }

  @override
  String get homeLiveTitle => 'நேரடி மற்றும் வரவிருக்கும்';

  @override
  String get homeListedTitle => 'சமீபத்தில் பட்டியலிடப்பட்டவை';

  @override
  String listedOn(String date) {
    return 'பட்டியல் $date';
  }

  @override
  String get labelIssuePrice => 'வெளியீட்டு விலை';

  @override
  String get labelListingGain => 'பட்டியல் லாபம்';

  @override
  String get labelListingLoss => 'பட்டியல் நஷ்டம்';

  @override
  String get ipoNotFound => 'இந்த IPO எங்கள் பட்டியலில் இல்லை.';

  @override
  String get loading => 'ஏற்றுகிறது';

  @override
  String get navNews => 'செய்திகள்';

  @override
  String get newsTitle => 'IPO செய்திகள்';

  @override
  String get newsKicker => 'நாள் முழுவதும் புதுப்பிப்பு';

  @override
  String get newsLede => 'இந்திய IPO களில் இன்று என்ன நடக்கிறது, எளிமையாக.';

  @override
  String get newsUnavailable => 'செய்திகள் இன்னும் இல்லை. விரைவில் பாருங்கள்.';

  @override
  String get newsDisclaimer =>
      'கட்டுரைகளை IPO Investor, செய்தி உண்மைகள் மற்றும் எங்கள் IPO தரவிலிருந்து எழுதுகிறது. இங்கு எதுவும் முதலீட்டு ஆலோசனை அல்ல.';

  @override
  String get newsReadStory => 'மேலும் படிக்க';

  @override
  String get newsJustNow => 'இப்போதுதான்';

  @override
  String newsMinutesAgo(int count) {
    return '$count நிமிடம் முன்';
  }

  @override
  String newsHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count மணி நேரம் முன்',
      one: '1 மணி நேரம் முன்',
    );
    return '$_temp0';
  }

  @override
  String newsDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count நாட்கள் முன்',
      one: '1 நாள் முன்',
    );
    return '$_temp0';
  }

  @override
  String get newsInTheNews => 'செய்திகளில்';

  @override
  String get newsAll => 'அனைத்தும்';

  @override
  String get newsCompanies => 'செய்திகளில் நிறுவனங்கள்';

  @override
  String get homeNewsTitle => 'சமீபத்திய செய்திகள்';

  @override
  String newsOffline(String time) {
    return 'ஆஃப்லைன். $time சேமித்த தலைப்புகள்.';
  }

  @override
  String get notifTitle => 'அறிவிப்புகள்';

  @override
  String get notifTooltip => 'செட்டிங்ஸ்';

  @override
  String get notifAlertsTitle => 'IPO அலர்ட்கள்';

  @override
  String get notifOnHere => 'இந்த போனில் இயக்கத்தில் உள்ளது.';

  @override
  String get notifPitch =>
      'ஆப்பைத் திறக்காமலேயே முக்கிய நாட்களில் அலர்ட் பெறுங்கள்.';

  @override
  String get notifUnavailable =>
      'இந்த பில்டில் அறிவிப்புகள் இன்னும் அமைக்கப்படவில்லை.';

  @override
  String get notifBlocked =>
      'IPO Investor க்கு அறிவிப்புகள் தடுக்கப்பட்டுள்ளன. போன் செட்டிங்ஸில் அனுமதித்து திரும்பி வாருங்கள்.';

  @override
  String get notifOpenSettings => 'செட்டிங்ஸைத் திற';

  @override
  String get notifAsks => 'இதை இயக்கும்போது உங்கள் போன் அனுமதி கேட்கும்.';

  @override
  String get notifNewIpo => 'புதிய IPO அறிவிப்பு';

  @override
  String get notifNewIpoHint => 'வரவிருக்கும் IPO முதலில் தெரியும்போது.';

  @override
  String get notifOpen => 'IPO திறக்கிறது';

  @override
  String get notifOpenHint => 'ஏலம் தொடங்கும் நாள்.';

  @override
  String get notifClosing => 'இன்று முடிகிறது';

  @override
  String get notifClosingHint => 'விண்ணப்பிக்க கடைசி நாள்.';

  @override
  String get notifAllotment => 'அலாட்மென்ட் தேதி';

  @override
  String get notifAllotmentHint =>
      'அலாட்மென்ட் முடிவாகும் நாள், பார்க்க லிங்குடன்.';

  @override
  String get notifListing => 'பட்டியல் தேதி';

  @override
  String get notifListingHint => 'பங்குகள் பட்டியலாகும் காலை.';

  @override
  String get notifResult => 'பட்டியல் லாபம் அல்லது நஷ்டம்';

  @override
  String get notifResultHint =>
      'தெரிந்ததும், வெளியீட்டு விலைக்கு எதிரான உண்மையான பட்டியல் விலை.';

  @override
  String get notifSavedHere => 'இந்த போனில் சேமிக்கப்பட்டது.';

  @override
  String get notifSaveFailed =>
      'சேமிக்க முடியவில்லை. இணைப்பைச் சரிபார்த்து மீண்டும் முயலுங்கள்.';

  @override
  String get notifDeviceId => 'சாதன ஐடி (உதவிக்கு)';

  @override
  String get notifView => 'பார்';

  @override
  String get notifHistoryTitle => 'சமீபத்திய அலர்ட்கள்';

  @override
  String get notifHistoryHint => 'ஆப்புக்கு அனுப்பிய கடைசி 15 அலர்ட்கள்.';

  @override
  String get notifHistoryEmpty => 'அலர்ட் எதுவும் இன்னும் அனுப்பப்படவில்லை.';

  @override
  String get notifHistoryError => 'சமீபத்திய அலர்ட்களை ஏற்ற முடியவில்லை.';

  @override
  String get notifHistoryRetry => 'மீண்டும் முயற்சி';

  @override
  String get notifHistoryTooltip => 'அறிவிப்புகள்';

  @override
  String get notifHistoryPageTitle => 'அறிவிப்புகள்';

  @override
  String get settingsTitle => 'செட்டிங்ஸ்';

  @override
  String get settingsNotifications => 'அறிவிப்புகள்';

  @override
  String get settingsAppearance => 'தோற்றம்';

  @override
  String get settingsTheme => 'தீம்';

  @override
  String get settingsThemeSystem => 'சிஸ்டம்';

  @override
  String get settingsThemeLight => 'லைட்';

  @override
  String get settingsThemeDark => 'டார்க்';

  @override
  String get settingsThemeHint =>
      'சிஸ்டம் என்றால் போனின் லைட் அல்லது டார்க் மோடைப் பின்பற்றும்.';

  @override
  String get settingsAbout => 'பற்றி';

  @override
  String get settingsVersion => 'ஆப் வெர்ஷன்';

  @override
  String get splashTagline => 'IPO தேதிகள், விலை வரம்பு, சந்தா ஓரிடத்தில்';

  @override
  String get splashChipDates => 'IPO தேதிகள்';

  @override
  String get splashChipGmp => 'விலை வரம்பு';

  @override
  String get splashChipSubscription => 'சந்தா';

  @override
  String get notifToday => 'இன்று';

  @override
  String get notifYesterday => 'நேற்று';

  @override
  String get playUpdateReady => 'அப்டேட் தயார்';

  @override
  String get playUpdateRestart => 'மறுதொடக்கம்';

  @override
  String get newsArticleDisclaimer =>
      'இந்தக் கட்டுரை தகவலுக்கு மட்டுமே, முதலீட்டு ஆலோசனை அல்ல.';

  @override
  String get newsViewIpo => 'IPO விவரங்களைப் பார்';

  @override
  String get newsArticleMissing => 'இந்தக் கட்டுரை இப்போது கிடைக்கவில்லை.';

  @override
  String get sectionApplicationSizes => 'விண்ணப்ப அளவுகள்';

  @override
  String get sectionAllotmentChance => 'அலாட்மென்ட் வாய்ப்பு';

  @override
  String get sectionDocuments => 'வெளியீட்டு ஆவணங்கள்';

  @override
  String get sectionRegistrarContact => 'ரெஜிஸ்ட்ரார் தொடர்பு';

  @override
  String get rungRetailMin => 'சில்லறை (குறைந்தபட்சம்)';

  @override
  String get rungRetailMax => 'சில்லறை (அதிகபட்சம்)';

  @override
  String get rungIndividualMin => 'தனிநபர் (குறைந்தபட்சம்)';

  @override
  String get rungShniMin => 'sHNI (குறைந்தபட்சம்)';

  @override
  String get rungShniMax => 'sHNI (அதிகபட்சம்)';

  @override
  String get rungBhniMin => 'bHNI (குறைந்தபட்சம்)';

  @override
  String get ladderLots => 'லாட்';

  @override
  String get ladderShares => 'பங்குகள்';

  @override
  String get ladderAmount => 'தொகை';

  @override
  String get ladderFoot =>
      'விலை வரம்பின் உச்சத்தில் கணக்கிடப்பட்டது. சில்லறை ₹2 லட்சம் வரை, sHNI ₹2–10 லட்சம், bHNI ₹10 லட்சத்துக்கு மேல்.';

  @override
  String get ladderFootSme =>
      'விலை வரம்பின் உச்சத்தில் கணக்கிடப்பட்டது. SME இல் தனிநபர்கள் குறைந்தபட்சம் மட்டுமே விண்ணப்பிக்கலாம்; அதற்கு மேல் HNI (sHNI ₹10 லட்சம் வரை).';

  @override
  String get catShni => 'sNII · ₹2L–₹10L';

  @override
  String get catBhni => 'bNII · ₹10L க்கு மேல்';

  @override
  String get catEmployeeShort => 'ஊழியர்';

  @override
  String get catShareholder => 'பங்குதாரர்';

  @override
  String get bookBid => 'ஏலம்';

  @override
  String get bookApplications => 'விண்ணப்பங்கள்';

  @override
  String get bookDemand => 'தேவை';

  @override
  String get bookTitle => 'பிரிவு வாரி ஏலம்';

  @override
  String bookFootNse(String at) {
    return 'NSE ஏலங்கள், $at நிலவரப்படி. sNII மற்றும் bNII NII இன் பகுதிகள். தேவை விலை வரம்பின் உச்சத்தில்.';
  }

  @override
  String bookFootAll(String at) {
    return 'NSE மற்றும் BSE ஏலங்கள், $at நிலவரப்படி. sNII மற்றும் bNII NII இன் பகுதிகள். தேவை விலை வரம்பின் உச்சத்தில்.';
  }

  @override
  String chanceOneIn(String count) {
    return 'குறைந்தது $count இல் 1';
  }

  @override
  String get chanceAll =>
      'செல்லுபடியாகும் ஒவ்வொரு விண்ணப்பத்துக்கும் பங்கு கிடைக்கும்';

  @override
  String get chanceHigh => 'அதிகம்';

  @override
  String get chanceGood => 'நன்று';

  @override
  String get chanceLow => 'குறைவு';

  @override
  String get chanceVeryLow => 'மிகக் குறைவு';

  @override
  String get chanceRetail => 'சில்லறை';

  @override
  String get chanceShni => 'sHNI';

  @override
  String get docRhp => 'ரெட் ஹெரிங் ப்ராஸ்பெக்டஸ்';

  @override
  String get docRatios => 'வெளியீட்டு விலை அடிப்படை';

  @override
  String get docAnchor => 'ஆங்கர் ஒதுக்கீடு';

  @override
  String get docForms => 'விண்ணப்பப் படிவம்';

  @override
  String get labelContact => 'தொடர்பு';

  @override
  String get labelAddress => 'முகவரி';

  @override
  String get zoneIndividual => 'தனிநபர்';

  @override
  String get zoneBhni => 'bHNI';

  @override
  String get demandShareTitle => 'பணம் எங்கே உள்ளது';

  @override
  String get demandTotal => 'மொத்த தேவை';

  @override
  String applicationsCount(String count) {
    return '$count விண்ணப்பங்கள்';
  }

  @override
  String get chanceNoteAll =>
      'குறைந்தபட்ச விண்ணப்பத்துக்கு ஒவ்வொரு பிரிவின் சந்தாவிலிருந்து கணக்கிடப்பட்டது. சிலர் ஒன்றுக்கு மேற்பட்ட லாட்டுக்கு ஏலம் எடுப்பதால் உண்மை வாய்ப்பு சற்று அதிகம்.';

  @override
  String lotsExact(String count) {
    return '$count லாட்';
  }

  @override
  String lotsRange(String from, String to) {
    return '$from–$to லாட்';
  }

  @override
  String lotsFrom(String count) {
    return '$count+ லாட்';
  }

  @override
  String get sortPrice => 'விலை (அதிகம் → குறைவு)';

  @override
  String get sortOpenDate => 'தொடக்க தேதி (சமீபத்தியது முதலில்)';

  @override
  String get sortCloseDate => 'முடிவு தேதி (சமீபத்தியது முதலில்)';

  @override
  String get sortAllotmentDate => 'அலாட்மென்ட் தேதி (சமீபத்தியது முதலில்)';

  @override
  String get sortListingDate => 'பட்டியல் தேதி (சமீபத்தியது முதலில்)';

  @override
  String get applicationsTitle => 'விண்ணப்பங்கள்';

  @override
  String applicationsUpTo(String count) {
    return '≤ $count';
  }

  @override
  String get applicationsReported => 'NSE தெரிவித்தபடி';

  @override
  String applicationsMinimum(String lots) {
    return 'சிறிய விண்ணப்பம்: $lots';
  }

  @override
  String get applicationsFoot =>
      '≤ என்பது அதிகபட்ச எண்ணிக்கை: ஏலம் எடுத்த பங்குகளை அந்தப் பிரிவின் சிறிய விண்ணப்பத்தால் வகுத்தது. அதிகம் ஏலம் எடுத்தவர் இருந்தால் உண்மை எண்ணிக்கை குறையும்.';

  @override
  String get sectionKeyIndicators => 'முக்கிய குறியீடுகள்';

  @override
  String get kpiRoe => 'ROE';

  @override
  String get kpiRoce => 'ROCE';

  @override
  String get kpiRonw => 'RoNW';

  @override
  String get kpiDebtEquity => 'கடன் / பங்கு';

  @override
  String get kpiPatMargin => 'PAT மார்ஜின்';

  @override
  String get kpiEbitdaMargin => 'EBITDA மார்ஜின்';

  @override
  String get kpiPriceToBook => 'விலை / புத்தக மதிப்பு';

  @override
  String get kpiNegative => 'எதிர்மறை';

  @override
  String get valuationTitle => 'மதிப்பீடு';

  @override
  String get valuationPre => 'வெளியீட்டுக்கு முன்';

  @override
  String get valuationPost => 'வெளியீட்டுக்குப் பின்';

  @override
  String get valuationEps => 'EPS';

  @override
  String get valuationPe => 'P/E';

  @override
  String get valuationPromoter => 'ப்ரோமோட்டர் பங்கு';

  @override
  String get valuationMarketCap => 'சந்தை மதிப்பு';

  @override
  String get peersTitle => 'பட்டியலிடப்பட்ட போட்டியாளர்கள், RHP இலிருந்து';

  @override
  String get peersPe => 'P/E';

  @override
  String get peersRonw => 'RoNW';

  @override
  String get peersEps => 'EPS';

  @override
  String get peersThisIpo => 'இந்த IPO';

  @override
  String get peersNoPe => 'RHP இல் வெளியீட்டாளருக்கு P/E இல்லை';

  @override
  String get kpiFoot =>
      'நிறுவனம் தனது வெளியீட்டு ஆவணத்தில் கூறியபடி. இவை வெளியீட்டாளரின் சொந்த எண்கள், மதிப்பீடு அல்ல.';

  @override
  String get settingsHelpTitle => 'உதவி & கருத்து';

  @override
  String get settingsRateApp => 'ஆப்பை மதிப்பிடுங்கள்';

  @override
  String get settingsRateAppSubtitle =>
      'Google Play மதிப்புரை மற்றவர்கள் எங்களைக் கண்டறிய உதவும்';

  @override
  String get settingsShareApp => 'ஆப்பைப் பகிருங்கள்';

  @override
  String get settingsShareAppSubtitle =>
      'IPO Investor ஐ நண்பருக்கு அனுப்புங்கள்';

  @override
  String settingsShareMessage(String url) {
    return 'IPO சந்தா, அலாட்மென்ட் வாய்ப்பு, பட்டியல் தேதிகளை ஒரே ஆப்பில் பாருங்கள்: $url';
  }

  @override
  String get settingsFaq => 'அடிக்கடி கேட்கப்படும் கேள்விகள்';

  @override
  String get settingsFaqSubtitle => 'சந்தா, அலாட்மென்ட் மற்றும் பல, எளிமையாக';

  @override
  String get settingsSupport => 'உதவி & ஆதரவு';

  @override
  String get settingsSupportSubtitle =>
      'தவறான எண் அல்லது சிக்கலைத் தெரிவியுங்கள்';

  @override
  String get liveTitle => 'நேரடியாகப் பாருங்கள்';

  @override
  String get livePhaseOpen => 'நேரலை';

  @override
  String get livePhasePreOpen => 'முன்-தொடக்கம்';

  @override
  String get livePhaseBefore => 'காலை 9:15 க்குத் திறக்கும்';

  @override
  String get livePhaseClosed => 'சந்தை மூடப்பட்டது';

  @override
  String get livePhaseWeekend => 'வார இறுதி விடுமுறை';

  @override
  String liveUpdated(String time) {
    return '$time நிலவரப்படி';
  }

  @override
  String liveStale(String time) {
    return 'எங்களிடம் உள்ள கடைசி விலை, $time இலிருந்து';
  }

  @override
  String get liveOpen => 'தொடக்கம்';

  @override
  String get liveHigh => 'நாளின் உச்சம்';

  @override
  String get liveLow => 'நாளின் தாழ்வு';

  @override
  String get livePrevClose => 'முந்தைய முடிவு';

  @override
  String get liveVolume => 'வால்யூம்';

  @override
  String get liveListingHigh => 'பட்டியலுக்குப் பின் உச்சம்';

  @override
  String get liveListingLow => 'பட்டியலுக்குப் பின் தாழ்வு';

  @override
  String liveVsIssue(String change, String price) {
    return 'வெளியீட்டு விலை $price உடன் $change';
  }

  @override
  String get liveRange5m => '5 நிமிடம்';

  @override
  String get liveRange15m => '15 நிமிடம்';

  @override
  String get liveRangeDaily => 'தினசரி';

  @override
  String get liveNoChart => 'பங்கு வர்த்தகமானதும் வரைபடம் தெரியும்.';

  @override
  String get liveUnavailable => 'நேரடி விலை இப்போது கிடைக்கவில்லை.';

  @override
  String get liveFoot =>
      'NSE இல் கடைசி வர்த்தக விலை. சந்தை திறந்திருக்கும்போது 30 விநாடிகளுக்கு ஒருமுறை புதுப்பிக்கும்.';

  @override
  String get settingsLanguage => 'மொழி';

  @override
  String get settingsLanguageSystem => 'போனின் மொழி';

  @override
  String get updateYourVersion => 'உங்கள் வெர்ஷன்';

  @override
  String get updateNewVersion => 'புதிய வெர்ஷன்';

  @override
  String get updatePointQuick => 'ஒரு நிமிடத்துக்கும் குறைவான நேரம்';

  @override
  String get updatePointSafe =>
      'உங்கள் அலர்ட்களும் செட்டிங்ஸும் அப்படியே இருக்கும்';

  @override
  String get updatePointFree => 'Google Play-இல் இலவசம்';

  @override
  String get playUpdateReadyMessage =>
      'இன்ஸ்டால் முடிக்க ரீஸ்டார்ட் செய்யுங்கள்.';

  @override
  String get adLabel => 'விளம்பரம்';

  @override
  String get adChoices => 'விளம்பர விருப்பங்கள்';

  @override
  String get adTesterOn => 'இந்த ஃபோனில் சோதனை விளம்பரங்கள் இயக்கத்தில் உள்ளன';

  @override
  String get adTesterOff =>
      'இந்த ஃபோனில் சோதனை விளம்பரங்கள் நிறுத்தப்பட்டுள்ளன';
}
