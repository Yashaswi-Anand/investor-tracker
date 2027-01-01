// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'IPO Investor';

  @override
  String get retry => 'फिर से कोशिश करें';

  @override
  String get close => 'बंद करें';

  @override
  String get later => 'बाद में';

  @override
  String get next => 'आगे';

  @override
  String get skip => 'छोड़ें';

  @override
  String get getStarted => 'शुरू करें';

  @override
  String get goHome => 'होम पर जाएँ';

  @override
  String get openInBrowser => 'ब्राउज़र में खोलें';

  @override
  String get maintenanceTitle => 'थोड़ी देर में वापस';

  @override
  String get maintenanceMessage =>
      'हम IPO Investor को अपडेट कर रहे हैं। कुछ मिनट बाद फिर देखें।';

  @override
  String get forceUpdateTitle => 'अपडेट ज़रूरी है';

  @override
  String get forceUpdateMessage =>
      'यह वर्ज़न अब सपोर्टेड नहीं है। IPO ट्रैक करते रहने के लिए अपडेट करें।';

  @override
  String get updateNow => 'अभी अपडेट करें';

  @override
  String get softUpdateTitle => 'अपडेट उपलब्ध है';

  @override
  String softUpdateMessage(String version) {
    return 'वर्ज़न $version तैयार है, सुधारों के साथ।';
  }

  @override
  String get notFoundTitle => 'पेज नहीं मिला';

  @override
  String get notFoundMessage => 'यह लिंक ऐप में कुछ नहीं खोलता।';

  @override
  String get homeGreeting => 'आज के IPO';

  @override
  String get quickLinksTitle => 'देखें';

  @override
  String get quickLinkIpos => 'सभी IPO';

  @override
  String get quickLinkIposHint => 'सब्सक्रिप्शन, प्राइस बैंड और तारीखें';

  @override
  String get quickLinkAllotment => 'अलॉटमेंट';

  @override
  String get quickLinkAllotmentHint => 'अपने PAN का स्टेटस देखें';

  @override
  String get quickLinkNews => 'समाचार';

  @override
  String get quickLinkNewsHint => 'फाइलिंग और लिस्टिंग';

  @override
  String get staleConfig =>
      'सेव की हुई जानकारी दिख रही है। रिफ्रेश के लिए नीचे खींचें।';

  @override
  String get errorNetwork => 'इंटरनेट नहीं है। कनेक्शन जाँचकर फिर कोशिश करें।';

  @override
  String get errorServer =>
      'सर्वर से सही जवाब नहीं मिला। थोड़ी देर बाद कोशिश करें।';

  @override
  String get errorGeneric => 'कुछ गड़बड़ हो गई। फिर से कोशिश करें।';

  @override
  String get onboardingTitle1 => 'हर IPO, एक जगह';

  @override
  String get onboardingBody1 =>
      'मेनबोर्ड और SME इश्यू — तारीखें, प्राइस बैंड और लॉट साइज़ के साथ।';

  @override
  String get onboardingTitle2 => 'लाइव सब्सक्रिप्शन';

  @override
  String get onboardingBody2 => 'लाइव सब्सक्रिप्शन, दिन भर अपडेट।';

  @override
  String get onboardingTitle3 => 'एक टैप में अलॉटमेंट';

  @override
  String get onboardingBody3 =>
      'अपने PAN एक बार सेव करें और हर अलॉटमेंट ऐप से देखें।';

  @override
  String bannerLabel(String title, int index, int count) {
    return '$title. बैनर $index / $count.';
  }

  @override
  String get logoLabel => 'IPO Investor लोगो';

  @override
  String get navHome => 'होम';

  @override
  String get navIpos => 'IPO';

  @override
  String get iposTitle => 'IPO';

  @override
  String get searchHint => 'नाम, सिंबल या प्राइस खोजें';

  @override
  String get filterAll => 'सभी';

  @override
  String get statusOpen => 'खुला';

  @override
  String get statusLive => 'लाइव';

  @override
  String get statusUpcoming => 'आने वाला';

  @override
  String get statusAllotment => 'अलॉटमेंट';

  @override
  String get statusClosed => 'बंद';

  @override
  String get statusListed => 'लिस्टेड';

  @override
  String get boardAll => 'सभी बोर्ड';

  @override
  String get boardMainboard => 'मेनबोर्ड';

  @override
  String get boardSme => 'SME';

  @override
  String get sortLabel => 'क्रम';

  @override
  String get sortLive => 'लाइव इश्यू पहले';

  @override
  String get sortGmp => 'GMP (ज़्यादा से कम)';

  @override
  String get sortGmpPercent => 'GMP % (ज़्यादा से कम)';

  @override
  String get sortSubscription => 'सब्सक्रिप्शन (ज़्यादा से कम)';

  @override
  String get sortClosingSoon => 'सबसे जल्दी पहले (काउंटडाउन)';

  @override
  String get sortIssueSize => 'इश्यू साइज़ (बड़ा → छोटा)';

  @override
  String get sortMinInvestment => 'न्यूनतम निवेश (कम → ज़्यादा)';

  @override
  String get sortName => 'कंपनी (A → Z)';

  @override
  String get hotGmp => 'ऊँचा GMP';

  @override
  String get hotMostSubscribed => 'सबसे ज़्यादा सब्सक्राइब्ड';

  @override
  String get settingsPrivacy => 'प्राइवेसी और डेटा';

  @override
  String get deleteDataTitle => 'अकाउंट और डेटा हटाएँ';

  @override
  String get deleteDataSubtitle => 'हमारे पास आपका जो डेटा है, उसे हटाएँ';

  @override
  String get settingsPrivacyPolicy => 'प्राइवेसी पॉलिसी';

  @override
  String get settingsPrivacyPolicySubtitle => 'हम आपका डेटा कैसे संभालते हैं';

  @override
  String get settingsTerms => 'नियम और शर्तें';

  @override
  String get settingsTermsSubtitle => 'IPO Investor इस्तेमाल करने के नियम';

  @override
  String get deleteDataIntro =>
      'यह ऐप साइन-इन नहीं माँगता, इसलिए इसका अपना कोई अकाउंट नहीं है। हमारे सर्वर पर यह सिर्फ़ इस फ़ोन का नोटिफ़िकेशन रजिस्ट्रेशन रखता है।';

  @override
  String get deleteDeviceTitle => 'यह फ़ोन';

  @override
  String get deleteDeviceBody =>
      'आपका पुश टोकन और अलर्ट की पसंद। इन्हें हटाते ही इस फ़ोन पर IPO अलर्ट बंद हो जाएँगे। बाद में आप अलर्ट फिर से चालू कर सकते हैं।';

  @override
  String get deleteDeviceAction => 'इस फ़ोन का डेटा हटाएँ';

  @override
  String get deleteDeviceConfirmTitle => 'इस फ़ोन का डेटा हटाएँ?';

  @override
  String get deleteDeviceConfirmBody =>
      'आपका नोटिफ़िकेशन रजिस्ट्रेशन और अलर्ट की पसंद हमारे सर्वर और इस फ़ोन से हटा दी जाएगी। इसे वापस नहीं लाया जा सकता।';

  @override
  String get deleteDeviceConfirmAction => 'हटाएँ';

  @override
  String get deleteDeviceDone => 'हटा दिया गया';

  @override
  String get deleteAccountTitle => 'वेबसाइट अकाउंट';

  @override
  String get deleteAccountBody =>
      'अगर आपने investor.socialriser.com पर साइन-इन किया है, तो आपका अकाउंट, सेव किए PAN और अलॉटमेंट हिस्ट्री वहीं रखे हैं। उन्हें वेबसाइट पर अपने अकाउंट पेज से हटाएँ।';

  @override
  String get deleteAccountAction => 'अकाउंट हटाने का पेज खोलें';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get filtersButton => 'फ़िल्टर';

  @override
  String filtersActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फ़िल्टर लगे हैं',
      one: '1 फ़िल्टर लगा है',
    );
    return '$_temp0';
  }

  @override
  String get filtersClose => 'फ़िल्टर बंद करें';

  @override
  String get filterPeriod => 'अवधि';

  @override
  String get periodAll => 'सभी समय';

  @override
  String get periodThisWeek => 'इस हफ़्ते';

  @override
  String get periodLastWeek => 'पिछले हफ़्ते';

  @override
  String get periodThisMonth => 'इस महीने';

  @override
  String get periodLastMonth => 'पिछले महीने';

  @override
  String get filterStatus => 'स्थिति';

  @override
  String get filterPickMany => 'जितने चाहें चुनें';

  @override
  String get filterBoard => 'बोर्ड';

  @override
  String get filterTiming => 'समय';

  @override
  String get closingToday => 'आज बंद हो रहे';

  @override
  String get filterReset => 'रीसेट';

  @override
  String filterShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count IPO दिखाएँ',
      one: '1 IPO दिखाएँ',
      zero: 'कोई IPO नहीं मिला',
    );
    return '$_temp0';
  }

  @override
  String filterSummary(int shown, int total) {
    return '$total में से $shown IPO';
  }

  @override
  String filterRemove(String name) {
    return '$name हटाएँ';
  }

  @override
  String get noMatches => 'इन फ़िल्टर से कोई IPO नहीं मिला।';

  @override
  String get clearFilters => 'फ़िल्टर हटाएँ';

  @override
  String get emptyList => 'अभी दिखाने को कोई IPO नहीं है।';

  @override
  String offlineList(String time) {
    return 'ऑफ़लाइन। $time की सेव की हुई सूची दिख रही है।';
  }

  @override
  String get opensToday => 'आज खुलेगा';

  @override
  String get opensTomorrow => 'कल खुलेगा';

  @override
  String opensInDays(int count) {
    return '$count दिन में खुलेगा';
  }

  @override
  String get lastDay => 'आखिरी दिन';

  @override
  String get ringToOpen => 'खुलने में';

  @override
  String get ringToList => 'लिस्टिंग में';

  @override
  String get splitFresh => 'फ्रेश';

  @override
  String get splitOfs => 'OFS';

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन बाकी',
      one: '1 दिन बाकी',
    );
    return '$_temp0';
  }

  @override
  String get listsToday => 'आज लिस्टिंग';

  @override
  String get listsTomorrow => 'कल लिस्टिंग';

  @override
  String listsInDays(int count) {
    return '$count दिन में लिस्टिंग';
  }

  @override
  String get labelGmp => 'GMP';

  @override
  String get labelSubscription => 'सब्सक्रिप्शन';

  @override
  String get labelPriceBand => 'प्राइस बैंड';

  @override
  String get labelIssueSize => 'इश्यू साइज़';

  @override
  String get labelLotSize => 'लॉट साइज़';

  @override
  String get labelMinInvestment => 'न्यूनतम निवेश';

  @override
  String get labelEstListing => 'अनुमानित लिस्टिंग';

  @override
  String get labelListedAt => 'लिस्टिंग प्राइस';

  @override
  String get labelFaceValue => 'फेस वैल्यू';

  @override
  String get labelRegistrar => 'रजिस्ट्रार';

  @override
  String get labelListingAt => 'लिस्टिंग';

  @override
  String get labelFreshIssue => 'फ्रेश इश्यू';

  @override
  String get labelOfferForSale => 'ऑफ़र फ़ॉर सेल';

  @override
  String get labelIssueType => 'इश्यू टाइप';

  @override
  String get labelSector => 'सेक्टर';

  @override
  String get labelPromoters => 'प्रमोटर';

  @override
  String shareCount(String count) {
    return '$count शेयर';
  }

  @override
  String minLotsNote(int lots, String shares) {
    String _temp0 = intl.Intl.pluralLogic(
      lots,
      locale: localeName,
      other: '$lots लॉट',
      one: '1 लॉट',
    );
    return '$_temp0 · $shares शेयर';
  }

  @override
  String get sectionIssueDetails => 'इश्यू की जानकारी';

  @override
  String get sectionTimetable => 'समय-सारणी';

  @override
  String get sectionGmpHistory => 'GMP इतिहास';

  @override
  String get sectionSubscription => 'सब्सक्रिप्शन';

  @override
  String get sectionFinancials => 'वित्तीय आँकड़े';

  @override
  String sectionAbout(String name) {
    return '$name के बारे में';
  }

  @override
  String get sectionStrengths => 'मज़बूत पक्ष';

  @override
  String get sectionRisks => 'जोखिम';

  @override
  String get sectionLeadManagers => 'लीड मैनेजर';

  @override
  String get stepOpen => 'खुलना';

  @override
  String get stepClose => 'बंद';

  @override
  String get stepAllotment => 'अलॉटमेंट';

  @override
  String get stepRefunds => 'रिफ़ंड';

  @override
  String get stepDemat => 'डीमैट क्रेडिट';

  @override
  String get stepListing => 'लिस्टिंग';

  @override
  String get datesTba => 'तारीखें अभी घोषित नहीं हुई हैं।';

  @override
  String get gmpEmpty => 'अभी कोई GMP दर्ज नहीं है।';

  @override
  String get gmpDisclaimer =>
      'GMP अनौपचारिक है और सिर्फ़ संकेत देता है। यह लिस्टिंग प्राइस की गारंटी नहीं है।';

  @override
  String gmpChartLabel(int count, String first, String last) {
    return 'GMP चार्ट, $count दिन। पहला ₹$first, ताज़ा ₹$last।';
  }

  @override
  String gmpUpdated(String time) {
    return '$time पर अपडेट';
  }

  @override
  String gmpSinceYesterday(String delta) {
    return 'कल से $delta';
  }

  @override
  String get subscriptionEmpty =>
      'बोली शुरू होने पर सब्सक्रिप्शन के आँकड़े दिखेंगे।';

  @override
  String get catQib => 'QIB';

  @override
  String get catNii => 'NII / HNI';

  @override
  String get catRetail => 'रिटेल';

  @override
  String get catEmployee => 'कर्मचारी';

  @override
  String get catTotal => 'कुल';

  @override
  String get finRevenue => 'राजस्व';

  @override
  String get finProfit => 'मुनाफ़ा';

  @override
  String get finAssets => 'संपत्ति';

  @override
  String get finNetWorth => 'नेट वर्थ';

  @override
  String get finEbitda => 'EBITDA';

  @override
  String get finBorrowing => 'उधार';

  @override
  String get finUnit => 'आँकड़े ₹ करोड़ में';

  @override
  String get actionShare => 'शेयर करें';

  @override
  String get actionCheckAllotment => 'अलॉटमेंट देखें';

  @override
  String get actionRegistrar => 'रजिस्ट्रार वेबसाइट';

  @override
  String get seeAll => 'सभी देखें';

  @override
  String get seeMore => 'और देखें';

  @override
  String get seeLess => 'कम देखें';

  @override
  String get homeOpenNow => 'अभी खुले';

  @override
  String get homeUpcoming => 'आने वाले';

  @override
  String get homeNoneOpen => 'आज कोई इश्यू खुला नहीं';

  @override
  String get homeNoneUpcoming => 'अभी कुछ घोषित नहीं';

  @override
  String homeNext(String name) {
    return 'अगला: $name';
  }

  @override
  String get homeTopGmp => 'टॉप GMP';

  @override
  String get homeTopSubscribed => 'सबसे ज़्यादा सब्सक्राइब्ड';

  @override
  String get homeAllotment => 'आने वाले अलॉटमेंट';

  @override
  String get allotToday => 'आज';

  @override
  String get allotTomorrow => 'कल';

  @override
  String allotInDays(int count) {
    return '$count दिन में';
  }

  @override
  String get homeLiveTitle => 'लाइव और आने वाले';

  @override
  String get homeListedTitle => 'हाल ही में लिस्टेड';

  @override
  String listedOn(String date) {
    return 'लिस्टिंग $date';
  }

  @override
  String get labelIssuePrice => 'इश्यू प्राइस';

  @override
  String get labelListingGain => 'लिस्टिंग गेन';

  @override
  String get labelListingLoss => 'लिस्टिंग लॉस';

  @override
  String get ipoNotFound => 'यह IPO हमारी सूची में नहीं है।';

  @override
  String get loading => 'लोड हो रहा है';

  @override
  String get navNews => 'समाचार';

  @override
  String get newsTitle => 'IPO समाचार';

  @override
  String get newsKicker => 'दिन भर अपडेट';

  @override
  String get newsLede => 'भारतीय IPO में आज क्या हो रहा है, आसान शब्दों में।';

  @override
  String get newsUnavailable => 'अभी कोई ख़बर नहीं है। थोड़ी देर बाद देखें।';

  @override
  String get newsDisclaimer =>
      'ये लेख IPO Investor ने रिपोर्ट किए गए तथ्यों और हमारे अपने IPO डेटा से लिखे हैं। यहाँ कुछ भी निवेश सलाह नहीं है।';

  @override
  String get newsReadStory => 'आगे पढ़ें';

  @override
  String get newsJustNow => 'अभी';

  @override
  String newsMinutesAgo(int count) {
    return '$count मिनट पहले';
  }

  @override
  String newsHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count घंटे पहले',
      one: '1 घंटा पहले',
    );
    return '$_temp0';
  }

  @override
  String newsDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन पहले',
      one: '1 दिन पहले',
    );
    return '$_temp0';
  }

  @override
  String get newsInTheNews => 'ख़बरों में';

  @override
  String get newsAll => 'सभी';

  @override
  String get newsCompanies => 'ख़बरों में कंपनियाँ';

  @override
  String get homeNewsTitle => 'ताज़ा ख़बरें';

  @override
  String newsOffline(String time) {
    return 'ऑफ़लाइन। $time की सेव की हुई सुर्खियाँ दिख रही हैं।';
  }

  @override
  String get notifTitle => 'नोटिफ़िकेशन';

  @override
  String get notifTooltip => 'सेटिंग्स';

  @override
  String get notifAlertsTitle => 'IPO अलर्ट';

  @override
  String get notifOnHere => 'इस फ़ोन पर चालू।';

  @override
  String get notifPitch => 'ज़रूरी दिनों पर अलर्ट पाएँ, ऐप खोले बिना।';

  @override
  String get notifUnavailable => 'इस बिल्ड में नोटिफ़िकेशन अभी सेट नहीं हैं।';

  @override
  String get notifBlocked =>
      'IPO Investor के लिए नोटिफ़िकेशन बंद हैं। फ़ोन की सेटिंग में इन्हें चालू करें, फिर वापस आएँ।';

  @override
  String get notifOpenSettings => 'सेटिंग खोलें';

  @override
  String get notifAsks => 'चालू करने पर फ़ोन अनुमति माँगेगा।';

  @override
  String get notifNewIpo => 'नया IPO';

  @override
  String get notifNewIpoHint => 'जब कोई आने वाला IPO पहली बार दिखे।';

  @override
  String get notifOpen => 'IPO खुलना';

  @override
  String get notifOpenHint => 'बोली शुरू होने का दिन।';

  @override
  String get notifClosing => 'आज बंद';

  @override
  String get notifClosingHint => 'आवेदन का आखिरी दिन।';

  @override
  String get notifAllotment => 'अलॉटमेंट की तारीख';

  @override
  String get notifAllotmentHint =>
      'अलॉटमेंट तय होने का दिन, स्टेटस देखने के लिंक के साथ।';

  @override
  String get notifListing => 'लिस्टिंग की तारीख';

  @override
  String get notifListingHint => 'जिस सुबह शेयर लिस्ट हों।';

  @override
  String get notifResult => 'लिस्टिंग गेन या लॉस';

  @override
  String get notifResultHint =>
      'असली लिस्टिंग प्राइस बनाम इश्यू प्राइस, पता चलते ही।';

  @override
  String get notifSavedHere => 'इस फ़ोन पर सेव।';

  @override
  String get notifSaveFailed => 'सेव नहीं हुआ। कनेक्शन जाँचकर फिर कोशिश करें।';

  @override
  String get notifDeviceId => 'डिवाइस ID (सपोर्ट के लिए)';

  @override
  String get notifView => 'देखें';

  @override
  String get notifHistoryTitle => 'हाल के अलर्ट';

  @override
  String get notifHistoryHint => 'ऐप पर भेजे गए आख़िरी 15 अलर्ट।';

  @override
  String get notifHistoryEmpty => 'अभी तक कोई अलर्ट नहीं भेजा गया।';

  @override
  String get notifHistoryError => 'हाल के अलर्ट लोड नहीं हो सके।';

  @override
  String get notifHistoryRetry => 'फिर कोशिश करें';

  @override
  String get notifHistoryTooltip => 'नोटिफ़िकेशन';

  @override
  String get notifHistoryPageTitle => 'नोटिफ़िकेशन';

  @override
  String get settingsTitle => 'सेटिंग्स';

  @override
  String get settingsNotifications => 'नोटिफ़िकेशन';

  @override
  String get settingsAppearance => 'दिखावट';

  @override
  String get settingsTheme => 'थीम';

  @override
  String get settingsThemeSystem => 'सिस्टम';

  @override
  String get settingsThemeLight => 'लाइट';

  @override
  String get settingsThemeDark => 'डार्क';

  @override
  String get settingsThemeHint =>
      'सिस्टम आपके फ़ोन के लाइट या डार्क मोड के अनुसार चलता है।';

  @override
  String get settingsAbout => 'ऐप के बारे में';

  @override
  String get settingsVersion => 'ऐप वर्ज़न';

  @override
  String get splashTagline =>
      'IPO तारीख़ें, प्राइस बैंड और सब्सक्रिप्शन एक जगह';

  @override
  String get splashChipDates => 'IPO तारीख़ें';

  @override
  String get splashChipGmp => 'प्राइस बैंड';

  @override
  String get splashChipSubscription => 'सब्सक्रिप्शन';

  @override
  String get notifToday => 'आज';

  @override
  String get notifYesterday => 'कल';

  @override
  String get playUpdateReady => 'अपडेट तैयार है';

  @override
  String get playUpdateRestart => 'रीस्टार्ट करें';

  @override
  String get newsArticleDisclaimer =>
      'यह लेख सिर्फ़ जानकारी के लिए है, निवेश सलाह नहीं।';

  @override
  String get newsViewIpo => 'IPO की पूरी जानकारी देखें';

  @override
  String get newsArticleMissing => 'यह लेख अभी उपलब्ध नहीं है।';

  @override
  String get sectionApplicationSizes => 'आवेदन का आकार';

  @override
  String get sectionAllotmentChance => 'अलॉटमेंट की संभावना';

  @override
  String get sectionDocuments => 'ऑफ़र दस्तावेज़';

  @override
  String get sectionRegistrarContact => 'रजिस्ट्रार संपर्क';

  @override
  String get rungRetailMin => 'रिटेल (न्यूनतम)';

  @override
  String get rungRetailMax => 'रिटेल (अधिकतम)';

  @override
  String get rungIndividualMin => 'व्यक्तिगत (न्यूनतम)';

  @override
  String get rungShniMin => 'sHNI (न्यूनतम)';

  @override
  String get rungShniMax => 'sHNI (अधिकतम)';

  @override
  String get rungBhniMin => 'bHNI (न्यूनतम)';

  @override
  String get ladderLots => 'लॉट';

  @override
  String get ladderShares => 'शेयर';

  @override
  String get ladderAmount => 'राशि';

  @override
  String get ladderFoot =>
      'प्राइस बैंड के ऊपरी भाव पर। रिटेल ₹2 लाख तक, sHNI ₹2–10 लाख, bHNI ₹10 लाख से ऊपर।';

  @override
  String get ladderFootSme =>
      'प्राइस बैंड के ऊपरी भाव पर। SME में व्यक्तिगत निवेशक केवल न्यूनतम के लिए आवेदन करते हैं; उससे बड़ा आवेदन HNI है (sHNI ₹10 लाख तक)।';

  @override
  String get catShni => 'sNII · ₹2L–₹10L';

  @override
  String get catBhni => 'bNII · ₹10L से ऊपर';

  @override
  String get catEmployeeShort => 'कर्मचारी';

  @override
  String get catShareholder => 'शेयरधारक';

  @override
  String get bookBid => 'बोली';

  @override
  String get bookApplications => 'आवेदन';

  @override
  String get bookDemand => 'मांग';

  @override
  String get bookTitle => 'कैटेगरी के हिसाब से बोली';

  @override
  String bookFootNse(String at) {
    return 'NSE पर बोलियाँ, $at तक। sNII और bNII, NII का हिस्सा हैं। मांग प्राइस बैंड के ऊपरी भाव पर।';
  }

  @override
  String bookFootAll(String at) {
    return 'NSE और BSE पर कुल बोलियाँ, $at तक। sNII और bNII, NII का हिस्सा हैं। मांग प्राइस बैंड के ऊपरी भाव पर।';
  }

  @override
  String chanceOneIn(String count) {
    return 'कम से कम $count में 1';
  }

  @override
  String get chanceAll => 'हर वैध आवेदन को शेयर मिलने चाहिए';

  @override
  String get chanceHigh => 'अधिक';

  @override
  String get chanceGood => 'अच्छी';

  @override
  String get chanceLow => 'कम';

  @override
  String get chanceVeryLow => 'बहुत कम';

  @override
  String get chanceRetail => 'रिटेल';

  @override
  String get chanceShni => 'sHNI';

  @override
  String get docRhp => 'रेड हेरिंग प्रॉस्पेक्टस';

  @override
  String get docRatios => 'इश्यू प्राइस का आधार';

  @override
  String get docAnchor => 'एंकर अलॉटमेंट';

  @override
  String get docForms => 'आवेदन फ़ॉर्म';

  @override
  String get labelContact => 'संपर्क';

  @override
  String get labelAddress => 'पता';

  @override
  String get zoneIndividual => 'व्यक्तिगत';

  @override
  String get zoneBhni => 'bHNI';

  @override
  String get demandShareTitle => 'पैसा कहाँ लगा';

  @override
  String get demandTotal => 'कुल मांग';

  @override
  String applicationsCount(String count) {
    return '$count आवेदन';
  }

  @override
  String get chanceNoteAll =>
      'हर कैटेगरी के सब्सक्रिप्शन से, न्यूनतम आवेदन के लिए। असली संभावना थोड़ी बेहतर है, क्योंकि कुछ लोग एक से ज़्यादा लॉट के लिए बोली लगाते हैं।';

  @override
  String lotsExact(String count) {
    return '$count लॉट';
  }

  @override
  String lotsRange(String from, String to) {
    return '$from–$to लॉट';
  }

  @override
  String lotsFrom(String count) {
    return '$count+ लॉट';
  }

  @override
  String get sortPrice => 'कीमत (ज़्यादा → कम)';

  @override
  String get sortOpenDate => 'खुलने की तारीख़ (नई पहले)';

  @override
  String get sortCloseDate => 'बंद होने की तारीख़ (नई पहले)';

  @override
  String get sortAllotmentDate => 'अलॉटमेंट की तारीख़ (नई पहले)';

  @override
  String get sortListingDate => 'लिस्टिंग की तारीख़ (नई पहले)';

  @override
  String get applicationsTitle => 'आवेदन';

  @override
  String applicationsUpTo(String count) {
    return '≤ $count';
  }

  @override
  String get applicationsReported => 'NSE के अनुसार';

  @override
  String applicationsMinimum(String lots) {
    return 'सबसे छोटा आवेदन: $lots';
  }

  @override
  String get applicationsFoot =>
      '≤ का मतलब ज़्यादा से ज़्यादा: बोली के शेयरों को उस कैटेगरी के सबसे छोटे आवेदन से भाग देकर। जिसने ज़्यादा बोली लगाई, उससे असली संख्या कम होती है।';

  @override
  String get sectionKeyIndicators => 'मुख्य संकेतक';

  @override
  String get kpiRoe => 'ROE';

  @override
  String get kpiRoce => 'ROCE';

  @override
  String get kpiRonw => 'RoNW';

  @override
  String get kpiDebtEquity => 'कर्ज़ / इक्विटी';

  @override
  String get kpiPatMargin => 'PAT मार्जिन';

  @override
  String get kpiEbitdaMargin => 'EBITDA मार्जिन';

  @override
  String get kpiPriceToBook => 'प्राइस टू बुक';

  @override
  String get kpiNegative => 'नेगेटिव';

  @override
  String get valuationTitle => 'वैल्यूएशन';

  @override
  String get valuationPre => 'इश्यू से पहले';

  @override
  String get valuationPost => 'इश्यू के बाद';

  @override
  String get valuationEps => 'EPS';

  @override
  String get valuationPe => 'P/E';

  @override
  String get valuationPromoter => 'प्रमोटर हिस्सेदारी';

  @override
  String get valuationMarketCap => 'मार्केट कैप';

  @override
  String get peersTitle => 'लिस्टेड प्रतिस्पर्धी, RHP से';

  @override
  String get peersPe => 'P/E';

  @override
  String get peersRonw => 'RoNW';

  @override
  String get peersEps => 'EPS';

  @override
  String get peersThisIpo => 'यह IPO';

  @override
  String get peersNoPe => 'RHP में इश्यूअर का P/E नहीं';

  @override
  String get kpiFoot =>
      'कंपनी के ऑफ़र डॉक्यूमेंट के अनुसार। ये कंपनी के अपने आंकड़े हैं, हमारी रेटिंग नहीं।';

  @override
  String get settingsHelpTitle => 'मदद और सुझाव';

  @override
  String get settingsRateApp => 'ऐप को रेट करें';

  @override
  String get settingsRateAppSubtitle =>
      'Google Play पर रिव्यू से दूसरों को हम मिलते हैं';

  @override
  String get settingsShareApp => 'ऐप शेयर करें';

  @override
  String get settingsShareAppSubtitle => 'IPO Investor किसी दोस्त को भेजें';

  @override
  String settingsShareMessage(String url) {
    return 'IPO का सब्सक्रिप्शन, अलॉटमेंट के चांस और लिस्टिंग की तारीख़ें एक ऐप में: $url';
  }

  @override
  String get settingsFaq => 'सवाल-जवाब (FAQ)';

  @override
  String get settingsFaqSubtitle =>
      'सब्सक्रिप्शन, अलॉटमेंट और बहुत कुछ, आसान भाषा में';

  @override
  String get settingsSupport => 'मदद और सपोर्ट';

  @override
  String get settingsSupportSubtitle => 'गलत आंकड़ा या कोई दिक्कत बताएं';

  @override
  String get liveTitle => 'लाइव देखें';

  @override
  String get livePhaseOpen => 'लाइव';

  @override
  String get livePhasePreOpen => 'प्री-ओपन';

  @override
  String get livePhaseBefore => 'सुबह 9:15 बजे खुलेगा';

  @override
  String get livePhaseClosed => 'बाज़ार बंद';

  @override
  String get livePhaseWeekend => 'वीकेंड पर बंद';

  @override
  String liveUpdated(String time) {
    return '$time तक';
  }

  @override
  String liveStale(String time) {
    return 'हमारे पास आखिरी कीमत, $time की';
  }

  @override
  String get liveOpen => 'ओपन';

  @override
  String get liveHigh => 'दिन का हाई';

  @override
  String get liveLow => 'दिन का लो';

  @override
  String get livePrevClose => 'पिछला क्लोज़';

  @override
  String get liveVolume => 'वॉल्यूम';

  @override
  String get liveListingHigh => 'लिस्टिंग के बाद का हाई';

  @override
  String get liveListingLow => 'लिस्टिंग के बाद का लो';

  @override
  String liveVsIssue(String change, String price) {
    return 'इश्यू प्राइस $price से $change';
  }

  @override
  String get liveRange5m => '5 मिनट';

  @override
  String get liveRange15m => '15 मिनट';

  @override
  String get liveRangeDaily => 'रोज़ाना';

  @override
  String get liveNoChart => 'शेयर में ट्रेडिंग होते ही चार्ट दिखेगा।';

  @override
  String get liveUnavailable => 'लाइव कीमत अभी उपलब्ध नहीं है।';

  @override
  String get liveFoot =>
      'NSE पर आखिरी ट्रेड हुई कीमत। बाज़ार खुला रहने पर हर 30 सेकंड में अपडेट होती है।';

  @override
  String get settingsLanguage => 'भाषा';

  @override
  String get settingsLanguageSystem => 'फ़ोन की भाषा';

  @override
  String get updateYourVersion => 'आपका वर्शन';

  @override
  String get updateNewVersion => 'नया वर्शन';

  @override
  String get updatePointQuick => 'एक मिनट से कम लगता है';

  @override
  String get updatePointSafe => 'आपके अलर्ट और सेटिंग्स वैसे ही रहेंगे';

  @override
  String get updatePointFree => 'Google Play पर मुफ़्त';

  @override
  String get playUpdateReadyMessage =>
      'इंस्टॉल पूरा करने के लिए रीस्टार्ट करें।';

  @override
  String get adLabel => 'विज्ञापन';

  @override
  String get adChoices => 'विज्ञापन विकल्प';

  @override
  String get adTesterOn => 'इस फ़ोन पर टेस्ट विज्ञापन चालू हैं';

  @override
  String get adTesterOff => 'इस फ़ोन पर टेस्ट विज्ञापन बंद हैं';
}
