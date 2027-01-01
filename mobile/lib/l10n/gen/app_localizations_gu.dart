// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Gujarati (`gu`).
class AppLocalizationsGu extends AppLocalizations {
  AppLocalizationsGu([String locale = 'gu']) : super(locale);

  @override
  String get appTitle => 'IPO Investor';

  @override
  String get retry => 'ફરી પ્રયાસ કરો';

  @override
  String get close => 'બંધ કરો';

  @override
  String get later => 'પછી';

  @override
  String get next => 'આગળ';

  @override
  String get skip => 'છોડો';

  @override
  String get getStarted => 'શરૂ કરો';

  @override
  String get goHome => 'હોમ પર જાઓ';

  @override
  String get openInBrowser => 'બ્રાઉઝરમાં ખોલો';

  @override
  String get maintenanceTitle => 'થોડીવારમાં પાછા';

  @override
  String get maintenanceMessage =>
      'અમે IPO Investor અપડેટ કરી રહ્યા છીએ. થોડીવાર પછી ફરી જુઓ.';

  @override
  String get forceUpdateTitle => 'અપડેટ જરૂરી છે';

  @override
  String get forceUpdateMessage =>
      'આ વર્ઝન હવે સપોર્ટેડ નથી. IPO ટ્રેક કરતા રહેવા અપડેટ કરો.';

  @override
  String get updateNow => 'હમણાં અપડેટ કરો';

  @override
  String get softUpdateTitle => 'અપડેટ ઉપલબ્ધ છે';

  @override
  String softUpdateMessage(String version) {
    return 'વર્ઝન $version તૈયાર છે, સુધારાઓ સાથે.';
  }

  @override
  String get notFoundTitle => 'પેજ મળ્યું નથી';

  @override
  String get notFoundMessage => 'આ લિંક એપમાં કંઈ ખોલતી નથી.';

  @override
  String get homeGreeting => 'આજના IPO';

  @override
  String get quickLinksTitle => 'જુઓ';

  @override
  String get quickLinkIpos => 'બધા IPO';

  @override
  String get quickLinkIposHint => 'સબ્સ્ક્રિપ્શન, પ્રાઇસ બેન્ડ અને તારીખો';

  @override
  String get quickLinkAllotment => 'એલોટમેન્ટ';

  @override
  String get quickLinkAllotmentHint => 'તમારા PAN નું સ્ટેટસ જુઓ';

  @override
  String get quickLinkNews => 'સમાચાર';

  @override
  String get quickLinkNewsHint => 'ફાઇલિંગ અને લિસ્ટિંગ';

  @override
  String get staleConfig =>
      'સેવ કરેલી માહિતી દેખાય છે. રિફ્રેશ કરવા નીચે ખેંચો.';

  @override
  String get errorNetwork => 'ઇન્ટરનેટ નથી. કનેક્શન તપાસીને ફરી પ્રયાસ કરો.';

  @override
  String get errorServer =>
      'સર્વરે યોગ્ય જવાબ આપ્યો નથી. થોડીવાર પછી પ્રયાસ કરો.';

  @override
  String get errorGeneric => 'કંઈક ગડબડ થઈ. ફરી પ્રયાસ કરો.';

  @override
  String get onboardingTitle1 => 'દરેક IPO, એક જગ્યાએ';

  @override
  String get onboardingBody1 =>
      'મેઇનબોર્ડ અને SME ઇશ્યૂ — તારીખો, પ્રાઇસ બેન્ડ અને લોટ સાઇઝ સાથે.';

  @override
  String get onboardingTitle2 => 'લાઇવ સબ્સ્ક્રિપ્શન';

  @override
  String get onboardingBody2 => 'લાઇવ સબ્સ્ક્રિપ્શન, આખો દિવસ અપડેટ.';

  @override
  String get onboardingTitle3 => 'એક ટેપમાં એલોટમેન્ટ';

  @override
  String get onboardingBody3 =>
      'તમારા PAN એકવાર સેવ કરો અને દરેક એલોટમેન્ટ એપમાંથી જુઓ.';

  @override
  String bannerLabel(String title, int index, int count) {
    return '$title. બેનર $index / $count.';
  }

  @override
  String get logoLabel => 'IPO Investor લોગો';

  @override
  String get navHome => 'હોમ';

  @override
  String get navIpos => 'IPO';

  @override
  String get iposTitle => 'IPO';

  @override
  String get searchHint => 'નામ, સિમ્બોલ કે પ્રાઇસ શોધો';

  @override
  String get filterAll => 'બધા';

  @override
  String get statusOpen => 'ખુલ્લા';

  @override
  String get statusLive => 'લાઇવ';

  @override
  String get statusUpcoming => 'આવનારા';

  @override
  String get statusAllotment => 'એલોટમેન્ટ';

  @override
  String get statusClosed => 'બંધ';

  @override
  String get statusListed => 'લિસ્ટેડ';

  @override
  String get boardAll => 'બધા બોર્ડ';

  @override
  String get boardMainboard => 'મેઇનબોર્ડ';

  @override
  String get boardSme => 'SME';

  @override
  String get sortLabel => 'ક્રમ';

  @override
  String get sortLive => 'લાઇવ ઇશ્યૂ પહેલા';

  @override
  String get sortGmp => 'GMP (વધુથી ઓછું)';

  @override
  String get sortGmpPercent => 'GMP % (વધુથી ઓછું)';

  @override
  String get sortSubscription => 'સબ્સ્ક્રિપ્શન (વધુથી ઓછું)';

  @override
  String get sortClosingSoon => 'સૌથી જલ્દી પહેલા (કાઉન્ટડાઉન)';

  @override
  String get sortIssueSize => 'ઇશ્યૂ સાઇઝ (મોટાથી નાનું)';

  @override
  String get sortMinInvestment => 'ન્યૂનતમ રોકાણ (ઓછાથી વધુ)';

  @override
  String get sortName => 'કંપની (A → Z)';

  @override
  String get hotGmp => 'ઊંચું GMP';

  @override
  String get hotMostSubscribed => 'સૌથી વધુ સબ્સ્ક્રાઇબ્ડ';

  @override
  String get settingsPrivacy => 'પ્રાઇવસી અને ડેટા';

  @override
  String get deleteDataTitle => 'એકાઉન્ટ અને ડેટા કાઢી નાખો';

  @override
  String get deleteDataSubtitle => 'અમારી પાસે તમારો જે ડેટા છે તે કાઢી નાખો';

  @override
  String get settingsPrivacyPolicy => 'પ્રાઇવસી પોલિસી';

  @override
  String get settingsPrivacyPolicySubtitle =>
      'અમે તમારો ડેટા કેવી રીતે સંભાળીએ છીએ';

  @override
  String get settingsTerms => 'નિયમો અને શરતો';

  @override
  String get settingsTermsSubtitle => 'IPO Investor વાપરવાના નિયમો';

  @override
  String get deleteDataIntro =>
      'આ એપ સાઇન-ઇન માંગતી નથી, તેથી તેનું પોતાનું કોઈ એકાઉન્ટ નથી. અમારા સર્વર પર તે ફક્ત આ ફોનનું નોટિફિકેશન રજિસ્ટ્રેશન રાખે છે.';

  @override
  String get deleteDeviceTitle => 'આ ફોન';

  @override
  String get deleteDeviceBody =>
      'તમારો પુશ ટોકન અને એલર્ટની પસંદગી. તે કાઢી નાખતાં જ આ ફોન પર IPO એલર્ટ બંધ થઈ જશે. પછી તમે એલર્ટ ફરી ચાલુ કરી શકો છો.';

  @override
  String get deleteDeviceAction => 'આ ફોનનો ડેટા કાઢી નાખો';

  @override
  String get deleteDeviceConfirmTitle => 'આ ફોનનો ડેટા કાઢી નાખીએ?';

  @override
  String get deleteDeviceConfirmBody =>
      'તમારું નોટિફિકેશન રજિસ્ટ્રેશન અને એલર્ટની પસંદગી અમારા સર્વર અને આ ફોનમાંથી કાઢી નાખવામાં આવશે. આને પાછું લાવી શકાતું નથી.';

  @override
  String get deleteDeviceConfirmAction => 'કાઢી નાખો';

  @override
  String get deleteDeviceDone => 'કાઢી નાખ્યું';

  @override
  String get deleteAccountTitle => 'વેબસાઇટ એકાઉન્ટ';

  @override
  String get deleteAccountBody =>
      'જો તમે investor.socialriser.com પર સાઇન-ઇન કર્યું હોય, તો તમારું એકાઉન્ટ, સેવ કરેલા PAN અને એલોટમેન્ટ હિસ્ટ્રી ત્યાં જ રાખેલા છે. તેમને વેબસાઇટ પર તમારા એકાઉન્ટ પેજ પરથી કાઢી નાખો.';

  @override
  String get deleteAccountAction => 'એકાઉન્ટ ડિલીટ પેજ ખોલો';

  @override
  String get cancel => 'રદ કરો';

  @override
  String get filtersButton => 'ફિલ્ટર';

  @override
  String filtersActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ફિલ્ટર લાગુ',
      one: '1 ફિલ્ટર લાગુ',
    );
    return '$_temp0';
  }

  @override
  String get filtersClose => 'ફિલ્ટર બંધ કરો';

  @override
  String get filterPeriod => 'સમયગાળો';

  @override
  String get periodAll => 'બધો સમય';

  @override
  String get periodThisWeek => 'આ અઠવાડિયે';

  @override
  String get periodLastWeek => 'ગયા અઠવાડિયે';

  @override
  String get periodThisMonth => 'આ મહિને';

  @override
  String get periodLastMonth => 'ગયા મહિને';

  @override
  String get filterStatus => 'સ્થિતિ';

  @override
  String get filterPickMany => 'ગમે તેટલા પસંદ કરો';

  @override
  String get filterBoard => 'બોર્ડ';

  @override
  String get filterTiming => 'સમય';

  @override
  String get closingToday => 'આજે બંધ થતા';

  @override
  String get filterReset => 'રીસેટ';

  @override
  String filterShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count IPO બતાવો',
      one: '1 IPO બતાવો',
      zero: 'કોઈ IPO મળ્યો નથી',
    );
    return '$_temp0';
  }

  @override
  String filterSummary(int shown, int total) {
    return '$total માંથી $shown IPO';
  }

  @override
  String filterRemove(String name) {
    return '$name કાઢી નાખો';
  }

  @override
  String get noMatches => 'આ ફિલ્ટરથી કોઈ IPO મળ્યો નથી.';

  @override
  String get clearFilters => 'ફિલ્ટર હટાવો';

  @override
  String get emptyList => 'હજી બતાવવા માટે કોઈ IPO નથી.';

  @override
  String offlineList(String time) {
    return 'ઑફલાઇન. $time ની સેવ કરેલી યાદી દેખાય છે.';
  }

  @override
  String get opensToday => 'આજે ખુલશે';

  @override
  String get opensTomorrow => 'આવતીકાલે ખુલશે';

  @override
  String opensInDays(int count) {
    return '$count દિવસમાં ખુલશે';
  }

  @override
  String get lastDay => 'છેલ્લો દિવસ';

  @override
  String get ringToOpen => 'ખુલવામાં';

  @override
  String get ringToList => 'લિસ્ટિંગમાં';

  @override
  String get splitFresh => 'ફ્રેશ';

  @override
  String get splitOfs => 'OFS';

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count દિવસ બાકી',
      one: '1 દિવસ બાકી',
    );
    return '$_temp0';
  }

  @override
  String get listsToday => 'આજે લિસ્ટિંગ';

  @override
  String get listsTomorrow => 'આવતીકાલે લિસ્ટિંગ';

  @override
  String listsInDays(int count) {
    return '$count દિવસમાં લિસ્ટિંગ';
  }

  @override
  String get labelGmp => 'GMP';

  @override
  String get labelSubscription => 'સબ્સ્ક્રિપ્શન';

  @override
  String get labelPriceBand => 'પ્રાઇસ બેન્ડ';

  @override
  String get labelIssueSize => 'ઇશ્યૂ સાઇઝ';

  @override
  String get labelLotSize => 'લોટ સાઇઝ';

  @override
  String get labelMinInvestment => 'ન્યૂનતમ રોકાણ';

  @override
  String get labelEstListing => 'અંદાજિત લિસ્ટિંગ';

  @override
  String get labelListedAt => 'લિસ્ટિંગ પ્રાઇસ';

  @override
  String get labelFaceValue => 'ફેસ વેલ્યુ';

  @override
  String get labelRegistrar => 'રજિસ્ટ્રાર';

  @override
  String get labelListingAt => 'લિસ્ટિંગ';

  @override
  String get labelFreshIssue => 'ફ્રેશ ઇશ્યૂ';

  @override
  String get labelOfferForSale => 'ઑફર ફોર સેલ';

  @override
  String get labelIssueType => 'ઇશ્યૂ ટાઇપ';

  @override
  String get labelSector => 'સેક્ટર';

  @override
  String get labelPromoters => 'પ્રમોટર';

  @override
  String shareCount(String count) {
    return '$count શેર';
  }

  @override
  String minLotsNote(int lots, String shares) {
    String _temp0 = intl.Intl.pluralLogic(
      lots,
      locale: localeName,
      other: '$lots લોટ',
      one: '1 લોટ',
    );
    return '$_temp0 · $shares શેર';
  }

  @override
  String get sectionIssueDetails => 'ઇશ્યૂની વિગતો';

  @override
  String get sectionTimetable => 'સમય-સારણી';

  @override
  String get sectionGmpHistory => 'GMP ઇતિહાસ';

  @override
  String get sectionSubscription => 'સબ્સ્ક્રિપ્શન';

  @override
  String get sectionFinancials => 'નાણાકીય આંકડા';

  @override
  String sectionAbout(String name) {
    return '$name વિશે';
  }

  @override
  String get sectionStrengths => 'મજબૂત પાસાં';

  @override
  String get sectionRisks => 'જોખમ';

  @override
  String get sectionLeadManagers => 'લીડ મેનેજર';

  @override
  String get stepOpen => 'ખુલવું';

  @override
  String get stepClose => 'બંધ';

  @override
  String get stepAllotment => 'એલોટમેન્ટ';

  @override
  String get stepRefunds => 'રિફંડ';

  @override
  String get stepDemat => 'ડીમેટ ક્રેડિટ';

  @override
  String get stepListing => 'લિસ્ટિંગ';

  @override
  String get datesTba => 'તારીખો હજી જાહેર થઈ નથી.';

  @override
  String get gmpEmpty => 'હજી કોઈ GMP નોંધાયું નથી.';

  @override
  String get gmpDisclaimer =>
      'GMP બિનસત્તાવાર છે અને ફક્ત સંકેત આપે છે. તે લિસ્ટિંગ પ્રાઇસની ખાતરી નથી.';

  @override
  String gmpChartLabel(int count, String first, String last) {
    return 'GMP ચાર્ટ, $count દિવસ. પહેલું ₹$first, તાજું ₹$last.';
  }

  @override
  String gmpUpdated(String time) {
    return '$time એ અપડેટ';
  }

  @override
  String gmpSinceYesterday(String delta) {
    return 'ગઈકાલથી $delta';
  }

  @override
  String get subscriptionEmpty =>
      'બિડિંગ શરૂ થતાં સબ્સ્ક્રિપ્શનના આંકડા દેખાશે.';

  @override
  String get catQib => 'QIB';

  @override
  String get catNii => 'NII / HNI';

  @override
  String get catRetail => 'રિટેલ';

  @override
  String get catEmployee => 'કર્મચારી';

  @override
  String get catTotal => 'કુલ';

  @override
  String get finRevenue => 'આવક';

  @override
  String get finProfit => 'નફો';

  @override
  String get finAssets => 'સંપત્તિ';

  @override
  String get finNetWorth => 'નેટ વર્થ';

  @override
  String get finEbitda => 'EBITDA';

  @override
  String get finBorrowing => 'ઉધાર';

  @override
  String get finUnit => 'આંકડા ₹ કરોડમાં';

  @override
  String get actionShare => 'શેર કરો';

  @override
  String get actionCheckAllotment => 'એલોટમેન્ટ જુઓ';

  @override
  String get actionRegistrar => 'રજિસ્ટ્રાર વેબસાઇટ';

  @override
  String get seeAll => 'બધા જુઓ';

  @override
  String get seeMore => 'વધુ જુઓ';

  @override
  String get seeLess => 'ઓછું જુઓ';

  @override
  String get homeOpenNow => 'હમણાં ખુલ્લા';

  @override
  String get homeUpcoming => 'આવનારા';

  @override
  String get homeNoneOpen => 'આજે કોઈ ઇશ્યૂ ખુલ્લો નથી';

  @override
  String get homeNoneUpcoming => 'હજી કંઈ જાહેર થયું નથી';

  @override
  String homeNext(String name) {
    return 'આગળ: $name';
  }

  @override
  String get homeTopGmp => 'ટોપ GMP';

  @override
  String get homeTopSubscribed => 'સૌથી વધુ સબ્સ્ક્રાઇબ્ડ';

  @override
  String get homeAllotment => 'આવનારા એલોટમેન્ટ';

  @override
  String get allotToday => 'આજે';

  @override
  String get allotTomorrow => 'આવતીકાલે';

  @override
  String allotInDays(int count) {
    return '$count દિવસમાં';
  }

  @override
  String get homeLiveTitle => 'લાઇવ અને આવનારા';

  @override
  String get homeListedTitle => 'તાજેતરમાં લિસ્ટેડ';

  @override
  String listedOn(String date) {
    return 'લિસ્ટિંગ $date';
  }

  @override
  String get labelIssuePrice => 'ઇશ્યૂ પ્રાઇસ';

  @override
  String get labelListingGain => 'લિસ્ટિંગ ગેઇન';

  @override
  String get labelListingLoss => 'લિસ્ટિંગ લોસ';

  @override
  String get ipoNotFound => 'આ IPO અમારી યાદીમાં નથી.';

  @override
  String get loading => 'લોડ થઈ રહ્યું છે';

  @override
  String get navNews => 'સમાચાર';

  @override
  String get newsTitle => 'IPO સમાચાર';

  @override
  String get newsKicker => 'આખો દિવસ અપડેટ';

  @override
  String get newsLede => 'ભારતીય IPOમાં આજે શું થઈ રહ્યું છે, સરળ શબ્દોમાં.';

  @override
  String get newsUnavailable => 'હજી કોઈ સમાચાર નથી. થોડીવાર પછી જુઓ.';

  @override
  String get newsDisclaimer =>
      'આ લેખો IPO Investor એ નોંધાયેલા તથ્યો અને અમારા પોતાના IPO ડેટા પરથી લખ્યા છે. અહીં કંઈ પણ રોકાણ સલાહ નથી.';

  @override
  String get newsReadStory => 'વધુ વાંચો';

  @override
  String get newsJustNow => 'હમણાં જ';

  @override
  String newsMinutesAgo(int count) {
    return '$count મિનિટ પહેલા';
  }

  @override
  String newsHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count કલાક પહેલા',
      one: '1 કલાક પહેલા',
    );
    return '$_temp0';
  }

  @override
  String newsDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count દિવસ પહેલા',
      one: '1 દિવસ પહેલા',
    );
    return '$_temp0';
  }

  @override
  String get newsInTheNews => 'સમાચારમાં';

  @override
  String get newsAll => 'બધા';

  @override
  String get newsCompanies => 'સમાચારમાં કંપનીઓ';

  @override
  String get homeNewsTitle => 'તાજા સમાચાર';

  @override
  String newsOffline(String time) {
    return 'ઑફલાઇન. $time ની સેવ કરેલી હેડલાઇન્સ દેખાય છે.';
  }

  @override
  String get notifTitle => 'નોટિફિકેશન';

  @override
  String get notifTooltip => 'સેટિંગ્સ';

  @override
  String get notifAlertsTitle => 'IPO એલર્ટ';

  @override
  String get notifOnHere => 'આ ફોન પર ચાલુ.';

  @override
  String get notifPitch => 'મહત્વના દિવસોએ એલર્ટ મેળવો, એપ ખોલ્યા વિના.';

  @override
  String get notifUnavailable => 'આ બિલ્ડમાં નોટિફિકેશન હજી સેટ નથી.';

  @override
  String get notifBlocked =>
      'IPO Investor માટે નોટિફિકેશન બંધ છે. ફોનના સેટિંગ્સમાં ચાલુ કરો, પછી પાછા આવો.';

  @override
  String get notifOpenSettings => 'સેટિંગ્સ ખોલો';

  @override
  String get notifAsks => 'ચાલુ કરતાં ફોન પરવાનગી માંગશે.';

  @override
  String get notifNewIpo => 'નવો IPO જાહેર';

  @override
  String get notifNewIpoHint => 'જ્યારે કોઈ આવનારો IPO પહેલીવાર દેખાય.';

  @override
  String get notifOpen => 'IPO ખુલવો';

  @override
  String get notifOpenHint => 'બિડિંગ શરૂ થવાનો દિવસ.';

  @override
  String get notifClosing => 'આજે બંધ';

  @override
  String get notifClosingHint => 'અરજી કરવાનો છેલ્લો દિવસ.';

  @override
  String get notifAllotment => 'એલોટમેન્ટની તારીખ';

  @override
  String get notifAllotmentHint =>
      'એલોટમેન્ટ નક્કી થવાનો દિવસ, સ્ટેટસ જોવાની લિંક સાથે.';

  @override
  String get notifListing => 'લિસ્ટિંગની તારીખ';

  @override
  String get notifListingHint => 'જે સવારે શેર લિસ્ટ થાય.';

  @override
  String get notifResult => 'લિસ્ટિંગ ગેઇન કે લોસ';

  @override
  String get notifResultHint =>
      'અસલી લિસ્ટિંગ પ્રાઇસ વિરુદ્ધ ઇશ્યૂ પ્રાઇસ, ખબર પડતાં જ.';

  @override
  String get notifSavedHere => 'આ ફોન પર સેવ.';

  @override
  String get notifSaveFailed =>
      'સેવ થયું નહીં. કનેક્શન તપાસીને ફરી પ્રયાસ કરો.';

  @override
  String get notifDeviceId => 'ડિવાઇસ ID (સપોર્ટ માટે)';

  @override
  String get notifView => 'જુઓ';

  @override
  String get notifHistoryTitle => 'તાજેતરના એલર્ટ';

  @override
  String get notifHistoryHint => 'એપ પર મોકલાયેલા છેલ્લા 15 એલર્ટ.';

  @override
  String get notifHistoryEmpty => 'હજી સુધી કોઈ એલર્ટ મોકલાયું નથી.';

  @override
  String get notifHistoryError => 'તાજેતરના એલર્ટ લોડ થઈ શક્યા નથી.';

  @override
  String get notifHistoryRetry => 'ફરી પ્રયાસ કરો';

  @override
  String get notifHistoryTooltip => 'નોટિફિકેશન';

  @override
  String get notifHistoryPageTitle => 'નોટિફિકેશન';

  @override
  String get settingsTitle => 'સેટિંગ્સ';

  @override
  String get settingsNotifications => 'નોટિફિકેશન';

  @override
  String get settingsAppearance => 'દેખાવ';

  @override
  String get settingsTheme => 'થીમ';

  @override
  String get settingsThemeSystem => 'સિસ્ટમ';

  @override
  String get settingsThemeLight => 'લાઇટ';

  @override
  String get settingsThemeDark => 'ડાર્ક';

  @override
  String get settingsThemeHint =>
      'સિસ્ટમ તમારા ફોનના લાઇટ કે ડાર્ક મોડ પ્રમાણે ચાલે છે.';

  @override
  String get settingsAbout => 'એપ વિશે';

  @override
  String get settingsVersion => 'એપ વર્ઝન';

  @override
  String get splashTagline =>
      'IPO તારીખો, પ્રાઇસ બેન્ડ અને સબ્સ્ક્રિપ્શન એક જગ્યાએ';

  @override
  String get splashChipDates => 'IPO તારીખો';

  @override
  String get splashChipGmp => 'પ્રાઇસ બેન્ડ';

  @override
  String get splashChipSubscription => 'સબ્સ્ક્રિપ્શન';

  @override
  String get notifToday => 'આજે';

  @override
  String get notifYesterday => 'ગઈકાલે';

  @override
  String get playUpdateReady => 'અપડેટ તૈયાર છે';

  @override
  String get playUpdateRestart => 'રીસ્ટાર્ટ કરો';

  @override
  String get newsArticleDisclaimer =>
      'આ લેખ ફક્ત માહિતી માટે છે, રોકાણ સલાહ નથી.';

  @override
  String get newsViewIpo => 'IPOની પૂરી વિગતો જુઓ';

  @override
  String get newsArticleMissing => 'આ લેખ હમણાં ઉપલબ્ધ નથી.';

  @override
  String get sectionApplicationSizes => 'અરજીનું કદ';

  @override
  String get sectionAllotmentChance => 'એલોટમેન્ટની શક્યતા';

  @override
  String get sectionDocuments => 'ઑફર દસ્તાવેજો';

  @override
  String get sectionRegistrarContact => 'રજિસ્ટ્રાર સંપર્ક';

  @override
  String get rungRetailMin => 'રિટેલ (ન્યૂનતમ)';

  @override
  String get rungRetailMax => 'રિટેલ (મહત્તમ)';

  @override
  String get rungIndividualMin => 'વ્યક્તિગત (ન્યૂનતમ)';

  @override
  String get rungShniMin => 'sHNI (ન્યૂનતમ)';

  @override
  String get rungShniMax => 'sHNI (મહત્તમ)';

  @override
  String get rungBhniMin => 'bHNI (ન્યૂનતમ)';

  @override
  String get ladderLots => 'લોટ';

  @override
  String get ladderShares => 'શેર';

  @override
  String get ladderAmount => 'રકમ';

  @override
  String get ladderFoot =>
      'પ્રાઇસ બેન્ડના ઉપરના ભાવે. રિટેલ ₹2 લાખ સુધી, sHNI ₹2–10 લાખ, bHNI ₹10 લાખથી ઉપર.';

  @override
  String get ladderFootSme =>
      'પ્રાઇસ બેન્ડના ઉપરના ભાવે. SME માં વ્યક્તિગત રોકાણકારો ફક્ત ન્યૂનતમ માટે અરજી કરે છે; તેનાથી મોટી અરજી HNI છે (sHNI ₹10 લાખ સુધી).';

  @override
  String get catShni => 'sNII · ₹2L–₹10L';

  @override
  String get catBhni => 'bNII · ₹10Lથી ઉપર';

  @override
  String get catEmployeeShort => 'કર્મચારી';

  @override
  String get catShareholder => 'શેરધારક';

  @override
  String get bookBid => 'બિડ';

  @override
  String get bookApplications => 'અરજીઓ';

  @override
  String get bookDemand => 'માંગ';

  @override
  String get bookTitle => 'કેટેગરી પ્રમાણે બિડ';

  @override
  String bookFootNse(String at) {
    return 'NSE પર બિડ, $at સુધી. sNII અને bNII, NII નો ભાગ છે. માંગ પ્રાઇસ બેન્ડના ઉપરના ભાવે.';
  }

  @override
  String bookFootAll(String at) {
    return 'NSE અને BSE પર કુલ બિડ, $at સુધી. sNII અને bNII, NII નો ભાગ છે. માંગ પ્રાઇસ બેન્ડના ઉપરના ભાવે.';
  }

  @override
  String chanceOneIn(String count) {
    return 'ઓછામાં ઓછું $count માંથી 1';
  }

  @override
  String get chanceAll => 'દરેક માન્ય અરજીને શેર મળવા જોઈએ';

  @override
  String get chanceHigh => 'વધુ';

  @override
  String get chanceGood => 'સારી';

  @override
  String get chanceLow => 'ઓછી';

  @override
  String get chanceVeryLow => 'ખૂબ ઓછી';

  @override
  String get chanceRetail => 'રિટેલ';

  @override
  String get chanceShni => 'sHNI';

  @override
  String get docRhp => 'રેડ હેરિંગ પ્રોસ્પેક્ટસ';

  @override
  String get docRatios => 'ઇશ્યૂ પ્રાઇસનો આધાર';

  @override
  String get docAnchor => 'એન્કર એલોટમેન્ટ';

  @override
  String get docForms => 'અરજી ફોર્મ';

  @override
  String get labelContact => 'સંપર્ક';

  @override
  String get labelAddress => 'સરનામું';

  @override
  String get zoneIndividual => 'વ્યક્તિગત';

  @override
  String get zoneBhni => 'bHNI';

  @override
  String get demandShareTitle => 'પૈસા ક્યાં લાગ્યા';

  @override
  String get demandTotal => 'કુલ માંગ';

  @override
  String applicationsCount(String count) {
    return '$count અરજીઓ';
  }

  @override
  String get chanceNoteAll =>
      'દરેક કેટેગરીના સબ્સ્ક્રિપ્શન પરથી, ન્યૂનતમ અરજી માટે. અસલી શક્યતા થોડી સારી છે, કારણ કે કેટલાક અરજદારો એક કરતાં વધુ લોટ માટે બિડ કરે છે.';

  @override
  String lotsExact(String count) {
    return '$count લોટ';
  }

  @override
  String lotsRange(String from, String to) {
    return '$from–$to લોટ';
  }

  @override
  String lotsFrom(String count) {
    return '$count+ લોટ';
  }

  @override
  String get sortPrice => 'કિંમત (વધુ → ઓછી)';

  @override
  String get sortOpenDate => 'ખુલવાની તારીખ (નવી પહેલા)';

  @override
  String get sortCloseDate => 'બંધ થવાની તારીખ (નવી પહેલા)';

  @override
  String get sortAllotmentDate => 'એલોટમેન્ટની તારીખ (નવી પહેલા)';

  @override
  String get sortListingDate => 'લિસ્ટિંગની તારીખ (નવી પહેલા)';

  @override
  String get applicationsTitle => 'અરજીઓ';

  @override
  String applicationsUpTo(String count) {
    return '≤ $count';
  }

  @override
  String get applicationsReported => 'NSE મુજબ';

  @override
  String applicationsMinimum(String lots) {
    return 'સૌથી નાની અરજી: $lots';
  }

  @override
  String get applicationsFoot =>
      '≤ નો અર્થ વધુમાં વધુ: બિડના શેરને તે કેટેગરીની સૌથી નાની અરજીથી ભાગીને. જેણે વધુ બિડ કરી હોય, તેનાથી અસલી સંખ્યા ઓછી થાય છે.';

  @override
  String get sectionKeyIndicators => 'મુખ્ય સૂચકાંકો';

  @override
  String get kpiRoe => 'ROE';

  @override
  String get kpiRoce => 'ROCE';

  @override
  String get kpiRonw => 'RoNW';

  @override
  String get kpiDebtEquity => 'દેવું / ઇક્વિટી';

  @override
  String get kpiPatMargin => 'PAT માર્જિન';

  @override
  String get kpiEbitdaMargin => 'EBITDA માર્જિન';

  @override
  String get kpiPriceToBook => 'પ્રાઇસ ટુ બુક';

  @override
  String get kpiNegative => 'નેગેટિવ';

  @override
  String get valuationTitle => 'વેલ્યુએશન';

  @override
  String get valuationPre => 'ઇશ્યૂ પહેલા';

  @override
  String get valuationPost => 'ઇશ્યૂ પછી';

  @override
  String get valuationEps => 'EPS';

  @override
  String get valuationPe => 'P/E';

  @override
  String get valuationPromoter => 'પ્રમોટર હિસ્સો';

  @override
  String get valuationMarketCap => 'માર્કેટ કેપ';

  @override
  String get peersTitle => 'લિસ્ટેડ સ્પર્ધકો, RHP પરથી';

  @override
  String get peersPe => 'P/E';

  @override
  String get peersRonw => 'RoNW';

  @override
  String get peersEps => 'EPS';

  @override
  String get peersThisIpo => 'આ IPO';

  @override
  String get peersNoPe => 'RHP માં ઇશ્યુઅરનો P/E નથી';

  @override
  String get kpiFoot =>
      'કંપનીના ઑફર ડોક્યુમેન્ટ મુજબ. આ કંપનીના પોતાના આંકડા છે, અમારી રેટિંગ નથી.';

  @override
  String get settingsHelpTitle => 'મદદ અને સૂચનો';

  @override
  String get settingsRateApp => 'એપને રેટ કરો';

  @override
  String get settingsRateAppSubtitle =>
      'Google Play પર રિવ્યૂથી બીજાને અમે મળી શકીએ';

  @override
  String get settingsShareApp => 'એપ શેર કરો';

  @override
  String get settingsShareAppSubtitle => 'IPO Investor કોઈ મિત્રને મોકલો';

  @override
  String settingsShareMessage(String url) {
    return 'IPO નું સબ્સ્ક્રિપ્શન, એલોટમેન્ટની શક્યતા અને લિસ્ટિંગની તારીખો એક એપમાં: $url';
  }

  @override
  String get settingsFaq => 'સવાલ-જવાબ (FAQ)';

  @override
  String get settingsFaqSubtitle =>
      'સબ્સ્ક્રિપ્શન, એલોટમેન્ટ અને ઘણું બધું, સરળ ભાષામાં';

  @override
  String get settingsSupport => 'મદદ અને સપોર્ટ';

  @override
  String get settingsSupportSubtitle => 'ખોટો આંકડો કે કોઈ સમસ્યા જણાવો';

  @override
  String get liveTitle => 'લાઇવ જુઓ';

  @override
  String get livePhaseOpen => 'લાઇવ';

  @override
  String get livePhasePreOpen => 'પ્રી-ઓપન';

  @override
  String get livePhaseBefore => 'સવારે 9:15 વાગ્યે ખુલશે';

  @override
  String get livePhaseClosed => 'બજાર બંધ';

  @override
  String get livePhaseWeekend => 'વીકએન્ડ પર બંધ';

  @override
  String liveUpdated(String time) {
    return '$time સુધી';
  }

  @override
  String liveStale(String time) {
    return 'અમારી પાસે છેલ્લી કિંમત, $time ની';
  }

  @override
  String get liveOpen => 'ઓપન';

  @override
  String get liveHigh => 'દિવસનો હાઈ';

  @override
  String get liveLow => 'દિવસનો લો';

  @override
  String get livePrevClose => 'પાછલો ક્લોઝ';

  @override
  String get liveVolume => 'વોલ્યુમ';

  @override
  String get liveListingHigh => 'લિસ્ટિંગ પછીનો હાઈ';

  @override
  String get liveListingLow => 'લિસ્ટિંગ પછીનો લો';

  @override
  String liveVsIssue(String change, String price) {
    return 'ઇશ્યૂ પ્રાઇસ $price થી $change';
  }

  @override
  String get liveRange5m => '5 મિનિટ';

  @override
  String get liveRange15m => '15 મિનિટ';

  @override
  String get liveRangeDaily => 'રોજ';

  @override
  String get liveNoChart => 'શેરમાં ટ્રેડિંગ થતાં જ ચાર્ટ દેખાશે.';

  @override
  String get liveUnavailable => 'લાઇવ કિંમત હમણાં ઉપલબ્ધ નથી.';

  @override
  String get liveFoot =>
      'NSE પર છેલ્લી ટ્રેડ થયેલી કિંમત. બજાર ખુલ્લું હોય ત્યારે દર 30 સેકન્ડે અપડેટ થાય છે.';

  @override
  String get settingsLanguage => 'ભાષા';

  @override
  String get settingsLanguageSystem => 'ફોનની ભાષા';

  @override
  String get updateYourVersion => 'તમારું વર્ઝન';

  @override
  String get updateNewVersion => 'નવું વર્ઝન';

  @override
  String get updatePointQuick => 'એક મિનિટથી ઓછો સમય લાગે છે';

  @override
  String get updatePointSafe => 'તમારા એલર્ટ અને સેટિંગ્સ એમ જ રહેશે';

  @override
  String get updatePointFree => 'Google Play પર મફત';

  @override
  String get playUpdateReadyMessage => 'ઇન્સ્ટોલ પૂરું કરવા રીસ્ટાર્ટ કરો.';

  @override
  String get adLabel => 'જાહેરાત';

  @override
  String get adChoices => 'જાહેરાતના વિકલ્પો';

  @override
  String get adTesterOn => 'આ ફોન પર ટેસ્ટ જાહેરાતો ચાલુ છે';

  @override
  String get adTesterOff => 'આ ફોન પર ટેસ્ટ જાહેરાતો બંધ છે';
}
