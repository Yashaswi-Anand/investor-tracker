// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'IPO Investor';

  @override
  String get retry => 'Try again';

  @override
  String get close => 'Close';

  @override
  String get later => 'Later';

  @override
  String get next => 'Next';

  @override
  String get skip => 'Skip';

  @override
  String get getStarted => 'Get started';

  @override
  String get goHome => 'Go to home';

  @override
  String get openInBrowser => 'Open in browser';

  @override
  String get maintenanceTitle => 'Back shortly';

  @override
  String get maintenanceMessage =>
      'We\'re updating IPO Investor. Please check again in a few minutes.';

  @override
  String get forceUpdateTitle => 'Update required';

  @override
  String get forceUpdateMessage =>
      'This version is no longer supported. Update to keep tracking IPOs.';

  @override
  String get updateNow => 'Update now';

  @override
  String get softUpdateTitle => 'Update available';

  @override
  String softUpdateMessage(String version) {
    return 'Version $version is ready, with fixes and improvements.';
  }

  @override
  String get notFoundTitle => 'Page not found';

  @override
  String get notFoundMessage => 'This link doesn\'t open anything in the app.';

  @override
  String get homeGreeting => 'IPOs today';

  @override
  String get quickLinksTitle => 'Explore';

  @override
  String get quickLinkIpos => 'All IPOs';

  @override
  String get quickLinkIposHint => 'Subscription, price band and dates';

  @override
  String get quickLinkAllotment => 'Allotment';

  @override
  String get quickLinkAllotmentHint => 'Check your PAN\'s status';

  @override
  String get quickLinkNews => 'News';

  @override
  String get quickLinkNewsHint => 'Filings and listings';

  @override
  String get staleConfig => 'Showing saved content. Pull down to refresh.';

  @override
  String get errorNetwork =>
      'No connection. Check your internet and try again.';

  @override
  String get errorServer =>
      'The server didn\'t respond properly. Try again shortly.';

  @override
  String get errorGeneric => 'Something went wrong. Try again.';

  @override
  String get onboardingTitle1 => 'Every IPO, one place';

  @override
  String get onboardingBody1 =>
      'Mainboard and SME issues with dates, price bands and lot sizes.';

  @override
  String get onboardingTitle2 => 'Live subscription';

  @override
  String get onboardingBody2 =>
      'Live subscription by investor category, updated through the day.';

  @override
  String get onboardingTitle3 => 'Allotment in one tap';

  @override
  String get onboardingBody3 =>
      'Save your PANs once and check every allotment from the app.';

  @override
  String bannerLabel(String title, int index, int count) {
    return '$title. Banner $index of $count.';
  }

  @override
  String get logoLabel => 'IPO Investor logo';

  @override
  String get navHome => 'Home';

  @override
  String get navIpos => 'IPOs';

  @override
  String get iposTitle => 'IPOs';

  @override
  String get searchHint => 'Search name, symbol or price';

  @override
  String get filterAll => 'All';

  @override
  String get statusOpen => 'Open';

  @override
  String get statusLive => 'Live';

  @override
  String get statusUpcoming => 'Upcoming';

  @override
  String get statusAllotment => 'Allotment';

  @override
  String get statusClosed => 'Closed';

  @override
  String get statusListed => 'Listed';

  @override
  String get boardAll => 'All boards';

  @override
  String get boardMainboard => 'Mainboard';

  @override
  String get boardSme => 'SME';

  @override
  String get sortLabel => 'Sort';

  @override
  String get sortLive => 'Live issues first';

  @override
  String get sortGmp => 'GMP (high → low)';

  @override
  String get sortGmpPercent => 'GMP % (high → low)';

  @override
  String get sortSubscription => 'Subscription (high → low)';

  @override
  String get sortClosingSoon => 'Soonest first (countdown)';

  @override
  String get sortIssueSize => 'Issue size (large → small)';

  @override
  String get sortMinInvestment => 'Min investment (low → high)';

  @override
  String get sortName => 'Company (A → Z)';

  @override
  String get hotGmp => 'High GMP';

  @override
  String get hotMostSubscribed => 'Most subscribed';

  @override
  String get settingsPrivacy => 'Privacy & data';

  @override
  String get deleteDataTitle => 'Delete account & data';

  @override
  String get deleteDataSubtitle => 'Remove what we hold about you';

  @override
  String get settingsPrivacyPolicy => 'Privacy policy';

  @override
  String get settingsPrivacyPolicySubtitle => 'How we handle your data';

  @override
  String get settingsTerms => 'Terms & conditions';

  @override
  String get settingsTermsSubtitle => 'The rules for using IPO Investor';

  @override
  String get deleteDataIntro =>
      'This app doesn\'t ask you to sign in, so it has no account of its own. The only thing it keeps on our servers is this phone\'s notification registration.';

  @override
  String get deleteDeviceTitle => 'This phone';

  @override
  String get deleteDeviceBody =>
      'Your push token and alert choices. Deleting them turns IPO alerts off on this phone straight away. You can switch alerts on again later.';

  @override
  String get deleteDeviceAction => 'Delete this phone\'s data';

  @override
  String get deleteDeviceConfirmTitle => 'Delete this phone\'s data?';

  @override
  String get deleteDeviceConfirmBody =>
      'Your notification registration and alert choices will be deleted from our servers and this phone. This can\'t be undone.';

  @override
  String get deleteDeviceConfirmAction => 'Delete';

  @override
  String get deleteDeviceDone => 'Deleted';

  @override
  String get deleteAccountTitle => 'Website account';

  @override
  String get deleteAccountBody =>
      'If you signed in on investor.socialriser.com, your account, saved PANs and allotment history are held there. Delete them from your account page on the website.';

  @override
  String get deleteAccountAction => 'Open account deletion page';

  @override
  String get cancel => 'Cancel';

  @override
  String get filtersButton => 'Filters';

  @override
  String filtersActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filters on',
      one: '1 filter on',
    );
    return '$_temp0';
  }

  @override
  String get filtersClose => 'Close filters';

  @override
  String get filterPeriod => 'Period';

  @override
  String get periodAll => 'All time';

  @override
  String get periodThisWeek => 'This week';

  @override
  String get periodLastWeek => 'Last week';

  @override
  String get periodThisMonth => 'This month';

  @override
  String get periodLastMonth => 'Last month';

  @override
  String get filterStatus => 'Status';

  @override
  String get filterPickMany => 'Pick as many as you like';

  @override
  String get filterBoard => 'Board';

  @override
  String get filterTiming => 'Timing';

  @override
  String get closingToday => 'Closing today';

  @override
  String get filterReset => 'Reset';

  @override
  String filterShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count IPOs',
      one: 'Show 1 IPO',
      zero: 'No IPOs match',
    );
    return '$_temp0';
  }

  @override
  String filterSummary(int shown, int total) {
    return '$shown of $total IPOs';
  }

  @override
  String filterRemove(String name) {
    return 'Remove $name';
  }

  @override
  String get noMatches => 'No IPOs match these filters.';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get emptyList => 'No IPOs to show yet.';

  @override
  String offlineList(String time) {
    return 'Offline. Showing the list saved $time.';
  }

  @override
  String get opensToday => 'Opens today';

  @override
  String get opensTomorrow => 'Opens tomorrow';

  @override
  String opensInDays(int count) {
    return 'Opens in $count days';
  }

  @override
  String get lastDay => 'Last day';

  @override
  String get ringToOpen => 'to open';

  @override
  String get ringToList => 'to listing';

  @override
  String get splitFresh => 'Fresh';

  @override
  String get splitOfs => 'OFS';

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String get listsToday => 'Lists today';

  @override
  String get listsTomorrow => 'Lists tomorrow';

  @override
  String listsInDays(int count) {
    return 'Lists in $count days';
  }

  @override
  String get labelGmp => 'GMP';

  @override
  String get labelSubscription => 'Subscription';

  @override
  String get labelPriceBand => 'Price band';

  @override
  String get labelIssueSize => 'Issue size';

  @override
  String get labelLotSize => 'Lot size';

  @override
  String get labelMinInvestment => 'Min investment';

  @override
  String get labelEstListing => 'Est. listing';

  @override
  String get labelListedAt => 'Listed at';

  @override
  String get labelFaceValue => 'Face value';

  @override
  String get labelRegistrar => 'Registrar';

  @override
  String get labelListingAt => 'Listing at';

  @override
  String get labelFreshIssue => 'Fresh issue';

  @override
  String get labelOfferForSale => 'Offer for sale';

  @override
  String get labelIssueType => 'Issue type';

  @override
  String get labelSector => 'Sector';

  @override
  String get labelPromoters => 'Promoters';

  @override
  String shareCount(String count) {
    return '$count shares';
  }

  @override
  String minLotsNote(int lots, String shares) {
    String _temp0 = intl.Intl.pluralLogic(
      lots,
      locale: localeName,
      other: '$lots lots',
      one: '1 lot',
    );
    return '$_temp0 · $shares shares';
  }

  @override
  String get sectionIssueDetails => 'Issue details';

  @override
  String get sectionTimetable => 'Timetable';

  @override
  String get sectionGmpHistory => 'GMP history';

  @override
  String get sectionSubscription => 'Subscription';

  @override
  String get sectionFinancials => 'Financials';

  @override
  String sectionAbout(String name) {
    return 'About $name';
  }

  @override
  String get sectionStrengths => 'Strengths';

  @override
  String get sectionRisks => 'Risks';

  @override
  String get sectionLeadManagers => 'Lead managers';

  @override
  String get stepOpen => 'Open';

  @override
  String get stepClose => 'Close';

  @override
  String get stepAllotment => 'Allotment';

  @override
  String get stepRefunds => 'Refunds';

  @override
  String get stepDemat => 'Demat credit';

  @override
  String get stepListing => 'Listing';

  @override
  String get datesTba => 'Dates not announced yet.';

  @override
  String get gmpEmpty => 'No GMP recorded yet.';

  @override
  String get gmpDisclaimer =>
      'GMP is unofficial and only indicative. It does not guarantee the listing price.';

  @override
  String gmpChartLabel(int count, String first, String last) {
    return 'GMP chart, $count days. First ₹$first, latest ₹$last.';
  }

  @override
  String gmpUpdated(String time) {
    return 'Updated $time';
  }

  @override
  String gmpSinceYesterday(String delta) {
    return '$delta since yesterday';
  }

  @override
  String get subscriptionEmpty =>
      'Subscription figures appear once bidding opens.';

  @override
  String get catQib => 'QIB';

  @override
  String get catNii => 'NII / HNI';

  @override
  String get catRetail => 'Retail';

  @override
  String get catEmployee => 'Employee';

  @override
  String get catTotal => 'Total';

  @override
  String get finRevenue => 'Revenue';

  @override
  String get finProfit => 'Profit';

  @override
  String get finAssets => 'Assets';

  @override
  String get finNetWorth => 'Net worth';

  @override
  String get finEbitda => 'EBITDA';

  @override
  String get finBorrowing => 'Borrowings';

  @override
  String get finUnit => 'Figures in ₹ crore';

  @override
  String get actionShare => 'Share';

  @override
  String get actionCheckAllotment => 'Check allotment';

  @override
  String get actionRegistrar => 'Registrar website';

  @override
  String get seeAll => 'See all';

  @override
  String get seeMore => 'See more';

  @override
  String get seeLess => 'See less';

  @override
  String get homeOpenNow => 'Open now';

  @override
  String get homeUpcoming => 'Upcoming';

  @override
  String get homeNoneOpen => 'No issue open today';

  @override
  String get homeNoneUpcoming => 'Nothing announced yet';

  @override
  String homeNext(String name) {
    return 'Next: $name';
  }

  @override
  String get homeTopGmp => 'Top GMP';

  @override
  String get homeTopSubscribed => 'Top subscribed';

  @override
  String get homeAllotment => 'Upcoming allotment';

  @override
  String get allotToday => 'Today';

  @override
  String get allotTomorrow => 'Tomorrow';

  @override
  String allotInDays(int count) {
    return 'In $count days';
  }

  @override
  String get homeLiveTitle => 'Live and upcoming';

  @override
  String get homeListedTitle => 'Recently listed';

  @override
  String listedOn(String date) {
    return 'Listed $date';
  }

  @override
  String get labelIssuePrice => 'Issue price';

  @override
  String get labelListingGain => 'Listing gain';

  @override
  String get labelListingLoss => 'Listing loss';

  @override
  String get ipoNotFound => 'This IPO isn\'t in our list.';

  @override
  String get loading => 'Loading';

  @override
  String get navNews => 'News';

  @override
  String get newsTitle => 'IPO news';

  @override
  String get newsKicker => 'Updated through the day';

  @override
  String get newsLede =>
      'What is happening in Indian IPOs today, explained simply.';

  @override
  String get newsUnavailable => 'No news yet. Check back soon.';

  @override
  String get newsDisclaimer =>
      'Articles are written by IPO Investor from reported facts and our own IPO data. Nothing here is investment advice.';

  @override
  String get newsReadStory => 'Read more';

  @override
  String get newsJustNow => 'Just now';

  @override
  String newsMinutesAgo(int count) {
    return '$count min ago';
  }

  @override
  String newsHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String newsDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get newsInTheNews => 'In the news';

  @override
  String get newsAll => 'All';

  @override
  String get newsCompanies => 'Companies in the news';

  @override
  String get homeNewsTitle => 'Latest news';

  @override
  String newsOffline(String time) {
    return 'Offline. Showing headlines saved $time.';
  }

  @override
  String get notifTitle => 'Notifications';

  @override
  String get notifTooltip => 'Settings';

  @override
  String get notifAlertsTitle => 'IPO alerts';

  @override
  String get notifOnHere => 'On for this phone.';

  @override
  String get notifPitch =>
      'Get an alert on the days that matter, without opening the app.';

  @override
  String get notifUnavailable =>
      'Notifications aren\'t set up in this build yet.';

  @override
  String get notifBlocked =>
      'Notifications are blocked for IPO Investor. Allow them in your phone\'s settings, then come back.';

  @override
  String get notifOpenSettings => 'Open settings';

  @override
  String get notifAsks =>
      'Your phone will ask for permission when you turn this on.';

  @override
  String get notifNewIpo => 'New IPO announced';

  @override
  String get notifNewIpoHint => 'When an upcoming IPO first appears.';

  @override
  String get notifOpen => 'IPO opens';

  @override
  String get notifOpenHint => 'The day bidding starts.';

  @override
  String get notifClosing => 'Closes today';

  @override
  String get notifClosingHint => 'The last day to apply.';

  @override
  String get notifAllotment => 'Allotment date';

  @override
  String get notifAllotmentHint =>
      'The day allotment is finalised, with a link to check.';

  @override
  String get notifListing => 'Listing date';

  @override
  String get notifListingHint => 'The morning shares list.';

  @override
  String get notifResult => 'Listing gain or loss';

  @override
  String get notifResultHint =>
      'The actual listing price against the issue price, once known.';

  @override
  String get notifSavedHere => 'Saved on this phone.';

  @override
  String get notifSaveFailed =>
      'Couldn\'t save. Check your connection and try again.';

  @override
  String get notifDeviceId => 'Device ID (for support)';

  @override
  String get notifView => 'View';

  @override
  String get notifHistoryTitle => 'Recent alerts';

  @override
  String get notifHistoryHint => 'The last 15 alerts sent to the app.';

  @override
  String get notifHistoryEmpty => 'No alerts have been sent yet.';

  @override
  String get notifHistoryError => 'Could not load recent alerts.';

  @override
  String get notifHistoryRetry => 'Try again';

  @override
  String get notifHistoryTooltip => 'Notifications';

  @override
  String get notifHistoryPageTitle => 'Notifications';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsThemeHint =>
      'System follows your phone\'s light or dark mode.';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsVersion => 'App version';

  @override
  String get splashTagline =>
      'IPO dates, price band and subscription in one place';

  @override
  String get splashChipDates => 'IPO dates';

  @override
  String get splashChipGmp => 'Price band';

  @override
  String get splashChipSubscription => 'Subscription';

  @override
  String get notifToday => 'Today';

  @override
  String get notifYesterday => 'Yesterday';

  @override
  String get playUpdateReady => 'Update ready';

  @override
  String get playUpdateRestart => 'Restart';

  @override
  String get newsArticleDisclaimer =>
      'This article is for information only and is not investment advice.';

  @override
  String get newsViewIpo => 'View IPO details';

  @override
  String get newsArticleMissing => 'This article isn\'t available right now.';

  @override
  String get sectionApplicationSizes => 'Application sizes';

  @override
  String get sectionAllotmentChance => 'Chance of allotment';

  @override
  String get sectionDocuments => 'Offer documents';

  @override
  String get sectionRegistrarContact => 'Registrar contact';

  @override
  String get rungRetailMin => 'Retail (min)';

  @override
  String get rungRetailMax => 'Retail (max)';

  @override
  String get rungIndividualMin => 'Individual (min)';

  @override
  String get rungShniMin => 'sHNI (min)';

  @override
  String get rungShniMax => 'sHNI (max)';

  @override
  String get rungBhniMin => 'bHNI (min)';

  @override
  String get ladderLots => 'Lots';

  @override
  String get ladderShares => 'Shares';

  @override
  String get ladderAmount => 'Amount';

  @override
  String get ladderFoot =>
      'Priced at the top of the band. Retail up to ₹2 lakh, sHNI ₹2–10 lakh, bHNI above ₹10 lakh.';

  @override
  String get ladderFootSme =>
      'Priced at the top of the band. On SME, individuals apply for the minimum only; anything larger is HNI (sHNI up to ₹10 lakh).';

  @override
  String get catShni => 'sNII · ₹2L–₹10L';

  @override
  String get catBhni => 'bNII · above ₹10L';

  @override
  String get catEmployeeShort => 'Employee';

  @override
  String get catShareholder => 'Shareholder';

  @override
  String get bookBid => 'Bid for';

  @override
  String get bookApplications => 'Applications';

  @override
  String get bookDemand => 'Demand';

  @override
  String get bookTitle => 'Category-wise bidding';

  @override
  String bookFootNse(String at) {
    return 'Bids on NSE, as at $at. sNII and bNII are parts of NII. Demand is at the top of the band.';
  }

  @override
  String bookFootAll(String at) {
    return 'Bids across NSE and BSE, as at $at. sNII and bNII are parts of NII. Demand is at the top of the band.';
  }

  @override
  String chanceOneIn(String count) {
    return 'At least 1 in $count';
  }

  @override
  String get chanceAll => 'Every valid application should get shares';

  @override
  String get chanceHigh => 'High';

  @override
  String get chanceGood => 'Good';

  @override
  String get chanceLow => 'Low';

  @override
  String get chanceVeryLow => 'Very low';

  @override
  String get chanceRetail => 'Retail';

  @override
  String get chanceShni => 'sHNI';

  @override
  String get docRhp => 'Red Herring Prospectus';

  @override
  String get docRatios => 'Basis of Issue Price';

  @override
  String get docAnchor => 'Anchor Allocation';

  @override
  String get docForms => 'Application Form';

  @override
  String get labelContact => 'Contact';

  @override
  String get labelAddress => 'Address';

  @override
  String get zoneIndividual => 'Individual';

  @override
  String get zoneBhni => 'bHNI';

  @override
  String get demandShareTitle => 'Where the money is';

  @override
  String get demandTotal => 'total demand';

  @override
  String applicationsCount(String count) {
    return '$count applications';
  }

  @override
  String get chanceNoteAll =>
      'Worked out from each category\'s subscription for a minimum application. Real odds are a little better, because some applicants bid for more than one lot.';

  @override
  String lotsExact(String count) {
    return '$count lots';
  }

  @override
  String lotsRange(String from, String to) {
    return '$from–$to lots';
  }

  @override
  String lotsFrom(String count) {
    return '$count+ lots';
  }

  @override
  String get sortPrice => 'Price (high → low)';

  @override
  String get sortOpenDate => 'Open date (latest first)';

  @override
  String get sortCloseDate => 'Close date (latest first)';

  @override
  String get sortAllotmentDate => 'Allotment date (latest first)';

  @override
  String get sortListingDate => 'Listing date (latest first)';

  @override
  String get applicationsTitle => 'Applications';

  @override
  String applicationsUpTo(String count) {
    return '≤ $count';
  }

  @override
  String get applicationsReported => 'As reported by NSE';

  @override
  String applicationsMinimum(String lots) {
    return 'Smallest application: $lots';
  }

  @override
  String get applicationsFoot =>
      '≤ is the most there could be: the shares bid divided by the smallest application in that category. Anyone who bid more makes the real count lower.';

  @override
  String get sectionKeyIndicators => 'Key indicators';

  @override
  String get kpiRoe => 'ROE';

  @override
  String get kpiRoce => 'ROCE';

  @override
  String get kpiRonw => 'RoNW';

  @override
  String get kpiDebtEquity => 'Debt / Equity';

  @override
  String get kpiPatMargin => 'PAT margin';

  @override
  String get kpiEbitdaMargin => 'EBITDA margin';

  @override
  String get kpiPriceToBook => 'Price to book';

  @override
  String get kpiNegative => 'Negative';

  @override
  String get valuationTitle => 'Valuation';

  @override
  String get valuationPre => 'Pre-issue';

  @override
  String get valuationPost => 'Post-issue';

  @override
  String get valuationEps => 'EPS';

  @override
  String get valuationPe => 'P/E';

  @override
  String get valuationPromoter => 'Promoter holding';

  @override
  String get valuationMarketCap => 'Market cap';

  @override
  String get peersTitle => 'Listed peers, from the RHP';

  @override
  String get peersPe => 'P/E';

  @override
  String get peersRonw => 'RoNW';

  @override
  String get peersEps => 'EPS';

  @override
  String get peersThisIpo => 'This IPO';

  @override
  String get peersNoPe => 'No P/E for the issuer in the RHP';

  @override
  String get kpiFoot =>
      'As the company states them in its offer document. These are the issuer\'s own figures, not a rating.';

  @override
  String get settingsHelpTitle => 'Help & feedback';

  @override
  String get settingsRateApp => 'Rate the app';

  @override
  String get settingsRateAppSubtitle =>
      'A review on Google Play helps others find us';

  @override
  String get settingsShareApp => 'Share the app';

  @override
  String get settingsShareAppSubtitle => 'Send IPO Investor to a friend';

  @override
  String settingsShareMessage(String url) {
    return 'Track IPO subscription, allotment odds and listing dates in one app: $url';
  }

  @override
  String get settingsFaq => 'FAQs';

  @override
  String get settingsFaqSubtitle =>
      'Subscription, allotment and more, explained';

  @override
  String get settingsSupport => 'Help & support';

  @override
  String get settingsSupportSubtitle => 'Report a wrong figure or a problem';

  @override
  String get liveTitle => 'Watch live';

  @override
  String get livePhaseOpen => 'Live';

  @override
  String get livePhasePreOpen => 'Pre-open';

  @override
  String get livePhaseBefore => 'Opens 9:15 AM';

  @override
  String get livePhaseClosed => 'Market closed';

  @override
  String get livePhaseWeekend => 'Closed for the weekend';

  @override
  String liveUpdated(String time) {
    return 'As of $time';
  }

  @override
  String liveStale(String time) {
    return 'Last price we have, from $time';
  }

  @override
  String get liveOpen => 'Open';

  @override
  String get liveHigh => 'Day high';

  @override
  String get liveLow => 'Day low';

  @override
  String get livePrevClose => 'Prev. close';

  @override
  String get liveVolume => 'Volume';

  @override
  String get liveListingHigh => 'High since listing';

  @override
  String get liveListingLow => 'Low since listing';

  @override
  String liveVsIssue(String change, String price) {
    return '$change vs issue price $price';
  }

  @override
  String get liveRange5m => '5 min';

  @override
  String get liveRange15m => '15 min';

  @override
  String get liveRangeDaily => 'Daily';

  @override
  String get liveNoChart => 'The chart fills in once the stock has traded.';

  @override
  String get liveUnavailable => 'The live price isn\'t available right now.';

  @override
  String get liveFoot =>
      'Last traded price on NSE. Refreshes every 30 seconds while the market is open.';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSystem => 'Phone\'s language';

  @override
  String get updateYourVersion => 'Your version';

  @override
  String get updateNewVersion => 'New version';

  @override
  String get updatePointQuick => 'Takes less than a minute';

  @override
  String get updatePointSafe => 'Your alerts and settings stay as they are';

  @override
  String get updatePointFree => 'Free on Google Play';

  @override
  String get playUpdateReadyMessage => 'Restart to finish installing.';

  @override
  String get adLabel => 'Advertisement';

  @override
  String get adChoices => 'Advertising choices';

  @override
  String get adTesterOn => 'Test ads are on for this phone';

  @override
  String get adTesterOff => 'Test ads are off for this phone';
}
