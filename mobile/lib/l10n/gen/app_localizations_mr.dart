// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Marathi (`mr`).
class AppLocalizationsMr extends AppLocalizations {
  AppLocalizationsMr([String locale = 'mr']) : super(locale);

  @override
  String get appTitle => 'IPO Investor';

  @override
  String get retry => 'पुन्हा प्रयत्न करा';

  @override
  String get close => 'बंद करा';

  @override
  String get later => 'नंतर';

  @override
  String get next => 'पुढे';

  @override
  String get skip => 'वगळा';

  @override
  String get getStarted => 'सुरू करा';

  @override
  String get goHome => 'होमवर जा';

  @override
  String get openInBrowser => 'ब्राउझरमध्ये उघडा';

  @override
  String get maintenanceTitle => 'थोड्या वेळात परत';

  @override
  String get maintenanceMessage =>
      'आम्ही IPO Investor अपडेट करत आहोत. काही मिनिटांनी पुन्हा पाहा.';

  @override
  String get forceUpdateTitle => 'अपडेट आवश्यक आहे';

  @override
  String get forceUpdateMessage =>
      'ही आवृत्ती आता सपोर्टेड नाही. IPO ट्रॅक करत राहण्यासाठी अपडेट करा.';

  @override
  String get updateNow => 'आता अपडेट करा';

  @override
  String get softUpdateTitle => 'अपडेट उपलब्ध आहे';

  @override
  String softUpdateMessage(String version) {
    return 'आवृत्ती $version तयार आहे, सुधारणांसह.';
  }

  @override
  String get notFoundTitle => 'पेज सापडले नाही';

  @override
  String get notFoundMessage => 'ही लिंक ॲपमध्ये काहीही उघडत नाही.';

  @override
  String get homeGreeting => 'आजचे IPO';

  @override
  String get quickLinksTitle => 'पाहा';

  @override
  String get quickLinkIpos => 'सर्व IPO';

  @override
  String get quickLinkIposHint => 'सबस्क्रिप्शन, प्राइस बँड आणि तारखा';

  @override
  String get quickLinkAllotment => 'अलॉटमेंट';

  @override
  String get quickLinkAllotmentHint => 'तुमच्या PAN चे स्टेटस पाहा';

  @override
  String get quickLinkNews => 'बातम्या';

  @override
  String get quickLinkNewsHint => 'फाइलिंग आणि लिस्टिंग';

  @override
  String get staleConfig =>
      'सेव्ह केलेली माहिती दिसत आहे. रिफ्रेश करण्यासाठी खाली ओढा.';

  @override
  String get errorNetwork => 'इंटरनेट नाही. कनेक्शन तपासून पुन्हा प्रयत्न करा.';

  @override
  String get errorServer =>
      'सर्व्हरकडून योग्य प्रतिसाद मिळाला नाही. थोड्या वेळाने प्रयत्न करा.';

  @override
  String get errorGeneric => 'काहीतरी चुकले. पुन्हा प्रयत्न करा.';

  @override
  String get onboardingTitle1 => 'प्रत्येक IPO, एकाच ठिकाणी';

  @override
  String get onboardingBody1 =>
      'मेनबोर्ड आणि SME इश्यू — तारखा, प्राइस बँड आणि लॉट साइझसह.';

  @override
  String get onboardingTitle2 => 'लाइव्ह सबस्क्रिप्शन';

  @override
  String get onboardingBody2 => 'लाइव्ह सबस्क्रिप्शन, दिवसभर अपडेट.';

  @override
  String get onboardingTitle3 => 'एका टॅपमध्ये अलॉटमेंट';

  @override
  String get onboardingBody3 =>
      'तुमचे PAN एकदा सेव्ह करा आणि प्रत्येक अलॉटमेंट ॲपमधून पाहा.';

  @override
  String bannerLabel(String title, int index, int count) {
    return '$title. बॅनर $index / $count.';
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
  String get searchHint => 'नाव, सिम्बॉल किंवा किंमत शोधा';

  @override
  String get filterAll => 'सर्व';

  @override
  String get statusOpen => 'खुला';

  @override
  String get statusLive => 'लाइव्ह';

  @override
  String get statusUpcoming => 'येणारा';

  @override
  String get statusAllotment => 'अलॉटमेंट';

  @override
  String get statusClosed => 'बंद';

  @override
  String get statusListed => 'लिस्टेड';

  @override
  String get boardAll => 'सर्व बोर्ड';

  @override
  String get boardMainboard => 'मेनबोर्ड';

  @override
  String get boardSme => 'SME';

  @override
  String get sortLabel => 'क्रम';

  @override
  String get sortLive => 'लाइव्ह इश्यू आधी';

  @override
  String get sortGmp => 'GMP (जास्त → कमी)';

  @override
  String get sortGmpPercent => 'GMP % (जास्त → कमी)';

  @override
  String get sortSubscription => 'सबस्क्रिप्शन (जास्त → कमी)';

  @override
  String get sortClosingSoon => 'लवकर येणारे आधी (काउंटडाउन)';

  @override
  String get sortIssueSize => 'इश्यू साइझ (मोठा → लहान)';

  @override
  String get sortMinInvestment => 'किमान गुंतवणूक (कमी → जास्त)';

  @override
  String get sortName => 'कंपनी (A → Z)';

  @override
  String get hotGmp => 'उच्च GMP';

  @override
  String get hotMostSubscribed => 'सर्वाधिक सबस्क्राइब्ड';

  @override
  String get settingsPrivacy => 'प्रायव्हसी आणि डेटा';

  @override
  String get deleteDataTitle => 'अकाउंट आणि डेटा हटवा';

  @override
  String get deleteDataSubtitle => 'आमच्याकडे तुमचा जो डेटा आहे तो हटवा';

  @override
  String get settingsPrivacyPolicy => 'प्रायव्हसी पॉलिसी';

  @override
  String get settingsPrivacyPolicySubtitle => 'आम्ही तुमचा डेटा कसा हाताळतो';

  @override
  String get settingsTerms => 'अटी आणि शर्ती';

  @override
  String get settingsTermsSubtitle => 'IPO Investor वापरण्याचे नियम';

  @override
  String get deleteDataIntro =>
      'हे ॲप साइन-इन मागत नाही, म्हणून याचे स्वतःचे अकाउंट नाही. आमच्या सर्व्हरवर हे फक्त या फोनचे नोटिफिकेशन रजिस्ट्रेशन ठेवते.';

  @override
  String get deleteDeviceTitle => 'हा फोन';

  @override
  String get deleteDeviceBody =>
      'तुमचा पुश टोकन आणि अलर्टची निवड. हे हटवताच या फोनवर IPO अलर्ट बंद होतील. नंतर तुम्ही अलर्ट पुन्हा चालू करू शकता.';

  @override
  String get deleteDeviceAction => 'या फोनचा डेटा हटवा';

  @override
  String get deleteDeviceConfirmTitle => 'या फोनचा डेटा हटवायचा?';

  @override
  String get deleteDeviceConfirmBody =>
      'तुमचे नोटिफिकेशन रजिस्ट्रेशन आणि अलर्टची निवड आमच्या सर्व्हरवरून आणि या फोनवरून हटवली जाईल. हे परत आणता येणार नाही.';

  @override
  String get deleteDeviceConfirmAction => 'हटवा';

  @override
  String get deleteDeviceDone => 'हटवले';

  @override
  String get deleteAccountTitle => 'वेबसाइट अकाउंट';

  @override
  String get deleteAccountBody =>
      'तुम्ही investor.socialriser.com वर साइन-इन केले असेल, तर तुमचे अकाउंट, सेव्ह केलेले PAN आणि अलॉटमेंट हिस्ट्री तिथेच ठेवलेली आहे. ती वेबसाइटवरील तुमच्या अकाउंट पेजवरून हटवा.';

  @override
  String get deleteAccountAction => 'अकाउंट हटवण्याचे पेज उघडा';

  @override
  String get cancel => 'रद्द करा';

  @override
  String get filtersButton => 'फिल्टर';

  @override
  String filtersActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फिल्टर लावले आहेत',
      one: '1 फिल्टर लावला आहे',
    );
    return '$_temp0';
  }

  @override
  String get filtersClose => 'फिल्टर बंद करा';

  @override
  String get filterPeriod => 'कालावधी';

  @override
  String get periodAll => 'सर्व काळ';

  @override
  String get periodThisWeek => 'या आठवड्यात';

  @override
  String get periodLastWeek => 'मागच्या आठवड्यात';

  @override
  String get periodThisMonth => 'या महिन्यात';

  @override
  String get periodLastMonth => 'मागच्या महिन्यात';

  @override
  String get filterStatus => 'स्थिती';

  @override
  String get filterPickMany => 'हवे तेवढे निवडा';

  @override
  String get filterBoard => 'बोर्ड';

  @override
  String get filterTiming => 'वेळ';

  @override
  String get closingToday => 'आज बंद होणारे';

  @override
  String get filterReset => 'रीसेट';

  @override
  String filterShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count IPO दाखवा',
      one: '1 IPO दाखवा',
      zero: 'एकही IPO जुळत नाही',
    );
    return '$_temp0';
  }

  @override
  String filterSummary(int shown, int total) {
    return '$total पैकी $shown IPO';
  }

  @override
  String filterRemove(String name) {
    return '$name काढा';
  }

  @override
  String get noMatches => 'या फिल्टरशी जुळणारा एकही IPO नाही.';

  @override
  String get clearFilters => 'फिल्टर काढा';

  @override
  String get emptyList => 'अजून दाखवण्यासाठी एकही IPO नाही.';

  @override
  String offlineList(String time) {
    return 'ऑफलाइन. $time रोजी सेव्ह केलेली यादी दिसत आहे.';
  }

  @override
  String get opensToday => 'आज उघडेल';

  @override
  String get opensTomorrow => 'उद्या उघडेल';

  @override
  String opensInDays(int count) {
    return '$count दिवसांत उघडेल';
  }

  @override
  String get lastDay => 'शेवटचा दिवस';

  @override
  String get ringToOpen => 'उघडण्यास';

  @override
  String get ringToList => 'लिस्टिंगला';

  @override
  String get splitFresh => 'फ्रेश';

  @override
  String get splitOfs => 'OFS';

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिवस बाकी',
      one: '1 दिवस बाकी',
    );
    return '$_temp0';
  }

  @override
  String get listsToday => 'आज लिस्टिंग';

  @override
  String get listsTomorrow => 'उद्या लिस्टिंग';

  @override
  String listsInDays(int count) {
    return '$count दिवसांत लिस्टिंग';
  }

  @override
  String get labelGmp => 'GMP';

  @override
  String get labelSubscription => 'सबस्क्रिप्शन';

  @override
  String get labelPriceBand => 'प्राइस बँड';

  @override
  String get labelIssueSize => 'इश्यू साइझ';

  @override
  String get labelLotSize => 'लॉट साइझ';

  @override
  String get labelMinInvestment => 'किमान गुंतवणूक';

  @override
  String get labelEstListing => 'अंदाजित लिस्टिंग';

  @override
  String get labelListedAt => 'लिस्टिंग प्राइस';

  @override
  String get labelFaceValue => 'फेस व्हॅल्यू';

  @override
  String get labelRegistrar => 'रजिस्ट्रार';

  @override
  String get labelListingAt => 'लिस्टिंग';

  @override
  String get labelFreshIssue => 'फ्रेश इश्यू';

  @override
  String get labelOfferForSale => 'ऑफर फॉर सेल';

  @override
  String get labelIssueType => 'इश्यू टाइप';

  @override
  String get labelSector => 'सेक्टर';

  @override
  String get labelPromoters => 'प्रमोटर';

  @override
  String shareCount(String count) {
    return '$count शेअर';
  }

  @override
  String minLotsNote(int lots, String shares) {
    String _temp0 = intl.Intl.pluralLogic(
      lots,
      locale: localeName,
      other: '$lots लॉट',
      one: '1 लॉट',
    );
    return '$_temp0 · $shares शेअर';
  }

  @override
  String get sectionIssueDetails => 'इश्यूची माहिती';

  @override
  String get sectionTimetable => 'वेळापत्रक';

  @override
  String get sectionGmpHistory => 'GMP इतिहास';

  @override
  String get sectionSubscription => 'सबस्क्रिप्शन';

  @override
  String get sectionFinancials => 'आर्थिक आकडे';

  @override
  String sectionAbout(String name) {
    return '$name बद्दल';
  }

  @override
  String get sectionStrengths => 'बलस्थाने';

  @override
  String get sectionRisks => 'जोखीम';

  @override
  String get sectionLeadManagers => 'लीड मॅनेजर';

  @override
  String get stepOpen => 'उघडणे';

  @override
  String get stepClose => 'बंद';

  @override
  String get stepAllotment => 'अलॉटमेंट';

  @override
  String get stepRefunds => 'रिफंड';

  @override
  String get stepDemat => 'डीमॅट क्रेडिट';

  @override
  String get stepListing => 'लिस्टिंग';

  @override
  String get datesTba => 'तारखा अजून जाहीर झालेल्या नाहीत.';

  @override
  String get gmpEmpty => 'अजून GMP नोंदवलेला नाही.';

  @override
  String get gmpDisclaimer =>
      'GMP अनधिकृत आहे आणि फक्त संकेत देतो. तो लिस्टिंग प्राइसची हमी नाही.';

  @override
  String gmpChartLabel(int count, String first, String last) {
    return 'GMP चार्ट, $count दिवस. पहिला ₹$first, ताजा ₹$last.';
  }

  @override
  String gmpUpdated(String time) {
    return '$time रोजी अपडेट';
  }

  @override
  String gmpSinceYesterday(String delta) {
    return 'काल पासून $delta';
  }

  @override
  String get subscriptionEmpty =>
      'बोली सुरू झाल्यावर सबस्क्रिप्शनचे आकडे दिसतील.';

  @override
  String get catQib => 'QIB';

  @override
  String get catNii => 'NII / HNI';

  @override
  String get catRetail => 'रिटेल';

  @override
  String get catEmployee => 'कर्मचारी';

  @override
  String get catTotal => 'एकूण';

  @override
  String get finRevenue => 'महसूल';

  @override
  String get finProfit => 'नफा';

  @override
  String get finAssets => 'मालमत्ता';

  @override
  String get finNetWorth => 'नेट वर्थ';

  @override
  String get finEbitda => 'EBITDA';

  @override
  String get finBorrowing => 'कर्ज';

  @override
  String get finUnit => 'आकडे ₹ कोटीत';

  @override
  String get actionShare => 'शेअर करा';

  @override
  String get actionCheckAllotment => 'अलॉटमेंट पाहा';

  @override
  String get actionRegistrar => 'रजिस्ट्रार वेबसाइट';

  @override
  String get seeAll => 'सर्व पाहा';

  @override
  String get seeMore => 'अधिक पाहा';

  @override
  String get seeLess => 'कमी पहा';

  @override
  String get homeOpenNow => 'आता खुले';

  @override
  String get homeUpcoming => 'येणारे';

  @override
  String get homeNoneOpen => 'आज कोणताही इश्यू खुला नाही';

  @override
  String get homeNoneUpcoming => 'अजून काही जाहीर नाही';

  @override
  String homeNext(String name) {
    return 'पुढचा: $name';
  }

  @override
  String get homeTopGmp => 'टॉप GMP';

  @override
  String get homeTopSubscribed => 'सर्वाधिक सबस्क्राइब्ड';

  @override
  String get homeAllotment => 'येणारे अलॉटमेंट';

  @override
  String get allotToday => 'आज';

  @override
  String get allotTomorrow => 'उद्या';

  @override
  String allotInDays(int count) {
    return '$count दिवसांत';
  }

  @override
  String get homeLiveTitle => 'लाइव्ह आणि येणारे';

  @override
  String get homeListedTitle => 'नुकतेच लिस्टेड';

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
  String get ipoNotFound => 'हा IPO आमच्या यादीत नाही.';

  @override
  String get loading => 'लोड होत आहे';

  @override
  String get navNews => 'बातम्या';

  @override
  String get newsTitle => 'IPO बातम्या';

  @override
  String get newsKicker => 'दिवसभर अपडेट';

  @override
  String get newsLede => 'भारतीय IPO मध्ये आज काय घडत आहे, सोप्या शब्दांत.';

  @override
  String get newsUnavailable => 'अजून बातम्या नाहीत. थोड्या वेळाने पाहा.';

  @override
  String get newsDisclaimer =>
      'हे लेख IPO Investor ने नोंदवलेल्या तथ्यांवरून आणि आमच्या स्वतःच्या IPO डेटावरून लिहिले आहेत. येथील काहीही गुंतवणूक सल्ला नाही.';

  @override
  String get newsReadStory => 'पुढे वाचा';

  @override
  String get newsJustNow => 'आत्ताच';

  @override
  String newsMinutesAgo(int count) {
    return '$count मिनिटांपूर्वी';
  }

  @override
  String newsHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count तासांपूर्वी',
      one: '1 तासापूर्वी',
    );
    return '$_temp0';
  }

  @override
  String newsDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिवसांपूर्वी',
      one: '1 दिवसापूर्वी',
    );
    return '$_temp0';
  }

  @override
  String get newsInTheNews => 'बातम्यांमध्ये';

  @override
  String get newsAll => 'सर्व';

  @override
  String get newsCompanies => 'बातम्यांतील कंपन्या';

  @override
  String get homeNewsTitle => 'ताज्या बातम्या';

  @override
  String newsOffline(String time) {
    return 'ऑफलाइन. $time रोजी सेव्ह केलेल्या हेडलाइन्स दिसत आहेत.';
  }

  @override
  String get notifTitle => 'नोटिफिकेशन';

  @override
  String get notifTooltip => 'सेटिंग्ज';

  @override
  String get notifAlertsTitle => 'IPO अलर्ट';

  @override
  String get notifOnHere => 'या फोनवर चालू.';

  @override
  String get notifPitch => 'महत्त्वाच्या दिवशी अलर्ट मिळवा, ॲप न उघडता.';

  @override
  String get notifUnavailable => 'या बिल्डमध्ये नोटिफिकेशन अजून सेट नाहीत.';

  @override
  String get notifBlocked =>
      'IPO Investor साठी नोटिफिकेशन बंद आहेत. फोनच्या सेटिंगमध्ये ते चालू करा, मग परत या.';

  @override
  String get notifOpenSettings => 'सेटिंग उघडा';

  @override
  String get notifAsks => 'हे चालू केल्यावर फोन परवानगी मागेल.';

  @override
  String get notifNewIpo => 'नवीन IPO जाहीर';

  @override
  String get notifNewIpoHint => 'एखादा येणारा IPO पहिल्यांदा दिसतो तेव्हा.';

  @override
  String get notifOpen => 'IPO उघडणे';

  @override
  String get notifOpenHint => 'बोली सुरू होण्याचा दिवस.';

  @override
  String get notifClosing => 'आज बंद';

  @override
  String get notifClosingHint => 'अर्ज करण्याचा शेवटचा दिवस.';

  @override
  String get notifAllotment => 'अलॉटमेंटची तारीख';

  @override
  String get notifAllotmentHint =>
      'अलॉटमेंट निश्चित होण्याचा दिवस, स्टेटस पाहण्याच्या लिंकसह.';

  @override
  String get notifListing => 'लिस्टिंगची तारीख';

  @override
  String get notifListingHint => 'ज्या सकाळी शेअर लिस्ट होतात.';

  @override
  String get notifResult => 'लिस्टिंग गेन किंवा लॉस';

  @override
  String get notifResultHint =>
      'खरी लिस्टिंग प्राइस विरुद्ध इश्यू प्राइस, कळताच.';

  @override
  String get notifSavedHere => 'या फोनवर सेव्ह केले.';

  @override
  String get notifSaveFailed =>
      'सेव्ह झाले नाही. कनेक्शन तपासून पुन्हा प्रयत्न करा.';

  @override
  String get notifDeviceId => 'डिव्हाइस ID (सपोर्टसाठी)';

  @override
  String get notifView => 'पाहा';

  @override
  String get notifHistoryTitle => 'अलीकडील अलर्ट';

  @override
  String get notifHistoryHint => 'ॲपवर पाठवलेले शेवटचे 15 अलर्ट.';

  @override
  String get notifHistoryEmpty => 'अजून कोणताही अलर्ट पाठवलेला नाही.';

  @override
  String get notifHistoryError => 'अलीकडील अलर्ट लोड होऊ शकले नाहीत.';

  @override
  String get notifHistoryRetry => 'पुन्हा प्रयत्न करा';

  @override
  String get notifHistoryTooltip => 'नोटिफिकेशन';

  @override
  String get notifHistoryPageTitle => 'नोटिफिकेशन';

  @override
  String get settingsTitle => 'सेटिंग्ज';

  @override
  String get settingsNotifications => 'नोटिफिकेशन';

  @override
  String get settingsAppearance => 'दिसणे';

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
      'सिस्टम तुमच्या फोनच्या लाइट किंवा डार्क मोडनुसार चालते.';

  @override
  String get settingsAbout => 'ॲपबद्दल';

  @override
  String get settingsVersion => 'ॲप आवृत्ती';

  @override
  String get splashTagline =>
      'IPO तारखा, प्राइस बँड आणि सबस्क्रिप्शन एकाच ठिकाणी';

  @override
  String get splashChipDates => 'IPO तारखा';

  @override
  String get splashChipGmp => 'प्राइस बँड';

  @override
  String get splashChipSubscription => 'सबस्क्रिप्शन';

  @override
  String get notifToday => 'आज';

  @override
  String get notifYesterday => 'काल';

  @override
  String get playUpdateReady => 'अपडेट तयार आहे';

  @override
  String get playUpdateRestart => 'रीस्टार्ट करा';

  @override
  String get newsArticleDisclaimer =>
      'हा लेख फक्त माहितीसाठी आहे, गुंतवणूक सल्ला नाही.';

  @override
  String get newsViewIpo => 'IPO ची संपूर्ण माहिती पाहा';

  @override
  String get newsArticleMissing => 'हा लेख सध्या उपलब्ध नाही.';

  @override
  String get sectionApplicationSizes => 'अर्जाचा आकार';

  @override
  String get sectionAllotmentChance => 'अलॉटमेंटची शक्यता';

  @override
  String get sectionDocuments => 'ऑफर दस्तऐवज';

  @override
  String get sectionRegistrarContact => 'रजिस्ट्रार संपर्क';

  @override
  String get rungRetailMin => 'रिटेल (किमान)';

  @override
  String get rungRetailMax => 'रिटेल (कमाल)';

  @override
  String get rungIndividualMin => 'वैयक्तिक (किमान)';

  @override
  String get rungShniMin => 'sHNI (किमान)';

  @override
  String get rungShniMax => 'sHNI (कमाल)';

  @override
  String get rungBhniMin => 'bHNI (किमान)';

  @override
  String get ladderLots => 'लॉट';

  @override
  String get ladderShares => 'शेअर';

  @override
  String get ladderAmount => 'रक्कम';

  @override
  String get ladderFoot =>
      'प्राइस बँडच्या वरच्या भावावर. रिटेल ₹2 लाखांपर्यंत, sHNI ₹2–10 लाख, bHNI ₹10 लाखांपेक्षा जास्त.';

  @override
  String get ladderFootSme =>
      'प्राइस बँडच्या वरच्या भावावर. SME मध्ये वैयक्तिक गुंतवणूकदार फक्त किमान अर्ज करतात; त्यापेक्षा मोठा अर्ज HNI असतो (sHNI ₹10 लाखांपर्यंत).';

  @override
  String get catShni => 'sNII · ₹2L–₹10L';

  @override
  String get catBhni => 'bNII · ₹10L पेक्षा जास्त';

  @override
  String get catEmployeeShort => 'कर्मचारी';

  @override
  String get catShareholder => 'भागधारक';

  @override
  String get bookBid => 'बोली';

  @override
  String get bookApplications => 'अर्ज';

  @override
  String get bookDemand => 'मागणी';

  @override
  String get bookTitle => 'श्रेणीनुसार बोली';

  @override
  String bookFootNse(String at) {
    return 'NSE वरील बोली, $at पर्यंत. sNII आणि bNII हे NII चा भाग आहेत. मागणी प्राइस बँडच्या वरच्या भावावर.';
  }

  @override
  String bookFootAll(String at) {
    return 'NSE आणि BSE वरील एकूण बोली, $at पर्यंत. sNII आणि bNII हे NII चा भाग आहेत. मागणी प्राइस बँडच्या वरच्या भावावर.';
  }

  @override
  String chanceOneIn(String count) {
    return 'किमान $count पैकी 1';
  }

  @override
  String get chanceAll => 'प्रत्येक वैध अर्जाला शेअर मिळायला हवेत';

  @override
  String get chanceHigh => 'जास्त';

  @override
  String get chanceGood => 'चांगली';

  @override
  String get chanceLow => 'कमी';

  @override
  String get chanceVeryLow => 'खूप कमी';

  @override
  String get chanceRetail => 'रिटेल';

  @override
  String get chanceShni => 'sHNI';

  @override
  String get docRhp => 'रेड हेरिंग प्रॉस्पेक्टस';

  @override
  String get docRatios => 'इश्यू प्राइसचा आधार';

  @override
  String get docAnchor => 'अँकर अलॉटमेंट';

  @override
  String get docForms => 'अर्जाचा फॉर्म';

  @override
  String get labelContact => 'संपर्क';

  @override
  String get labelAddress => 'पत्ता';

  @override
  String get zoneIndividual => 'वैयक्तिक';

  @override
  String get zoneBhni => 'bHNI';

  @override
  String get demandShareTitle => 'पैसा कुठे लागला';

  @override
  String get demandTotal => 'एकूण मागणी';

  @override
  String applicationsCount(String count) {
    return '$count अर्ज';
  }

  @override
  String get chanceNoteAll =>
      'प्रत्येक श्रेणीच्या सबस्क्रिप्शनवरून, किमान अर्जासाठी. खरी शक्यता थोडी चांगली असते, कारण काही जण एकापेक्षा जास्त लॉटसाठी बोली लावतात.';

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
  String get sortPrice => 'किंमत (जास्त → कमी)';

  @override
  String get sortOpenDate => 'उघडण्याची तारीख (नवी आधी)';

  @override
  String get sortCloseDate => 'बंद होण्याची तारीख (नवी आधी)';

  @override
  String get sortAllotmentDate => 'अलॉटमेंटची तारीख (नवी आधी)';

  @override
  String get sortListingDate => 'लिस्टिंगची तारीख (नवी आधी)';

  @override
  String get applicationsTitle => 'अर्ज';

  @override
  String applicationsUpTo(String count) {
    return '≤ $count';
  }

  @override
  String get applicationsReported => 'NSE नुसार';

  @override
  String applicationsMinimum(String lots) {
    return 'सर्वात लहान अर्ज: $lots';
  }

  @override
  String get applicationsFoot =>
      '≤ म्हणजे जास्तीत जास्त: बोली लावलेल्या शेअरना त्या श्रेणीतील सर्वात लहान अर्जाने भागून. ज्यांनी जास्त बोली लावली त्यामुळे खरी संख्या कमी होते.';

  @override
  String get sectionKeyIndicators => 'मुख्य निर्देशक';

  @override
  String get kpiRoe => 'ROE';

  @override
  String get kpiRoce => 'ROCE';

  @override
  String get kpiRonw => 'RoNW';

  @override
  String get kpiDebtEquity => 'कर्ज / इक्विटी';

  @override
  String get kpiPatMargin => 'PAT मार्जिन';

  @override
  String get kpiEbitdaMargin => 'EBITDA मार्जिन';

  @override
  String get kpiPriceToBook => 'प्राइस टू बुक';

  @override
  String get kpiNegative => 'नकारात्मक';

  @override
  String get valuationTitle => 'व्हॅल्युएशन';

  @override
  String get valuationPre => 'इश्यूपूर्वी';

  @override
  String get valuationPost => 'इश्यूनंतर';

  @override
  String get valuationEps => 'EPS';

  @override
  String get valuationPe => 'P/E';

  @override
  String get valuationPromoter => 'प्रमोटर हिस्सेदारी';

  @override
  String get valuationMarketCap => 'मार्केट कॅप';

  @override
  String get peersTitle => 'लिस्टेड स्पर्धक, RHP मधून';

  @override
  String get peersPe => 'P/E';

  @override
  String get peersRonw => 'RoNW';

  @override
  String get peersEps => 'EPS';

  @override
  String get peersThisIpo => 'हा IPO';

  @override
  String get peersNoPe => 'RHP मध्ये इश्यूअरचा P/E नाही';

  @override
  String get kpiFoot =>
      'कंपनीने ऑफर डॉक्युमेंटमध्ये सांगितल्यानुसार. हे कंपनीचे स्वतःचे आकडे आहेत, आमचे रेटिंग नाही.';

  @override
  String get settingsHelpTitle => 'मदत आणि अभिप्राय';

  @override
  String get settingsRateApp => 'ॲपला रेट करा';

  @override
  String get settingsRateAppSubtitle =>
      'Google Play वरील रिव्ह्यूमुळे इतरांना आम्ही सापडतो';

  @override
  String get settingsShareApp => 'ॲप शेअर करा';

  @override
  String get settingsShareAppSubtitle => 'IPO Investor मित्राला पाठवा';

  @override
  String settingsShareMessage(String url) {
    return 'IPO चे सबस्क्रिप्शन, अलॉटमेंटची शक्यता आणि लिस्टिंगच्या तारखा एकाच ॲपमध्ये: $url';
  }

  @override
  String get settingsFaq => 'प्रश्नोत्तरे (FAQ)';

  @override
  String get settingsFaqSubtitle =>
      'सबस्क्रिप्शन, अलॉटमेंट आणि बरेच काही, सोप्या भाषेत';

  @override
  String get settingsSupport => 'मदत आणि सपोर्ट';

  @override
  String get settingsSupportSubtitle => 'चुकीचा आकडा किंवा अडचण कळवा';

  @override
  String get liveTitle => 'लाइव्ह पाहा';

  @override
  String get livePhaseOpen => 'लाइव्ह';

  @override
  String get livePhasePreOpen => 'प्री-ओपन';

  @override
  String get livePhaseBefore => 'सकाळी 9:15 वाजता उघडेल';

  @override
  String get livePhaseClosed => 'बाजार बंद';

  @override
  String get livePhaseWeekend => 'वीकेंडला बंद';

  @override
  String liveUpdated(String time) {
    return '$time पर्यंत';
  }

  @override
  String liveStale(String time) {
    return 'आमच्याकडील शेवटची किंमत, $time ची';
  }

  @override
  String get liveOpen => 'ओपन';

  @override
  String get liveHigh => 'दिवसाचा हाय';

  @override
  String get liveLow => 'दिवसाचा लो';

  @override
  String get livePrevClose => 'मागील क्लोज';

  @override
  String get liveVolume => 'व्हॉल्यूम';

  @override
  String get liveListingHigh => 'लिस्टिंगनंतरचा हाय';

  @override
  String get liveListingLow => 'लिस्टिंगनंतरचा लो';

  @override
  String liveVsIssue(String change, String price) {
    return 'इश्यू प्राइस $price पेक्षा $change';
  }

  @override
  String get liveRange5m => '5 मिनिटे';

  @override
  String get liveRange15m => '15 मिनिटे';

  @override
  String get liveRangeDaily => 'रोजचा';

  @override
  String get liveNoChart => 'शेअरमध्ये ट्रेडिंग झाल्यावर चार्ट दिसेल.';

  @override
  String get liveUnavailable => 'लाइव्ह किंमत सध्या उपलब्ध नाही.';

  @override
  String get liveFoot =>
      'NSE वरील शेवटची ट्रेड झालेली किंमत. बाजार खुला असताना दर 30 सेकंदांनी अपडेट होते.';

  @override
  String get settingsLanguage => 'भाषा';

  @override
  String get settingsLanguageSystem => 'फोनची भाषा';

  @override
  String get updateYourVersion => 'तुमचे व्हर्जन';

  @override
  String get updateNewVersion => 'नवीन व्हर्जन';

  @override
  String get updatePointQuick => 'एक मिनिटापेक्षा कमी वेळ लागतो';

  @override
  String get updatePointSafe => 'तुमचे अलर्ट आणि सेटिंग्ज आहेत तसेच राहतील';

  @override
  String get updatePointFree => 'Google Play वर मोफत';

  @override
  String get playUpdateReadyMessage =>
      'इन्स्टॉल पूर्ण करण्यासाठी रीस्टार्ट करा.';

  @override
  String get adLabel => 'जाहिरात';

  @override
  String get adChoices => 'जाहिरात पर्याय';

  @override
  String get adTesterOn => 'या फोनवर चाचणी जाहिराती सुरू आहेत';

  @override
  String get adTesterOff => 'या फोनवर चाचणी जाहिराती बंद आहेत';
}
