// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appTitle => 'IPO Investor';

  @override
  String get retry => 'আবার চেষ্টা করুন';

  @override
  String get close => 'বন্ধ করুন';

  @override
  String get later => 'পরে';

  @override
  String get next => 'পরের';

  @override
  String get skip => 'বাদ দিন';

  @override
  String get getStarted => 'শুরু করুন';

  @override
  String get goHome => 'হোমে যান';

  @override
  String get openInBrowser => 'ব্রাউজারে খুলুন';

  @override
  String get maintenanceTitle => 'একটু পরেই ফিরছি';

  @override
  String get maintenanceMessage =>
      'আমরা IPO Investor আপডেট করছি। কয়েক মিনিট পরে আবার দেখুন।';

  @override
  String get forceUpdateTitle => 'আপডেট জরুরি';

  @override
  String get forceUpdateMessage =>
      'এই ভার্সন আর সাপোর্ট করা হয় না। IPO ট্র্যাক করতে আপডেট করুন।';

  @override
  String get updateNow => 'এখনই আপডেট করুন';

  @override
  String get softUpdateTitle => 'আপডেট উপলব্ধ';

  @override
  String softUpdateMessage(String version) {
    return 'ভার্সন $version তৈরি, নতুন ফিক্স ও উন্নতি সহ।';
  }

  @override
  String get notFoundTitle => 'পেজ পাওয়া যায়নি';

  @override
  String get notFoundMessage => 'এই লিংক অ্যাপে কিছু খোলে না।';

  @override
  String get homeGreeting => 'আজকের IPO';

  @override
  String get quickLinksTitle => 'দেখুন';

  @override
  String get quickLinkIpos => 'সব IPO';

  @override
  String get quickLinkIposHint => 'সাবস্ক্রিপশন, প্রাইস ব্যান্ড ও তারিখ';

  @override
  String get quickLinkAllotment => 'অ্যালটমেন্ট';

  @override
  String get quickLinkAllotmentHint => 'আপনার PAN-এর স্ট্যাটাস দেখুন';

  @override
  String get quickLinkNews => 'খবর';

  @override
  String get quickLinkNewsHint => 'ফাইলিং ও লিস্টিং';

  @override
  String get staleConfig =>
      'সেভ করা তথ্য দেখানো হচ্ছে। রিফ্রেশ করতে নিচে টানুন।';

  @override
  String get errorNetwork => 'ইন্টারনেট নেই। কানেকশন দেখে আবার চেষ্টা করুন।';

  @override
  String get errorServer =>
      'সার্ভার ঠিকমতো সাড়া দেয়নি। একটু পরে চেষ্টা করুন।';

  @override
  String get errorGeneric => 'কিছু একটা গোলমাল হয়েছে। আবার চেষ্টা করুন।';

  @override
  String get onboardingTitle1 => 'প্রতিটি IPO, এক জায়গায়';

  @override
  String get onboardingBody1 =>
      'মেনবোর্ড ও SME ইস্যু — তারিখ, প্রাইস ব্যান্ড ও লট সাইজ সহ।';

  @override
  String get onboardingTitle2 => 'লাইভ সাবস্ক্রিপশন';

  @override
  String get onboardingBody2 => 'লাইভ সাবস্ক্রিপশন, সারাদিন আপডেট।';

  @override
  String get onboardingTitle3 => 'এক ট্যাপে অ্যালটমেন্ট';

  @override
  String get onboardingBody3 =>
      'আপনার PAN একবার সেভ করুন, প্রতিটি অ্যালটমেন্ট অ্যাপ থেকেই দেখুন।';

  @override
  String bannerLabel(String title, int index, int count) {
    return '$title। ব্যানার $index / $count।';
  }

  @override
  String get logoLabel => 'IPO Investor লোগো';

  @override
  String get navHome => 'হোম';

  @override
  String get navIpos => 'IPO';

  @override
  String get iposTitle => 'IPO';

  @override
  String get searchHint => 'নাম, সিম্বল বা প্রাইস খুঁজুন';

  @override
  String get filterAll => 'সব';

  @override
  String get statusOpen => 'খোলা';

  @override
  String get statusLive => 'লাইভ';

  @override
  String get statusUpcoming => 'আসন্ন';

  @override
  String get statusAllotment => 'অ্যালটমেন্ট';

  @override
  String get statusClosed => 'বন্ধ';

  @override
  String get statusListed => 'লিস্টেড';

  @override
  String get boardAll => 'সব বোর্ড';

  @override
  String get boardMainboard => 'মেনবোর্ড';

  @override
  String get boardSme => 'SME';

  @override
  String get sortLabel => 'সাজান';

  @override
  String get sortLive => 'লাইভ ইস্যু আগে';

  @override
  String get sortGmp => 'GMP (বেশি → কম)';

  @override
  String get sortGmpPercent => 'GMP % (বেশি → কম)';

  @override
  String get sortSubscription => 'সাবস্ক্রিপশন (বেশি → কম)';

  @override
  String get sortClosingSoon => 'সবচেয়ে আগে (কাউন্টডাউন)';

  @override
  String get sortIssueSize => 'ইস্যু সাইজ (বড় → ছোট)';

  @override
  String get sortMinInvestment => 'ন্যূনতম বিনিয়োগ (কম → বেশি)';

  @override
  String get sortName => 'কোম্পানি (A → Z)';

  @override
  String get hotGmp => 'উঁচু GMP';

  @override
  String get hotMostSubscribed => 'সবচেয়ে বেশি সাবস্ক্রাইব্ড';

  @override
  String get settingsPrivacy => 'প্রাইভেসি ও ডেটা';

  @override
  String get deleteDataTitle => 'অ্যাকাউন্ট ও ডেটা মুছুন';

  @override
  String get deleteDataSubtitle => 'আমাদের কাছে আপনার যা ডেটা আছে তা মুছুন';

  @override
  String get settingsPrivacyPolicy => 'প্রাইভেসি পলিসি';

  @override
  String get settingsPrivacyPolicySubtitle => 'আমরা আপনার ডেটা কীভাবে সামলাই';

  @override
  String get settingsTerms => 'শর্তাবলী';

  @override
  String get settingsTermsSubtitle => 'IPO Investor ব্যবহারের নিয়ম';

  @override
  String get deleteDataIntro =>
      'এই অ্যাপ সাইন-ইন চায় না, তাই এর নিজস্ব কোনো অ্যাকাউন্ট নেই। আমাদের সার্ভারে এটি শুধু এই ফোনের নোটিফিকেশন রেজিস্ট্রেশন রাখে।';

  @override
  String get deleteDeviceTitle => 'এই ফোন';

  @override
  String get deleteDeviceBody =>
      'আপনার পুশ টোকেন ও অ্যালার্টের পছন্দ। এগুলো মুছলেই এই ফোনে IPO অ্যালার্ট বন্ধ হয়ে যাবে। পরে আবার অ্যালার্ট চালু করতে পারবেন।';

  @override
  String get deleteDeviceAction => 'এই ফোনের ডেটা মুছুন';

  @override
  String get deleteDeviceConfirmTitle => 'এই ফোনের ডেটা মুছবেন?';

  @override
  String get deleteDeviceConfirmBody =>
      'আপনার নোটিফিকেশন রেজিস্ট্রেশন ও অ্যালার্টের পছন্দ আমাদের সার্ভার ও এই ফোন থেকে মুছে যাবে। এটি আর ফেরানো যাবে না।';

  @override
  String get deleteDeviceConfirmAction => 'মুছুন';

  @override
  String get deleteDeviceDone => 'মুছে ফেলা হয়েছে';

  @override
  String get deleteAccountTitle => 'ওয়েবসাইট অ্যাকাউন্ট';

  @override
  String get deleteAccountBody =>
      'আপনি investor.socialriser.com-এ সাইন-ইন করে থাকলে আপনার অ্যাকাউন্ট, সেভ করা PAN ও অ্যালটমেন্ট হিস্ট্রি সেখানেই আছে। ওয়েবসাইটে নিজের অ্যাকাউন্ট পেজ থেকে সেগুলো মুছুন।';

  @override
  String get deleteAccountAction => 'অ্যাকাউন্ট মোছার পেজ খুলুন';

  @override
  String get cancel => 'বাতিল';

  @override
  String get filtersButton => 'ফিল্টার';

  @override
  String filtersActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি ফিল্টার চালু',
      one: '1টি ফিল্টার চালু',
    );
    return '$_temp0';
  }

  @override
  String get filtersClose => 'ফিল্টার বন্ধ করুন';

  @override
  String get filterPeriod => 'সময়কাল';

  @override
  String get periodAll => 'সব সময়';

  @override
  String get periodThisWeek => 'এই সপ্তাহ';

  @override
  String get periodLastWeek => 'গত সপ্তাহ';

  @override
  String get periodThisMonth => 'এই মাস';

  @override
  String get periodLastMonth => 'গত মাস';

  @override
  String get filterStatus => 'স্ট্যাটাস';

  @override
  String get filterPickMany => 'যত খুশি বেছে নিন';

  @override
  String get filterBoard => 'বোর্ড';

  @override
  String get filterTiming => 'সময়';

  @override
  String get closingToday => 'আজ বন্ধ হচ্ছে';

  @override
  String get filterReset => 'রিসেট';

  @override
  String filterShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি IPO দেখান',
      one: '1টি IPO দেখান',
      zero: 'কোনো IPO মেলেনি',
    );
    return '$_temp0';
  }

  @override
  String filterSummary(int shown, int total) {
    return '$totalটির মধ্যে $shownটি IPO';
  }

  @override
  String filterRemove(String name) {
    return '$name সরান';
  }

  @override
  String get noMatches => 'এই ফিল্টারে কোনো IPO মেলেনি।';

  @override
  String get clearFilters => 'ফিল্টার সরান';

  @override
  String get emptyList => 'এখনও দেখানোর মতো কোনো IPO নেই।';

  @override
  String offlineList(String time) {
    return 'অফলাইন। $time সালে সেভ করা তালিকা দেখানো হচ্ছে।';
  }

  @override
  String get opensToday => 'আজ খুলছে';

  @override
  String get opensTomorrow => 'কাল খুলছে';

  @override
  String opensInDays(int count) {
    return '$count দিনে খুলছে';
  }

  @override
  String get lastDay => 'শেষ দিন';

  @override
  String get ringToOpen => 'খুলতে বাকি';

  @override
  String get ringToList => 'লিস্টিং-এ বাকি';

  @override
  String get splitFresh => 'ফ্রেশ';

  @override
  String get splitOfs => 'OFS';

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count দিন বাকি',
      one: '1 দিন বাকি',
    );
    return '$_temp0';
  }

  @override
  String get listsToday => 'আজ লিস্টিং';

  @override
  String get listsTomorrow => 'কাল লিস্টিং';

  @override
  String listsInDays(int count) {
    return '$count দিনে লিস্টিং';
  }

  @override
  String get labelGmp => 'GMP';

  @override
  String get labelSubscription => 'সাবস্ক্রিপশন';

  @override
  String get labelPriceBand => 'প্রাইস ব্যান্ড';

  @override
  String get labelIssueSize => 'ইস্যু সাইজ';

  @override
  String get labelLotSize => 'লট সাইজ';

  @override
  String get labelMinInvestment => 'ন্যূনতম বিনিয়োগ';

  @override
  String get labelEstListing => 'আনুমানিক লিস্টিং';

  @override
  String get labelListedAt => 'লিস্টিং প্রাইস';

  @override
  String get labelFaceValue => 'ফেস ভ্যালু';

  @override
  String get labelRegistrar => 'রেজিস্ট্রার';

  @override
  String get labelListingAt => 'লিস্টিং';

  @override
  String get labelFreshIssue => 'ফ্রেশ ইস্যু';

  @override
  String get labelOfferForSale => 'অফার ফর সেল';

  @override
  String get labelIssueType => 'ইস্যুর ধরন';

  @override
  String get labelSector => 'সেক্টর';

  @override
  String get labelPromoters => 'প্রোমোটার';

  @override
  String shareCount(String count) {
    return '$countটি শেয়ার';
  }

  @override
  String minLotsNote(int lots, String shares) {
    String _temp0 = intl.Intl.pluralLogic(
      lots,
      locale: localeName,
      other: '$lots লট',
      one: '1 লট',
    );
    return '$_temp0 · $sharesটি শেয়ার';
  }

  @override
  String get sectionIssueDetails => 'ইস্যুর বিবরণ';

  @override
  String get sectionTimetable => 'সময়সূচি';

  @override
  String get sectionGmpHistory => 'GMP ইতিহাস';

  @override
  String get sectionSubscription => 'সাবস্ক্রিপশন';

  @override
  String get sectionFinancials => 'আর্থিক তথ্য';

  @override
  String sectionAbout(String name) {
    return '$name সম্পর্কে';
  }

  @override
  String get sectionStrengths => 'শক্তির দিক';

  @override
  String get sectionRisks => 'ঝুঁকি';

  @override
  String get sectionLeadManagers => 'লিড ম্যানেজার';

  @override
  String get stepOpen => 'খোলা';

  @override
  String get stepClose => 'বন্ধ';

  @override
  String get stepAllotment => 'অ্যালটমেন্ট';

  @override
  String get stepRefunds => 'রিফান্ড';

  @override
  String get stepDemat => 'ডিম্যাট ক্রেডিট';

  @override
  String get stepListing => 'লিস্টিং';

  @override
  String get datesTba => 'তারিখ এখনও ঘোষণা হয়নি।';

  @override
  String get gmpEmpty => 'এখনও কোনো GMP নথিভুক্ত হয়নি।';

  @override
  String get gmpDisclaimer =>
      'GMP অনানুষ্ঠানিক এবং শুধু একটি ইঙ্গিত। এটি লিস্টিং প্রাইসের গ্যারান্টি নয়।';

  @override
  String gmpChartLabel(int count, String first, String last) {
    return 'GMP চার্ট, $count দিন। প্রথম ₹$first, সর্বশেষ ₹$last।';
  }

  @override
  String gmpUpdated(String time) {
    return '$time-এ আপডেট';
  }

  @override
  String gmpSinceYesterday(String delta) {
    return 'কাল থেকে $delta';
  }

  @override
  String get subscriptionEmpty =>
      'বিডিং শুরু হলে সাবস্ক্রিপশনের হিসাব দেখা যাবে।';

  @override
  String get catQib => 'QIB';

  @override
  String get catNii => 'NII / HNI';

  @override
  String get catRetail => 'রিটেল';

  @override
  String get catEmployee => 'কর্মচারী';

  @override
  String get catTotal => 'মোট';

  @override
  String get finRevenue => 'রাজস্ব';

  @override
  String get finProfit => 'মুনাফা';

  @override
  String get finAssets => 'সম্পদ';

  @override
  String get finNetWorth => 'নেট ওয়ার্থ';

  @override
  String get finEbitda => 'EBITDA';

  @override
  String get finBorrowing => 'ঋণ';

  @override
  String get finUnit => 'অঙ্ক ₹ কোটিতে';

  @override
  String get actionShare => 'শেয়ার করুন';

  @override
  String get actionCheckAllotment => 'অ্যালটমেন্ট দেখুন';

  @override
  String get actionRegistrar => 'রেজিস্ট্রারের ওয়েবসাইট';

  @override
  String get seeAll => 'সব দেখুন';

  @override
  String get seeMore => 'আরও দেখুন';

  @override
  String get seeLess => 'কম দেখুন';

  @override
  String get homeOpenNow => 'এখন খোলা';

  @override
  String get homeUpcoming => 'আসন্ন';

  @override
  String get homeNoneOpen => 'আজ কোনো ইস্যু খোলা নেই';

  @override
  String get homeNoneUpcoming => 'এখনও কিছু ঘোষণা হয়নি';

  @override
  String homeNext(String name) {
    return 'পরেরটি: $name';
  }

  @override
  String get homeTopGmp => 'টপ GMP';

  @override
  String get homeTopSubscribed => 'সবচেয়ে বেশি সাবস্ক্রাইব্ড';

  @override
  String get homeAllotment => 'আসন্ন অ্যালটমেন্ট';

  @override
  String get allotToday => 'আজ';

  @override
  String get allotTomorrow => 'আগামীকাল';

  @override
  String allotInDays(int count) {
    return '$count দিনে';
  }

  @override
  String get homeLiveTitle => 'লাইভ ও আসন্ন';

  @override
  String get homeListedTitle => 'সম্প্রতি লিস্টেড';

  @override
  String listedOn(String date) {
    return 'লিস্টিং $date';
  }

  @override
  String get labelIssuePrice => 'ইস্যু প্রাইস';

  @override
  String get labelListingGain => 'লিস্টিং গেন';

  @override
  String get labelListingLoss => 'লিস্টিং লস';

  @override
  String get ipoNotFound => 'এই IPO আমাদের তালিকায় নেই।';

  @override
  String get loading => 'লোড হচ্ছে';

  @override
  String get navNews => 'খবর';

  @override
  String get newsTitle => 'IPO খবর';

  @override
  String get newsKicker => 'সারাদিন আপডেট';

  @override
  String get newsLede => 'ভারতীয় IPO-তে আজ কী হচ্ছে, সহজ ভাষায়।';

  @override
  String get newsUnavailable => 'এখনও কোনো খবর নেই। একটু পরে দেখুন।';

  @override
  String get newsDisclaimer =>
      'প্রতিবেদিত তথ্য ও আমাদের নিজস্ব IPO ডেটা থেকে IPO Investor এই লেখাগুলি লিখেছে। এখানকার কিছুই বিনিয়োগ পরামর্শ নয়।';

  @override
  String get newsReadStory => 'আরও পড়ুন';

  @override
  String get newsJustNow => 'এইমাত্র';

  @override
  String newsMinutesAgo(int count) {
    return '$count মিনিট আগে';
  }

  @override
  String newsHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ঘণ্টা আগে',
      one: '1 ঘণ্টা আগে',
    );
    return '$_temp0';
  }

  @override
  String newsDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count দিন আগে',
      one: '1 দিন আগে',
    );
    return '$_temp0';
  }

  @override
  String get newsInTheNews => 'খবরে';

  @override
  String get newsAll => 'সব';

  @override
  String get newsCompanies => 'খবরে থাকা কোম্পানি';

  @override
  String get homeNewsTitle => 'সর্বশেষ খবর';

  @override
  String newsOffline(String time) {
    return 'অফলাইন। $time সালে সেভ করা শিরোনাম দেখানো হচ্ছে।';
  }

  @override
  String get notifTitle => 'নোটিফিকেশন';

  @override
  String get notifTooltip => 'সেটিংস';

  @override
  String get notifAlertsTitle => 'IPO অ্যালার্ট';

  @override
  String get notifOnHere => 'এই ফোনে চালু।';

  @override
  String get notifPitch => 'জরুরি দিনগুলোতে অ্যালার্ট পান, অ্যাপ না খুলেই।';

  @override
  String get notifUnavailable => 'এই বিল্ডে নোটিফিকেশন এখনও সেট করা নেই।';

  @override
  String get notifBlocked =>
      'IPO Investor-এর নোটিফিকেশন বন্ধ আছে। ফোনের সেটিংসে চালু করে ফিরে আসুন।';

  @override
  String get notifOpenSettings => 'সেটিংস খুলুন';

  @override
  String get notifAsks => 'চালু করলে ফোন অনুমতি চাইবে।';

  @override
  String get notifNewIpo => 'নতুন IPO ঘোষণা';

  @override
  String get notifNewIpoHint => 'কোনো আসন্ন IPO প্রথমবার দেখা গেলে।';

  @override
  String get notifOpen => 'IPO খুলছে';

  @override
  String get notifOpenHint => 'বিডিং শুরুর দিন।';

  @override
  String get notifClosing => 'আজ বন্ধ';

  @override
  String get notifClosingHint => 'আবেদনের শেষ দিন।';

  @override
  String get notifAllotment => 'অ্যালটমেন্টের তারিখ';

  @override
  String get notifAllotmentHint =>
      'অ্যালটমেন্ট চূড়ান্ত হওয়ার দিন, দেখার লিংক সহ।';

  @override
  String get notifListing => 'লিস্টিংয়ের তারিখ';

  @override
  String get notifListingHint => 'যে সকালে শেয়ার লিস্ট হয়।';

  @override
  String get notifResult => 'লিস্টিং গেন বা লস';

  @override
  String get notifResultHint =>
      'আসল লিস্টিং প্রাইস বনাম ইস্যু প্রাইস, জানা মাত্র।';

  @override
  String get notifSavedHere => 'এই ফোনে সেভ হয়েছে।';

  @override
  String get notifSaveFailed => 'সেভ হয়নি। কানেকশন দেখে আবার চেষ্টা করুন।';

  @override
  String get notifDeviceId => 'ডিভাইস ID (সাপোর্টের জন্য)';

  @override
  String get notifView => 'দেখুন';

  @override
  String get notifHistoryTitle => 'সাম্প্রতিক অ্যালার্ট';

  @override
  String get notifHistoryHint => 'অ্যাপে পাঠানো শেষ 15টি অ্যালার্ট।';

  @override
  String get notifHistoryEmpty => 'এখনও কোনো অ্যালার্ট পাঠানো হয়নি।';

  @override
  String get notifHistoryError => 'সাম্প্রতিক অ্যালার্ট লোড করা যায়নি।';

  @override
  String get notifHistoryRetry => 'আবার চেষ্টা করুন';

  @override
  String get notifHistoryTooltip => 'নোটিফিকেশন';

  @override
  String get notifHistoryPageTitle => 'নোটিফিকেশন';

  @override
  String get settingsTitle => 'সেটিংস';

  @override
  String get settingsNotifications => 'নোটিফিকেশন';

  @override
  String get settingsAppearance => 'চেহারা';

  @override
  String get settingsTheme => 'থিম';

  @override
  String get settingsThemeSystem => 'সিস্টেম';

  @override
  String get settingsThemeLight => 'লাইট';

  @override
  String get settingsThemeDark => 'ডার্ক';

  @override
  String get settingsThemeHint =>
      'সিস্টেম আপনার ফোনের লাইট বা ডার্ক মোড অনুসরণ করে।';

  @override
  String get settingsAbout => 'অ্যাপ সম্পর্কে';

  @override
  String get settingsVersion => 'অ্যাপ ভার্সন';

  @override
  String get splashTagline =>
      'IPO-র তারিখ, প্রাইস ব্যান্ড ও সাবস্ক্রিপশন এক জায়গায়';

  @override
  String get splashChipDates => 'IPO-র তারিখ';

  @override
  String get splashChipGmp => 'প্রাইস ব্যান্ড';

  @override
  String get splashChipSubscription => 'সাবস্ক্রিপশন';

  @override
  String get notifToday => 'আজ';

  @override
  String get notifYesterday => 'গতকাল';

  @override
  String get playUpdateReady => 'আপডেট তৈরি';

  @override
  String get playUpdateRestart => 'রিস্টার্ট করুন';

  @override
  String get newsArticleDisclaimer =>
      'এই লেখা শুধু তথ্যের জন্য, বিনিয়োগ পরামর্শ নয়।';

  @override
  String get newsViewIpo => 'IPO-র পূর্ণ বিবরণ দেখুন';

  @override
  String get newsArticleMissing => 'এই লেখা এখন পাওয়া যাচ্ছে না।';

  @override
  String get sectionApplicationSizes => 'আবেদনের আকার';

  @override
  String get sectionAllotmentChance => 'অ্যালটমেন্টের সম্ভাবনা';

  @override
  String get sectionDocuments => 'অফার ডকুমেন্ট';

  @override
  String get sectionRegistrarContact => 'রেজিস্ট্রারের যোগাযোগ';

  @override
  String get rungRetailMin => 'রিটেল (ন্যূনতম)';

  @override
  String get rungRetailMax => 'রিটেল (সর্বোচ্চ)';

  @override
  String get rungIndividualMin => 'ব্যক্তিগত (ন্যূনতম)';

  @override
  String get rungShniMin => 'sHNI (ন্যূনতম)';

  @override
  String get rungShniMax => 'sHNI (সর্বোচ্চ)';

  @override
  String get rungBhniMin => 'bHNI (ন্যূনতম)';

  @override
  String get ladderLots => 'লট';

  @override
  String get ladderShares => 'শেয়ার';

  @override
  String get ladderAmount => 'পরিমাণ';

  @override
  String get ladderFoot =>
      'প্রাইস ব্যান্ডের ঊর্ধ্ব দামে। রিটেল ₹2 লাখ পর্যন্ত, sHNI ₹2–10 লাখ, bHNI ₹10 লাখের বেশি।';

  @override
  String get ladderFootSme =>
      'প্রাইস ব্যান্ডের ঊর্ধ্ব দামে। SME-তে ব্যক্তিগত বিনিয়োগকারীরা শুধু ন্যূনতম আবেদন করেন; তার চেয়ে বড় আবেদন HNI (sHNI ₹10 লাখ পর্যন্ত)।';

  @override
  String get catShni => 'sNII · ₹2L–₹10L';

  @override
  String get catBhni => 'bNII · ₹10L-এর বেশি';

  @override
  String get catEmployeeShort => 'কর্মচারী';

  @override
  String get catShareholder => 'শেয়ারহোল্ডার';

  @override
  String get bookBid => 'বিড';

  @override
  String get bookApplications => 'আবেদন';

  @override
  String get bookDemand => 'চাহিদা';

  @override
  String get bookTitle => 'ক্যাটেগরি অনুযায়ী বিডিং';

  @override
  String bookFootNse(String at) {
    return 'NSE-তে বিড, $at পর্যন্ত। sNII ও bNII, NII-র অংশ। চাহিদা প্রাইস ব্যান্ডের ঊর্ধ্ব দামে।';
  }

  @override
  String bookFootAll(String at) {
    return 'NSE ও BSE মিলিয়ে বিড, $at পর্যন্ত। sNII ও bNII, NII-র অংশ। চাহিদা প্রাইস ব্যান্ডের ঊর্ধ্ব দামে।';
  }

  @override
  String chanceOneIn(String count) {
    return 'কমপক্ষে $count-এ 1';
  }

  @override
  String get chanceAll => 'প্রতিটি বৈধ আবেদনে শেয়ার পাওয়া উচিত';

  @override
  String get chanceHigh => 'বেশি';

  @override
  String get chanceGood => 'ভালো';

  @override
  String get chanceLow => 'কম';

  @override
  String get chanceVeryLow => 'খুব কম';

  @override
  String get chanceRetail => 'রিটেল';

  @override
  String get chanceShni => 'sHNI';

  @override
  String get docRhp => 'রেড হেরিং প্রসপেক্টাস';

  @override
  String get docRatios => 'ইস্যু প্রাইসের ভিত্তি';

  @override
  String get docAnchor => 'অ্যাঙ্কর অ্যালোকেশন';

  @override
  String get docForms => 'আবেদন ফর্ম';

  @override
  String get labelContact => 'যোগাযোগ';

  @override
  String get labelAddress => 'ঠিকানা';

  @override
  String get zoneIndividual => 'ব্যক্তিগত';

  @override
  String get zoneBhni => 'bHNI';

  @override
  String get demandShareTitle => 'টাকা কোথায় লেগেছে';

  @override
  String get demandTotal => 'মোট চাহিদা';

  @override
  String applicationsCount(String count) {
    return '$countটি আবেদন';
  }

  @override
  String get chanceNoteAll =>
      'প্রতিটি ক্যাটেগরির সাবস্ক্রিপশন থেকে, ন্যূনতম আবেদনের হিসাবে। আসল সম্ভাবনা একটু ভালো, কারণ কিছু আবেদনকারী একাধিক লটের জন্য বিড করেন।';

  @override
  String lotsExact(String count) {
    return '$count লট';
  }

  @override
  String lotsRange(String from, String to) {
    return '$from–$to লট';
  }

  @override
  String lotsFrom(String count) {
    return '$count+ লট';
  }

  @override
  String get sortPrice => 'দাম (বেশি → কম)';

  @override
  String get sortOpenDate => 'খোলার তারিখ (নতুন আগে)';

  @override
  String get sortCloseDate => 'বন্ধের তারিখ (নতুন আগে)';

  @override
  String get sortAllotmentDate => 'অ্যালটমেন্টের তারিখ (নতুন আগে)';

  @override
  String get sortListingDate => 'লিস্টিংয়ের তারিখ (নতুন আগে)';

  @override
  String get applicationsTitle => 'আবেদন';

  @override
  String applicationsUpTo(String count) {
    return '≤ $count';
  }

  @override
  String get applicationsReported => 'NSE-র তথ্য অনুযায়ী';

  @override
  String applicationsMinimum(String lots) {
    return 'সবচেয়ে ছোট আবেদন: $lots';
  }

  @override
  String get applicationsFoot =>
      '≤ মানে সর্বোচ্চ সম্ভাব্য: বিড করা শেয়ারকে ওই ক্যাটেগরির সবচেয়ে ছোট আবেদন দিয়ে ভাগ করে। যিনি বেশি বিড করেছেন, তাঁর জন্য আসল সংখ্যা কম হয়।';

  @override
  String get sectionKeyIndicators => 'মূল সূচক';

  @override
  String get kpiRoe => 'ROE';

  @override
  String get kpiRoce => 'ROCE';

  @override
  String get kpiRonw => 'RoNW';

  @override
  String get kpiDebtEquity => 'ঋণ / ইকুইটি';

  @override
  String get kpiPatMargin => 'PAT মার্জিন';

  @override
  String get kpiEbitdaMargin => 'EBITDA মার্জিন';

  @override
  String get kpiPriceToBook => 'প্রাইস টু বুক';

  @override
  String get kpiNegative => 'নেগেটিভ';

  @override
  String get valuationTitle => 'ভ্যালুয়েশন';

  @override
  String get valuationPre => 'ইস্যুর আগে';

  @override
  String get valuationPost => 'ইস্যুর পরে';

  @override
  String get valuationEps => 'EPS';

  @override
  String get valuationPe => 'P/E';

  @override
  String get valuationPromoter => 'প্রোমোটার হোল্ডিং';

  @override
  String get valuationMarketCap => 'মার্কেট ক্যাপ';

  @override
  String get peersTitle => 'লিস্টেড প্রতিদ্বন্দ্বী, RHP থেকে';

  @override
  String get peersPe => 'P/E';

  @override
  String get peersRonw => 'RoNW';

  @override
  String get peersEps => 'EPS';

  @override
  String get peersThisIpo => 'এই IPO';

  @override
  String get peersNoPe => 'RHP-তে ইস্যুয়ারের P/E নেই';

  @override
  String get kpiFoot =>
      'কোম্পানি তার অফার ডকুমেন্টে যেমন জানিয়েছে। এগুলি ইস্যুয়ারের নিজস্ব হিসাব, আমাদের রেটিং নয়।';

  @override
  String get settingsHelpTitle => 'সাহায্য ও মতামত';

  @override
  String get settingsRateApp => 'অ্যাপটি রেট করুন';

  @override
  String get settingsRateAppSubtitle =>
      'Google Play-তে রিভিউ দিলে অন্যরা আমাদের খুঁজে পায়';

  @override
  String get settingsShareApp => 'অ্যাপ শেয়ার করুন';

  @override
  String get settingsShareAppSubtitle => 'IPO Investor কোনো বন্ধুকে পাঠান';

  @override
  String settingsShareMessage(String url) {
    return 'IPO-র সাবস্ক্রিপশন, অ্যালটমেন্টের সম্ভাবনা ও লিস্টিংয়ের তারিখ এক অ্যাপে: $url';
  }

  @override
  String get settingsFaq => 'প্রশ্নোত্তর (FAQ)';

  @override
  String get settingsFaqSubtitle =>
      'সাবস্ক্রিপশন, অ্যালটমেন্ট আরও অনেক কিছু, সহজ ভাষায়';

  @override
  String get settingsSupport => 'সাহায্য ও সাপোর্ট';

  @override
  String get settingsSupportSubtitle => 'ভুল তথ্য বা কোনো সমস্যা জানান';

  @override
  String get liveTitle => 'লাইভ দেখুন';

  @override
  String get livePhaseOpen => 'লাইভ';

  @override
  String get livePhasePreOpen => 'প্রি-ওপেন';

  @override
  String get livePhaseBefore => 'সকাল 9:15-এ খুলবে';

  @override
  String get livePhaseClosed => 'বাজার বন্ধ';

  @override
  String get livePhaseWeekend => 'সপ্তাহান্তে বন্ধ';

  @override
  String liveUpdated(String time) {
    return '$time পর্যন্ত';
  }

  @override
  String liveStale(String time) {
    return 'আমাদের কাছে শেষ দাম, $time-এর';
  }

  @override
  String get liveOpen => 'ওপেন';

  @override
  String get liveHigh => 'দিনের হাই';

  @override
  String get liveLow => 'দিনের লো';

  @override
  String get livePrevClose => 'আগের ক্লোজ';

  @override
  String get liveVolume => 'ভলিউম';

  @override
  String get liveListingHigh => 'লিস্টিংয়ের পর হাই';

  @override
  String get liveListingLow => 'লিস্টিংয়ের পর লো';

  @override
  String liveVsIssue(String change, String price) {
    return 'ইস্যু প্রাইস $price থেকে $change';
  }

  @override
  String get liveRange5m => '5 মিনিট';

  @override
  String get liveRange15m => '15 মিনিট';

  @override
  String get liveRangeDaily => 'দৈনিক';

  @override
  String get liveNoChart => 'শেয়ারে ট্রেডিং শুরু হলেই চার্ট দেখা যাবে।';

  @override
  String get liveUnavailable => 'লাইভ দাম এখন পাওয়া যাচ্ছে না।';

  @override
  String get liveFoot =>
      'NSE-তে শেষ ট্রেড হওয়া দাম। বাজার খোলা থাকলে প্রতি 30 সেকেন্ডে রিফ্রেশ হয়।';

  @override
  String get settingsLanguage => 'ভাষা';

  @override
  String get settingsLanguageSystem => 'ফোনের ভাষা';

  @override
  String get updateYourVersion => 'আপনার ভার্সন';

  @override
  String get updateNewVersion => 'নতুন ভার্সন';

  @override
  String get updatePointQuick => 'এক মিনিটেরও কম সময় লাগে';

  @override
  String get updatePointSafe => 'আপনার অ্যালার্ট ও সেটিংস যেমন আছে তেমনই থাকবে';

  @override
  String get updatePointFree => 'Google Play-তে বিনামূল্যে';

  @override
  String get playUpdateReadyMessage => 'ইনস্টল শেষ করতে রিস্টার্ট করুন।';

  @override
  String get adLabel => 'বিজ্ঞাপন';

  @override
  String get adChoices => 'বিজ্ঞাপনের পছন্দ';

  @override
  String get adTesterOn => 'এই ফোনে টেস্ট বিজ্ঞাপন চালু আছে';

  @override
  String get adTesterOff => 'এই ফোনে টেস্ট বিজ্ঞাপন বন্ধ আছে';
}
