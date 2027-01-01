import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';
import 'app_localizations_gu.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_kn.dart';
import 'app_localizations_ml.dart';
import 'app_localizations_mr.dart';
import 'app_localizations_pa.dart';
import 'app_localizations_ta.dart';
import 'app_localizations_te.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en'),
    Locale('gu'),
    Locale('hi'),
    Locale('kn'),
    Locale('ml'),
    Locale('mr'),
    Locale('pa'),
    Locale('ta'),
    Locale('te'),
  ];

  /// App name, shown where the server has not set one.
  ///
  /// In en, this message translates to:
  /// **'IPO Investor'**
  String get appTitle;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get later;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @goHome.
  ///
  /// In en, this message translates to:
  /// **'Go to home'**
  String get goHome;

  /// No description provided for @openInBrowser.
  ///
  /// In en, this message translates to:
  /// **'Open in browser'**
  String get openInBrowser;

  /// No description provided for @maintenanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Back shortly'**
  String get maintenanceTitle;

  /// No description provided for @maintenanceMessage.
  ///
  /// In en, this message translates to:
  /// **'We\'re updating IPO Investor. Please check again in a few minutes.'**
  String get maintenanceMessage;

  /// No description provided for @forceUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'Update required'**
  String get forceUpdateTitle;

  /// No description provided for @forceUpdateMessage.
  ///
  /// In en, this message translates to:
  /// **'This version is no longer supported. Update to keep tracking IPOs.'**
  String get forceUpdateMessage;

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get updateNow;

  /// No description provided for @softUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get softUpdateTitle;

  /// No description provided for @softUpdateMessage.
  ///
  /// In en, this message translates to:
  /// **'Version {version} is ready, with fixes and improvements.'**
  String softUpdateMessage(String version);

  /// No description provided for @notFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get notFoundTitle;

  /// No description provided for @notFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'This link doesn\'t open anything in the app.'**
  String get notFoundMessage;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'IPOs today'**
  String get homeGreeting;

  /// No description provided for @quickLinksTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get quickLinksTitle;

  /// No description provided for @quickLinkIpos.
  ///
  /// In en, this message translates to:
  /// **'All IPOs'**
  String get quickLinkIpos;

  /// No description provided for @quickLinkIposHint.
  ///
  /// In en, this message translates to:
  /// **'Subscription, price band and dates'**
  String get quickLinkIposHint;

  /// No description provided for @quickLinkAllotment.
  ///
  /// In en, this message translates to:
  /// **'Allotment'**
  String get quickLinkAllotment;

  /// No description provided for @quickLinkAllotmentHint.
  ///
  /// In en, this message translates to:
  /// **'Check your PAN\'s status'**
  String get quickLinkAllotmentHint;

  /// No description provided for @quickLinkNews.
  ///
  /// In en, this message translates to:
  /// **'News'**
  String get quickLinkNews;

  /// No description provided for @quickLinkNewsHint.
  ///
  /// In en, this message translates to:
  /// **'Filings and listings'**
  String get quickLinkNewsHint;

  /// No description provided for @staleConfig.
  ///
  /// In en, this message translates to:
  /// **'Showing saved content. Pull down to refresh.'**
  String get staleConfig;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check your internet and try again.'**
  String get errorNetwork;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'The server didn\'t respond properly. Try again shortly.'**
  String get errorServer;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get errorGeneric;

  /// No description provided for @onboardingTitle1.
  ///
  /// In en, this message translates to:
  /// **'Every IPO, one place'**
  String get onboardingTitle1;

  /// No description provided for @onboardingBody1.
  ///
  /// In en, this message translates to:
  /// **'Mainboard and SME issues with dates, price bands and lot sizes.'**
  String get onboardingBody1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In en, this message translates to:
  /// **'Live subscription'**
  String get onboardingTitle2;

  /// No description provided for @onboardingBody2.
  ///
  /// In en, this message translates to:
  /// **'Live subscription by investor category, updated through the day.'**
  String get onboardingBody2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In en, this message translates to:
  /// **'Allotment in one tap'**
  String get onboardingTitle3;

  /// No description provided for @onboardingBody3.
  ///
  /// In en, this message translates to:
  /// **'Save your PANs once and check every allotment from the app.'**
  String get onboardingBody3;

  /// No description provided for @bannerLabel.
  ///
  /// In en, this message translates to:
  /// **'{title}. Banner {index} of {count}.'**
  String bannerLabel(String title, int index, int count);

  /// No description provided for @logoLabel.
  ///
  /// In en, this message translates to:
  /// **'IPO Investor logo'**
  String get logoLabel;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navIpos.
  ///
  /// In en, this message translates to:
  /// **'IPOs'**
  String get navIpos;

  /// No description provided for @iposTitle.
  ///
  /// In en, this message translates to:
  /// **'IPOs'**
  String get iposTitle;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search name, symbol or price'**
  String get searchHint;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @statusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get statusOpen;

  /// No description provided for @statusLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get statusLive;

  /// No description provided for @statusUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get statusUpcoming;

  /// No description provided for @statusAllotment.
  ///
  /// In en, this message translates to:
  /// **'Allotment'**
  String get statusAllotment;

  /// No description provided for @statusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get statusClosed;

  /// No description provided for @statusListed.
  ///
  /// In en, this message translates to:
  /// **'Listed'**
  String get statusListed;

  /// No description provided for @boardAll.
  ///
  /// In en, this message translates to:
  /// **'All boards'**
  String get boardAll;

  /// No description provided for @boardMainboard.
  ///
  /// In en, this message translates to:
  /// **'Mainboard'**
  String get boardMainboard;

  /// No description provided for @boardSme.
  ///
  /// In en, this message translates to:
  /// **'SME'**
  String get boardSme;

  /// No description provided for @sortLabel.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sortLabel;

  /// No description provided for @sortLive.
  ///
  /// In en, this message translates to:
  /// **'Live issues first'**
  String get sortLive;

  /// No description provided for @sortGmp.
  ///
  /// In en, this message translates to:
  /// **'GMP (high → low)'**
  String get sortGmp;

  /// No description provided for @sortGmpPercent.
  ///
  /// In en, this message translates to:
  /// **'GMP % (high → low)'**
  String get sortGmpPercent;

  /// No description provided for @sortSubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription (high → low)'**
  String get sortSubscription;

  /// No description provided for @sortClosingSoon.
  ///
  /// In en, this message translates to:
  /// **'Soonest first (countdown)'**
  String get sortClosingSoon;

  /// No description provided for @sortIssueSize.
  ///
  /// In en, this message translates to:
  /// **'Issue size (large → small)'**
  String get sortIssueSize;

  /// No description provided for @sortMinInvestment.
  ///
  /// In en, this message translates to:
  /// **'Min investment (low → high)'**
  String get sortMinInvestment;

  /// No description provided for @sortName.
  ///
  /// In en, this message translates to:
  /// **'Company (A → Z)'**
  String get sortName;

  /// No description provided for @hotGmp.
  ///
  /// In en, this message translates to:
  /// **'High GMP'**
  String get hotGmp;

  /// No description provided for @hotMostSubscribed.
  ///
  /// In en, this message translates to:
  /// **'Most subscribed'**
  String get hotMostSubscribed;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy & data'**
  String get settingsPrivacy;

  /// No description provided for @deleteDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account & data'**
  String get deleteDataTitle;

  /// No description provided for @deleteDataSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Remove what we hold about you'**
  String get deleteDataSubtitle;

  /// No description provided for @settingsPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settingsPrivacyPolicy;

  /// No description provided for @settingsPrivacyPolicySubtitle.
  ///
  /// In en, this message translates to:
  /// **'How we handle your data'**
  String get settingsPrivacyPolicySubtitle;

  /// No description provided for @settingsTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms & conditions'**
  String get settingsTerms;

  /// No description provided for @settingsTermsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The rules for using IPO Investor'**
  String get settingsTermsSubtitle;

  /// No description provided for @deleteDataIntro.
  ///
  /// In en, this message translates to:
  /// **'This app doesn\'t ask you to sign in, so it has no account of its own. The only thing it keeps on our servers is this phone\'s notification registration.'**
  String get deleteDataIntro;

  /// No description provided for @deleteDeviceTitle.
  ///
  /// In en, this message translates to:
  /// **'This phone'**
  String get deleteDeviceTitle;

  /// No description provided for @deleteDeviceBody.
  ///
  /// In en, this message translates to:
  /// **'Your push token and alert choices. Deleting them turns IPO alerts off on this phone straight away. You can switch alerts on again later.'**
  String get deleteDeviceBody;

  /// No description provided for @deleteDeviceAction.
  ///
  /// In en, this message translates to:
  /// **'Delete this phone\'s data'**
  String get deleteDeviceAction;

  /// No description provided for @deleteDeviceConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this phone\'s data?'**
  String get deleteDeviceConfirmTitle;

  /// No description provided for @deleteDeviceConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Your notification registration and alert choices will be deleted from our servers and this phone. This can\'t be undone.'**
  String get deleteDeviceConfirmBody;

  /// No description provided for @deleteDeviceConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteDeviceConfirmAction;

  /// No description provided for @deleteDeviceDone.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get deleteDeviceDone;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Website account'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'If you signed in on investor.socialriser.com, your account, saved PANs and allotment history are held there. Delete them from your account page on the website.'**
  String get deleteAccountBody;

  /// No description provided for @deleteAccountAction.
  ///
  /// In en, this message translates to:
  /// **'Open account deletion page'**
  String get deleteAccountAction;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @filtersButton.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filtersButton;

  /// No description provided for @filtersActive.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 filter on} other{{count} filters on}}'**
  String filtersActive(int count);

  /// No description provided for @filtersClose.
  ///
  /// In en, this message translates to:
  /// **'Close filters'**
  String get filtersClose;

  /// No description provided for @filterPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get filterPeriod;

  /// No description provided for @periodAll.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get periodAll;

  /// No description provided for @periodThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get periodThisWeek;

  /// No description provided for @periodLastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get periodLastWeek;

  /// No description provided for @periodThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get periodThisMonth;

  /// No description provided for @periodLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get periodLastMonth;

  /// No description provided for @filterStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get filterStatus;

  /// No description provided for @filterPickMany.
  ///
  /// In en, this message translates to:
  /// **'Pick as many as you like'**
  String get filterPickMany;

  /// No description provided for @filterBoard.
  ///
  /// In en, this message translates to:
  /// **'Board'**
  String get filterBoard;

  /// No description provided for @filterTiming.
  ///
  /// In en, this message translates to:
  /// **'Timing'**
  String get filterTiming;

  /// No description provided for @closingToday.
  ///
  /// In en, this message translates to:
  /// **'Closing today'**
  String get closingToday;

  /// No description provided for @filterReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get filterReset;

  /// No description provided for @filterShow.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No IPOs match} =1{Show 1 IPO} other{Show {count} IPOs}}'**
  String filterShow(int count);

  /// No description provided for @filterSummary.
  ///
  /// In en, this message translates to:
  /// **'{shown} of {total} IPOs'**
  String filterSummary(int shown, int total);

  /// No description provided for @filterRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String filterRemove(String name);

  /// No description provided for @noMatches.
  ///
  /// In en, this message translates to:
  /// **'No IPOs match these filters.'**
  String get noMatches;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @emptyList.
  ///
  /// In en, this message translates to:
  /// **'No IPOs to show yet.'**
  String get emptyList;

  /// No description provided for @offlineList.
  ///
  /// In en, this message translates to:
  /// **'Offline. Showing the list saved {time}.'**
  String offlineList(String time);

  /// No description provided for @opensToday.
  ///
  /// In en, this message translates to:
  /// **'Opens today'**
  String get opensToday;

  /// No description provided for @opensTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Opens tomorrow'**
  String get opensTomorrow;

  /// No description provided for @opensInDays.
  ///
  /// In en, this message translates to:
  /// **'Opens in {count} days'**
  String opensInDays(int count);

  /// No description provided for @lastDay.
  ///
  /// In en, this message translates to:
  /// **'Last day'**
  String get lastDay;

  /// No description provided for @ringToOpen.
  ///
  /// In en, this message translates to:
  /// **'to open'**
  String get ringToOpen;

  /// No description provided for @ringToList.
  ///
  /// In en, this message translates to:
  /// **'to listing'**
  String get ringToList;

  /// No description provided for @splitFresh.
  ///
  /// In en, this message translates to:
  /// **'Fresh'**
  String get splitFresh;

  /// No description provided for @splitOfs.
  ///
  /// In en, this message translates to:
  /// **'OFS'**
  String get splitOfs;

  /// No description provided for @daysLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day left} other{{count} days left}}'**
  String daysLeft(int count);

  /// No description provided for @listsToday.
  ///
  /// In en, this message translates to:
  /// **'Lists today'**
  String get listsToday;

  /// No description provided for @listsTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Lists tomorrow'**
  String get listsTomorrow;

  /// No description provided for @listsInDays.
  ///
  /// In en, this message translates to:
  /// **'Lists in {count} days'**
  String listsInDays(int count);

  /// No description provided for @labelGmp.
  ///
  /// In en, this message translates to:
  /// **'GMP'**
  String get labelGmp;

  /// No description provided for @labelSubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get labelSubscription;

  /// No description provided for @labelPriceBand.
  ///
  /// In en, this message translates to:
  /// **'Price band'**
  String get labelPriceBand;

  /// No description provided for @labelIssueSize.
  ///
  /// In en, this message translates to:
  /// **'Issue size'**
  String get labelIssueSize;

  /// No description provided for @labelLotSize.
  ///
  /// In en, this message translates to:
  /// **'Lot size'**
  String get labelLotSize;

  /// No description provided for @labelMinInvestment.
  ///
  /// In en, this message translates to:
  /// **'Min investment'**
  String get labelMinInvestment;

  /// No description provided for @labelEstListing.
  ///
  /// In en, this message translates to:
  /// **'Est. listing'**
  String get labelEstListing;

  /// No description provided for @labelListedAt.
  ///
  /// In en, this message translates to:
  /// **'Listed at'**
  String get labelListedAt;

  /// No description provided for @labelFaceValue.
  ///
  /// In en, this message translates to:
  /// **'Face value'**
  String get labelFaceValue;

  /// No description provided for @labelRegistrar.
  ///
  /// In en, this message translates to:
  /// **'Registrar'**
  String get labelRegistrar;

  /// No description provided for @labelListingAt.
  ///
  /// In en, this message translates to:
  /// **'Listing at'**
  String get labelListingAt;

  /// No description provided for @labelFreshIssue.
  ///
  /// In en, this message translates to:
  /// **'Fresh issue'**
  String get labelFreshIssue;

  /// No description provided for @labelOfferForSale.
  ///
  /// In en, this message translates to:
  /// **'Offer for sale'**
  String get labelOfferForSale;

  /// No description provided for @labelIssueType.
  ///
  /// In en, this message translates to:
  /// **'Issue type'**
  String get labelIssueType;

  /// No description provided for @labelSector.
  ///
  /// In en, this message translates to:
  /// **'Sector'**
  String get labelSector;

  /// No description provided for @labelPromoters.
  ///
  /// In en, this message translates to:
  /// **'Promoters'**
  String get labelPromoters;

  /// No description provided for @shareCount.
  ///
  /// In en, this message translates to:
  /// **'{count} shares'**
  String shareCount(String count);

  /// No description provided for @minLotsNote.
  ///
  /// In en, this message translates to:
  /// **'{lots, plural, =1{1 lot} other{{lots} lots}} · {shares} shares'**
  String minLotsNote(int lots, String shares);

  /// No description provided for @sectionIssueDetails.
  ///
  /// In en, this message translates to:
  /// **'Issue details'**
  String get sectionIssueDetails;

  /// No description provided for @sectionTimetable.
  ///
  /// In en, this message translates to:
  /// **'Timetable'**
  String get sectionTimetable;

  /// No description provided for @sectionGmpHistory.
  ///
  /// In en, this message translates to:
  /// **'GMP history'**
  String get sectionGmpHistory;

  /// No description provided for @sectionSubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get sectionSubscription;

  /// No description provided for @sectionFinancials.
  ///
  /// In en, this message translates to:
  /// **'Financials'**
  String get sectionFinancials;

  /// No description provided for @sectionAbout.
  ///
  /// In en, this message translates to:
  /// **'About {name}'**
  String sectionAbout(String name);

  /// No description provided for @sectionStrengths.
  ///
  /// In en, this message translates to:
  /// **'Strengths'**
  String get sectionStrengths;

  /// No description provided for @sectionRisks.
  ///
  /// In en, this message translates to:
  /// **'Risks'**
  String get sectionRisks;

  /// No description provided for @sectionLeadManagers.
  ///
  /// In en, this message translates to:
  /// **'Lead managers'**
  String get sectionLeadManagers;

  /// No description provided for @stepOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get stepOpen;

  /// No description provided for @stepClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get stepClose;

  /// No description provided for @stepAllotment.
  ///
  /// In en, this message translates to:
  /// **'Allotment'**
  String get stepAllotment;

  /// No description provided for @stepRefunds.
  ///
  /// In en, this message translates to:
  /// **'Refunds'**
  String get stepRefunds;

  /// No description provided for @stepDemat.
  ///
  /// In en, this message translates to:
  /// **'Demat credit'**
  String get stepDemat;

  /// No description provided for @stepListing.
  ///
  /// In en, this message translates to:
  /// **'Listing'**
  String get stepListing;

  /// No description provided for @datesTba.
  ///
  /// In en, this message translates to:
  /// **'Dates not announced yet.'**
  String get datesTba;

  /// No description provided for @gmpEmpty.
  ///
  /// In en, this message translates to:
  /// **'No GMP recorded yet.'**
  String get gmpEmpty;

  /// No description provided for @gmpDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'GMP is unofficial and only indicative. It does not guarantee the listing price.'**
  String get gmpDisclaimer;

  /// No description provided for @gmpChartLabel.
  ///
  /// In en, this message translates to:
  /// **'GMP chart, {count} days. First ₹{first}, latest ₹{last}.'**
  String gmpChartLabel(int count, String first, String last);

  /// No description provided for @gmpUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated {time}'**
  String gmpUpdated(String time);

  /// No description provided for @gmpSinceYesterday.
  ///
  /// In en, this message translates to:
  /// **'{delta} since yesterday'**
  String gmpSinceYesterday(String delta);

  /// No description provided for @subscriptionEmpty.
  ///
  /// In en, this message translates to:
  /// **'Subscription figures appear once bidding opens.'**
  String get subscriptionEmpty;

  /// No description provided for @catQib.
  ///
  /// In en, this message translates to:
  /// **'QIB'**
  String get catQib;

  /// No description provided for @catNii.
  ///
  /// In en, this message translates to:
  /// **'NII / HNI'**
  String get catNii;

  /// No description provided for @catRetail.
  ///
  /// In en, this message translates to:
  /// **'Retail'**
  String get catRetail;

  /// No description provided for @catEmployee.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get catEmployee;

  /// No description provided for @catTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get catTotal;

  /// No description provided for @finRevenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get finRevenue;

  /// No description provided for @finProfit.
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get finProfit;

  /// No description provided for @finAssets.
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get finAssets;

  /// No description provided for @finNetWorth.
  ///
  /// In en, this message translates to:
  /// **'Net worth'**
  String get finNetWorth;

  /// No description provided for @finEbitda.
  ///
  /// In en, this message translates to:
  /// **'EBITDA'**
  String get finEbitda;

  /// No description provided for @finBorrowing.
  ///
  /// In en, this message translates to:
  /// **'Borrowings'**
  String get finBorrowing;

  /// No description provided for @finUnit.
  ///
  /// In en, this message translates to:
  /// **'Figures in ₹ crore'**
  String get finUnit;

  /// No description provided for @actionShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get actionShare;

  /// No description provided for @actionCheckAllotment.
  ///
  /// In en, this message translates to:
  /// **'Check allotment'**
  String get actionCheckAllotment;

  /// No description provided for @actionRegistrar.
  ///
  /// In en, this message translates to:
  /// **'Registrar website'**
  String get actionRegistrar;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @seeMore.
  ///
  /// In en, this message translates to:
  /// **'See more'**
  String get seeMore;

  /// No description provided for @seeLess.
  ///
  /// In en, this message translates to:
  /// **'See less'**
  String get seeLess;

  /// No description provided for @homeOpenNow.
  ///
  /// In en, this message translates to:
  /// **'Open now'**
  String get homeOpenNow;

  /// No description provided for @homeUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get homeUpcoming;

  /// No description provided for @homeNoneOpen.
  ///
  /// In en, this message translates to:
  /// **'No issue open today'**
  String get homeNoneOpen;

  /// No description provided for @homeNoneUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Nothing announced yet'**
  String get homeNoneUpcoming;

  /// No description provided for @homeNext.
  ///
  /// In en, this message translates to:
  /// **'Next: {name}'**
  String homeNext(String name);

  /// No description provided for @homeTopGmp.
  ///
  /// In en, this message translates to:
  /// **'Top GMP'**
  String get homeTopGmp;

  /// No description provided for @homeTopSubscribed.
  ///
  /// In en, this message translates to:
  /// **'Top subscribed'**
  String get homeTopSubscribed;

  /// No description provided for @homeAllotment.
  ///
  /// In en, this message translates to:
  /// **'Upcoming allotment'**
  String get homeAllotment;

  /// No description provided for @allotToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get allotToday;

  /// No description provided for @allotTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get allotTomorrow;

  /// No description provided for @allotInDays.
  ///
  /// In en, this message translates to:
  /// **'In {count} days'**
  String allotInDays(int count);

  /// No description provided for @homeLiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Live and upcoming'**
  String get homeLiveTitle;

  /// No description provided for @homeListedTitle.
  ///
  /// In en, this message translates to:
  /// **'Recently listed'**
  String get homeListedTitle;

  /// No description provided for @listedOn.
  ///
  /// In en, this message translates to:
  /// **'Listed {date}'**
  String listedOn(String date);

  /// No description provided for @labelIssuePrice.
  ///
  /// In en, this message translates to:
  /// **'Issue price'**
  String get labelIssuePrice;

  /// No description provided for @labelListingGain.
  ///
  /// In en, this message translates to:
  /// **'Listing gain'**
  String get labelListingGain;

  /// No description provided for @labelListingLoss.
  ///
  /// In en, this message translates to:
  /// **'Listing loss'**
  String get labelListingLoss;

  /// No description provided for @ipoNotFound.
  ///
  /// In en, this message translates to:
  /// **'This IPO isn\'t in our list.'**
  String get ipoNotFound;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @navNews.
  ///
  /// In en, this message translates to:
  /// **'News'**
  String get navNews;

  /// No description provided for @newsTitle.
  ///
  /// In en, this message translates to:
  /// **'IPO news'**
  String get newsTitle;

  /// No description provided for @newsKicker.
  ///
  /// In en, this message translates to:
  /// **'Updated through the day'**
  String get newsKicker;

  /// No description provided for @newsLede.
  ///
  /// In en, this message translates to:
  /// **'What is happening in Indian IPOs today, explained simply.'**
  String get newsLede;

  /// No description provided for @newsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No news yet. Check back soon.'**
  String get newsUnavailable;

  /// No description provided for @newsDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Articles are written by IPO Investor from reported facts and our own IPO data. Nothing here is investment advice.'**
  String get newsDisclaimer;

  /// No description provided for @newsReadStory.
  ///
  /// In en, this message translates to:
  /// **'Read more'**
  String get newsReadStory;

  /// No description provided for @newsJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get newsJustNow;

  /// No description provided for @newsMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String newsMinutesAgo(int count);

  /// No description provided for @newsHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour ago} other{{count} hours ago}}'**
  String newsHoursAgo(int count);

  /// No description provided for @newsDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String newsDaysAgo(int count);

  /// No description provided for @newsInTheNews.
  ///
  /// In en, this message translates to:
  /// **'In the news'**
  String get newsInTheNews;

  /// No description provided for @newsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get newsAll;

  /// No description provided for @newsCompanies.
  ///
  /// In en, this message translates to:
  /// **'Companies in the news'**
  String get newsCompanies;

  /// No description provided for @homeNewsTitle.
  ///
  /// In en, this message translates to:
  /// **'Latest news'**
  String get homeNewsTitle;

  /// No description provided for @newsOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline. Showing headlines saved {time}.'**
  String newsOffline(String time);

  /// No description provided for @notifTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifTitle;

  /// No description provided for @notifTooltip.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get notifTooltip;

  /// No description provided for @notifAlertsTitle.
  ///
  /// In en, this message translates to:
  /// **'IPO alerts'**
  String get notifAlertsTitle;

  /// No description provided for @notifOnHere.
  ///
  /// In en, this message translates to:
  /// **'On for this phone.'**
  String get notifOnHere;

  /// No description provided for @notifPitch.
  ///
  /// In en, this message translates to:
  /// **'Get an alert on the days that matter, without opening the app.'**
  String get notifPitch;

  /// No description provided for @notifUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Notifications aren\'t set up in this build yet.'**
  String get notifUnavailable;

  /// No description provided for @notifBlocked.
  ///
  /// In en, this message translates to:
  /// **'Notifications are blocked for IPO Investor. Allow them in your phone\'s settings, then come back.'**
  String get notifBlocked;

  /// No description provided for @notifOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get notifOpenSettings;

  /// No description provided for @notifAsks.
  ///
  /// In en, this message translates to:
  /// **'Your phone will ask for permission when you turn this on.'**
  String get notifAsks;

  /// No description provided for @notifNewIpo.
  ///
  /// In en, this message translates to:
  /// **'New IPO announced'**
  String get notifNewIpo;

  /// No description provided for @notifNewIpoHint.
  ///
  /// In en, this message translates to:
  /// **'When an upcoming IPO first appears.'**
  String get notifNewIpoHint;

  /// No description provided for @notifOpen.
  ///
  /// In en, this message translates to:
  /// **'IPO opens'**
  String get notifOpen;

  /// No description provided for @notifOpenHint.
  ///
  /// In en, this message translates to:
  /// **'The day bidding starts.'**
  String get notifOpenHint;

  /// No description provided for @notifClosing.
  ///
  /// In en, this message translates to:
  /// **'Closes today'**
  String get notifClosing;

  /// No description provided for @notifClosingHint.
  ///
  /// In en, this message translates to:
  /// **'The last day to apply.'**
  String get notifClosingHint;

  /// No description provided for @notifAllotment.
  ///
  /// In en, this message translates to:
  /// **'Allotment date'**
  String get notifAllotment;

  /// No description provided for @notifAllotmentHint.
  ///
  /// In en, this message translates to:
  /// **'The day allotment is finalised, with a link to check.'**
  String get notifAllotmentHint;

  /// No description provided for @notifListing.
  ///
  /// In en, this message translates to:
  /// **'Listing date'**
  String get notifListing;

  /// No description provided for @notifListingHint.
  ///
  /// In en, this message translates to:
  /// **'The morning shares list.'**
  String get notifListingHint;

  /// No description provided for @notifResult.
  ///
  /// In en, this message translates to:
  /// **'Listing gain or loss'**
  String get notifResult;

  /// No description provided for @notifResultHint.
  ///
  /// In en, this message translates to:
  /// **'The actual listing price against the issue price, once known.'**
  String get notifResultHint;

  /// No description provided for @notifSavedHere.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone.'**
  String get notifSavedHere;

  /// No description provided for @notifSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Check your connection and try again.'**
  String get notifSaveFailed;

  /// No description provided for @notifDeviceId.
  ///
  /// In en, this message translates to:
  /// **'Device ID (for support)'**
  String get notifDeviceId;

  /// No description provided for @notifView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get notifView;

  /// No description provided for @notifHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent alerts'**
  String get notifHistoryTitle;

  /// No description provided for @notifHistoryHint.
  ///
  /// In en, this message translates to:
  /// **'The last 15 alerts sent to the app.'**
  String get notifHistoryHint;

  /// No description provided for @notifHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No alerts have been sent yet.'**
  String get notifHistoryEmpty;

  /// No description provided for @notifHistoryError.
  ///
  /// In en, this message translates to:
  /// **'Could not load recent alerts.'**
  String get notifHistoryError;

  /// No description provided for @notifHistoryRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get notifHistoryRetry;

  /// No description provided for @notifHistoryTooltip.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifHistoryTooltip;

  /// No description provided for @notifHistoryPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifHistoryPageTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsThemeHint.
  ///
  /// In en, this message translates to:
  /// **'System follows your phone\'s light or dark mode.'**
  String get settingsThemeHint;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get settingsVersion;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'IPO dates, price band and subscription in one place'**
  String get splashTagline;

  /// No description provided for @splashChipDates.
  ///
  /// In en, this message translates to:
  /// **'IPO dates'**
  String get splashChipDates;

  /// No description provided for @splashChipGmp.
  ///
  /// In en, this message translates to:
  /// **'Price band'**
  String get splashChipGmp;

  /// No description provided for @splashChipSubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get splashChipSubscription;

  /// No description provided for @notifToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get notifToday;

  /// No description provided for @notifYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get notifYesterday;

  /// Snack bar shown when a Google Play update has downloaded in the background.
  ///
  /// In en, this message translates to:
  /// **'Update ready'**
  String get playUpdateReady;

  /// Snack bar action that restarts the app to install the downloaded update.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get playUpdateRestart;

  /// No description provided for @newsArticleDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'This article is for information only and is not investment advice.'**
  String get newsArticleDisclaimer;

  /// No description provided for @newsViewIpo.
  ///
  /// In en, this message translates to:
  /// **'View IPO details'**
  String get newsViewIpo;

  /// No description provided for @newsArticleMissing.
  ///
  /// In en, this message translates to:
  /// **'This article isn\'t available right now.'**
  String get newsArticleMissing;

  /// No description provided for @sectionApplicationSizes.
  ///
  /// In en, this message translates to:
  /// **'Application sizes'**
  String get sectionApplicationSizes;

  /// No description provided for @sectionAllotmentChance.
  ///
  /// In en, this message translates to:
  /// **'Chance of allotment'**
  String get sectionAllotmentChance;

  /// No description provided for @sectionDocuments.
  ///
  /// In en, this message translates to:
  /// **'Offer documents'**
  String get sectionDocuments;

  /// No description provided for @sectionRegistrarContact.
  ///
  /// In en, this message translates to:
  /// **'Registrar contact'**
  String get sectionRegistrarContact;

  /// No description provided for @rungRetailMin.
  ///
  /// In en, this message translates to:
  /// **'Retail (min)'**
  String get rungRetailMin;

  /// No description provided for @rungRetailMax.
  ///
  /// In en, this message translates to:
  /// **'Retail (max)'**
  String get rungRetailMax;

  /// No description provided for @rungIndividualMin.
  ///
  /// In en, this message translates to:
  /// **'Individual (min)'**
  String get rungIndividualMin;

  /// No description provided for @rungShniMin.
  ///
  /// In en, this message translates to:
  /// **'sHNI (min)'**
  String get rungShniMin;

  /// No description provided for @rungShniMax.
  ///
  /// In en, this message translates to:
  /// **'sHNI (max)'**
  String get rungShniMax;

  /// No description provided for @rungBhniMin.
  ///
  /// In en, this message translates to:
  /// **'bHNI (min)'**
  String get rungBhniMin;

  /// No description provided for @ladderLots.
  ///
  /// In en, this message translates to:
  /// **'Lots'**
  String get ladderLots;

  /// No description provided for @ladderShares.
  ///
  /// In en, this message translates to:
  /// **'Shares'**
  String get ladderShares;

  /// No description provided for @ladderAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get ladderAmount;

  /// No description provided for @ladderFoot.
  ///
  /// In en, this message translates to:
  /// **'Priced at the top of the band. Retail up to ₹2 lakh, sHNI ₹2–10 lakh, bHNI above ₹10 lakh.'**
  String get ladderFoot;

  /// No description provided for @ladderFootSme.
  ///
  /// In en, this message translates to:
  /// **'Priced at the top of the band. On SME, individuals apply for the minimum only; anything larger is HNI (sHNI up to ₹10 lakh).'**
  String get ladderFootSme;

  /// No description provided for @catShni.
  ///
  /// In en, this message translates to:
  /// **'sNII · ₹2L–₹10L'**
  String get catShni;

  /// No description provided for @catBhni.
  ///
  /// In en, this message translates to:
  /// **'bNII · above ₹10L'**
  String get catBhni;

  /// No description provided for @catEmployeeShort.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get catEmployeeShort;

  /// No description provided for @catShareholder.
  ///
  /// In en, this message translates to:
  /// **'Shareholder'**
  String get catShareholder;

  /// No description provided for @bookBid.
  ///
  /// In en, this message translates to:
  /// **'Bid for'**
  String get bookBid;

  /// No description provided for @bookApplications.
  ///
  /// In en, this message translates to:
  /// **'Applications'**
  String get bookApplications;

  /// No description provided for @bookDemand.
  ///
  /// In en, this message translates to:
  /// **'Demand'**
  String get bookDemand;

  /// No description provided for @bookTitle.
  ///
  /// In en, this message translates to:
  /// **'Category-wise bidding'**
  String get bookTitle;

  /// No description provided for @bookFootNse.
  ///
  /// In en, this message translates to:
  /// **'Bids on NSE, as at {at}. sNII and bNII are parts of NII. Demand is at the top of the band.'**
  String bookFootNse(String at);

  /// No description provided for @bookFootAll.
  ///
  /// In en, this message translates to:
  /// **'Bids across NSE and BSE, as at {at}. sNII and bNII are parts of NII. Demand is at the top of the band.'**
  String bookFootAll(String at);

  /// No description provided for @chanceOneIn.
  ///
  /// In en, this message translates to:
  /// **'At least 1 in {count}'**
  String chanceOneIn(String count);

  /// No description provided for @chanceAll.
  ///
  /// In en, this message translates to:
  /// **'Every valid application should get shares'**
  String get chanceAll;

  /// No description provided for @chanceHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get chanceHigh;

  /// No description provided for @chanceGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get chanceGood;

  /// No description provided for @chanceLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get chanceLow;

  /// No description provided for @chanceVeryLow.
  ///
  /// In en, this message translates to:
  /// **'Very low'**
  String get chanceVeryLow;

  /// No description provided for @chanceRetail.
  ///
  /// In en, this message translates to:
  /// **'Retail'**
  String get chanceRetail;

  /// No description provided for @chanceShni.
  ///
  /// In en, this message translates to:
  /// **'sHNI'**
  String get chanceShni;

  /// No description provided for @docRhp.
  ///
  /// In en, this message translates to:
  /// **'Red Herring Prospectus'**
  String get docRhp;

  /// No description provided for @docRatios.
  ///
  /// In en, this message translates to:
  /// **'Basis of Issue Price'**
  String get docRatios;

  /// No description provided for @docAnchor.
  ///
  /// In en, this message translates to:
  /// **'Anchor Allocation'**
  String get docAnchor;

  /// No description provided for @docForms.
  ///
  /// In en, this message translates to:
  /// **'Application Form'**
  String get docForms;

  /// No description provided for @labelContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get labelContact;

  /// No description provided for @labelAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get labelAddress;

  /// No description provided for @zoneIndividual.
  ///
  /// In en, this message translates to:
  /// **'Individual'**
  String get zoneIndividual;

  /// No description provided for @zoneBhni.
  ///
  /// In en, this message translates to:
  /// **'bHNI'**
  String get zoneBhni;

  /// No description provided for @demandShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Where the money is'**
  String get demandShareTitle;

  /// No description provided for @demandTotal.
  ///
  /// In en, this message translates to:
  /// **'total demand'**
  String get demandTotal;

  /// No description provided for @applicationsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} applications'**
  String applicationsCount(String count);

  /// No description provided for @chanceNoteAll.
  ///
  /// In en, this message translates to:
  /// **'Worked out from each category\'s subscription for a minimum application. Real odds are a little better, because some applicants bid for more than one lot.'**
  String get chanceNoteAll;

  /// No description provided for @lotsExact.
  ///
  /// In en, this message translates to:
  /// **'{count} lots'**
  String lotsExact(String count);

  /// No description provided for @lotsRange.
  ///
  /// In en, this message translates to:
  /// **'{from}–{to} lots'**
  String lotsRange(String from, String to);

  /// No description provided for @lotsFrom.
  ///
  /// In en, this message translates to:
  /// **'{count}+ lots'**
  String lotsFrom(String count);

  /// No description provided for @sortPrice.
  ///
  /// In en, this message translates to:
  /// **'Price (high → low)'**
  String get sortPrice;

  /// No description provided for @sortOpenDate.
  ///
  /// In en, this message translates to:
  /// **'Open date (latest first)'**
  String get sortOpenDate;

  /// No description provided for @sortCloseDate.
  ///
  /// In en, this message translates to:
  /// **'Close date (latest first)'**
  String get sortCloseDate;

  /// No description provided for @sortAllotmentDate.
  ///
  /// In en, this message translates to:
  /// **'Allotment date (latest first)'**
  String get sortAllotmentDate;

  /// No description provided for @sortListingDate.
  ///
  /// In en, this message translates to:
  /// **'Listing date (latest first)'**
  String get sortListingDate;

  /// No description provided for @applicationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Applications'**
  String get applicationsTitle;

  /// No description provided for @applicationsUpTo.
  ///
  /// In en, this message translates to:
  /// **'≤ {count}'**
  String applicationsUpTo(String count);

  /// No description provided for @applicationsReported.
  ///
  /// In en, this message translates to:
  /// **'As reported by NSE'**
  String get applicationsReported;

  /// No description provided for @applicationsMinimum.
  ///
  /// In en, this message translates to:
  /// **'Smallest application: {lots}'**
  String applicationsMinimum(String lots);

  /// No description provided for @applicationsFoot.
  ///
  /// In en, this message translates to:
  /// **'≤ is the most there could be: the shares bid divided by the smallest application in that category. Anyone who bid more makes the real count lower.'**
  String get applicationsFoot;

  /// No description provided for @sectionKeyIndicators.
  ///
  /// In en, this message translates to:
  /// **'Key indicators'**
  String get sectionKeyIndicators;

  /// No description provided for @kpiRoe.
  ///
  /// In en, this message translates to:
  /// **'ROE'**
  String get kpiRoe;

  /// No description provided for @kpiRoce.
  ///
  /// In en, this message translates to:
  /// **'ROCE'**
  String get kpiRoce;

  /// No description provided for @kpiRonw.
  ///
  /// In en, this message translates to:
  /// **'RoNW'**
  String get kpiRonw;

  /// No description provided for @kpiDebtEquity.
  ///
  /// In en, this message translates to:
  /// **'Debt / Equity'**
  String get kpiDebtEquity;

  /// No description provided for @kpiPatMargin.
  ///
  /// In en, this message translates to:
  /// **'PAT margin'**
  String get kpiPatMargin;

  /// No description provided for @kpiEbitdaMargin.
  ///
  /// In en, this message translates to:
  /// **'EBITDA margin'**
  String get kpiEbitdaMargin;

  /// No description provided for @kpiPriceToBook.
  ///
  /// In en, this message translates to:
  /// **'Price to book'**
  String get kpiPriceToBook;

  /// No description provided for @kpiNegative.
  ///
  /// In en, this message translates to:
  /// **'Negative'**
  String get kpiNegative;

  /// No description provided for @valuationTitle.
  ///
  /// In en, this message translates to:
  /// **'Valuation'**
  String get valuationTitle;

  /// No description provided for @valuationPre.
  ///
  /// In en, this message translates to:
  /// **'Pre-issue'**
  String get valuationPre;

  /// No description provided for @valuationPost.
  ///
  /// In en, this message translates to:
  /// **'Post-issue'**
  String get valuationPost;

  /// No description provided for @valuationEps.
  ///
  /// In en, this message translates to:
  /// **'EPS'**
  String get valuationEps;

  /// No description provided for @valuationPe.
  ///
  /// In en, this message translates to:
  /// **'P/E'**
  String get valuationPe;

  /// No description provided for @valuationPromoter.
  ///
  /// In en, this message translates to:
  /// **'Promoter holding'**
  String get valuationPromoter;

  /// No description provided for @valuationMarketCap.
  ///
  /// In en, this message translates to:
  /// **'Market cap'**
  String get valuationMarketCap;

  /// No description provided for @peersTitle.
  ///
  /// In en, this message translates to:
  /// **'Listed peers, from the RHP'**
  String get peersTitle;

  /// No description provided for @peersPe.
  ///
  /// In en, this message translates to:
  /// **'P/E'**
  String get peersPe;

  /// No description provided for @peersRonw.
  ///
  /// In en, this message translates to:
  /// **'RoNW'**
  String get peersRonw;

  /// No description provided for @peersEps.
  ///
  /// In en, this message translates to:
  /// **'EPS'**
  String get peersEps;

  /// No description provided for @peersThisIpo.
  ///
  /// In en, this message translates to:
  /// **'This IPO'**
  String get peersThisIpo;

  /// No description provided for @peersNoPe.
  ///
  /// In en, this message translates to:
  /// **'No P/E for the issuer in the RHP'**
  String get peersNoPe;

  /// No description provided for @kpiFoot.
  ///
  /// In en, this message translates to:
  /// **'As the company states them in its offer document. These are the issuer\'s own figures, not a rating.'**
  String get kpiFoot;

  /// No description provided for @settingsHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Help & feedback'**
  String get settingsHelpTitle;

  /// No description provided for @settingsRateApp.
  ///
  /// In en, this message translates to:
  /// **'Rate the app'**
  String get settingsRateApp;

  /// No description provided for @settingsRateAppSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A review on Google Play helps others find us'**
  String get settingsRateAppSubtitle;

  /// No description provided for @settingsShareApp.
  ///
  /// In en, this message translates to:
  /// **'Share the app'**
  String get settingsShareApp;

  /// No description provided for @settingsShareAppSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Send IPO Investor to a friend'**
  String get settingsShareAppSubtitle;

  /// No description provided for @settingsShareMessage.
  ///
  /// In en, this message translates to:
  /// **'Track IPO subscription, allotment odds and listing dates in one app: {url}'**
  String settingsShareMessage(String url);

  /// No description provided for @settingsFaq.
  ///
  /// In en, this message translates to:
  /// **'FAQs'**
  String get settingsFaq;

  /// No description provided for @settingsFaqSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Subscription, allotment and more, explained'**
  String get settingsFaqSubtitle;

  /// No description provided for @settingsSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & support'**
  String get settingsSupport;

  /// No description provided for @settingsSupportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Report a wrong figure or a problem'**
  String get settingsSupportSubtitle;

  /// No description provided for @liveTitle.
  ///
  /// In en, this message translates to:
  /// **'Watch live'**
  String get liveTitle;

  /// No description provided for @livePhaseOpen.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get livePhaseOpen;

  /// No description provided for @livePhasePreOpen.
  ///
  /// In en, this message translates to:
  /// **'Pre-open'**
  String get livePhasePreOpen;

  /// No description provided for @livePhaseBefore.
  ///
  /// In en, this message translates to:
  /// **'Opens 9:15 AM'**
  String get livePhaseBefore;

  /// No description provided for @livePhaseClosed.
  ///
  /// In en, this message translates to:
  /// **'Market closed'**
  String get livePhaseClosed;

  /// No description provided for @livePhaseWeekend.
  ///
  /// In en, this message translates to:
  /// **'Closed for the weekend'**
  String get livePhaseWeekend;

  /// No description provided for @liveUpdated.
  ///
  /// In en, this message translates to:
  /// **'As of {time}'**
  String liveUpdated(String time);

  /// No description provided for @liveStale.
  ///
  /// In en, this message translates to:
  /// **'Last price we have, from {time}'**
  String liveStale(String time);

  /// No description provided for @liveOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get liveOpen;

  /// No description provided for @liveHigh.
  ///
  /// In en, this message translates to:
  /// **'Day high'**
  String get liveHigh;

  /// No description provided for @liveLow.
  ///
  /// In en, this message translates to:
  /// **'Day low'**
  String get liveLow;

  /// No description provided for @livePrevClose.
  ///
  /// In en, this message translates to:
  /// **'Prev. close'**
  String get livePrevClose;

  /// No description provided for @liveVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get liveVolume;

  /// No description provided for @liveListingHigh.
  ///
  /// In en, this message translates to:
  /// **'High since listing'**
  String get liveListingHigh;

  /// No description provided for @liveListingLow.
  ///
  /// In en, this message translates to:
  /// **'Low since listing'**
  String get liveListingLow;

  /// No description provided for @liveVsIssue.
  ///
  /// In en, this message translates to:
  /// **'{change} vs issue price {price}'**
  String liveVsIssue(String change, String price);

  /// No description provided for @liveRange5m.
  ///
  /// In en, this message translates to:
  /// **'5 min'**
  String get liveRange5m;

  /// No description provided for @liveRange15m.
  ///
  /// In en, this message translates to:
  /// **'15 min'**
  String get liveRange15m;

  /// No description provided for @liveRangeDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get liveRangeDaily;

  /// No description provided for @liveNoChart.
  ///
  /// In en, this message translates to:
  /// **'The chart fills in once the stock has traded.'**
  String get liveNoChart;

  /// No description provided for @liveUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The live price isn\'t available right now.'**
  String get liveUnavailable;

  /// No description provided for @liveFoot.
  ///
  /// In en, this message translates to:
  /// **'Last traded price on NSE. Refreshes every 30 seconds while the market is open.'**
  String get liveFoot;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'Phone\'s language'**
  String get settingsLanguageSystem;

  /// No description provided for @updateYourVersion.
  ///
  /// In en, this message translates to:
  /// **'Your version'**
  String get updateYourVersion;

  /// No description provided for @updateNewVersion.
  ///
  /// In en, this message translates to:
  /// **'New version'**
  String get updateNewVersion;

  /// No description provided for @updatePointQuick.
  ///
  /// In en, this message translates to:
  /// **'Takes less than a minute'**
  String get updatePointQuick;

  /// No description provided for @updatePointSafe.
  ///
  /// In en, this message translates to:
  /// **'Your alerts and settings stay as they are'**
  String get updatePointSafe;

  /// No description provided for @updatePointFree.
  ///
  /// In en, this message translates to:
  /// **'Free on Google Play'**
  String get updatePointFree;

  /// No description provided for @playUpdateReadyMessage.
  ///
  /// In en, this message translates to:
  /// **'Restart to finish installing.'**
  String get playUpdateReadyMessage;

  /// No description provided for @adLabel.
  ///
  /// In en, this message translates to:
  /// **'Advertisement'**
  String get adLabel;

  /// No description provided for @adChoices.
  ///
  /// In en, this message translates to:
  /// **'Advertising choices'**
  String get adChoices;

  /// No description provided for @adTesterOn.
  ///
  /// In en, this message translates to:
  /// **'Test ads are on for this phone'**
  String get adTesterOn;

  /// No description provided for @adTesterOff.
  ///
  /// In en, this message translates to:
  /// **'Test ads are off for this phone'**
  String get adTesterOff;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'bn',
    'en',
    'gu',
    'hi',
    'kn',
    'ml',
    'mr',
    'pa',
    'ta',
    'te',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
    case 'gu':
      return AppLocalizationsGu();
    case 'hi':
      return AppLocalizationsHi();
    case 'kn':
      return AppLocalizationsKn();
    case 'ml':
      return AppLocalizationsMl();
    case 'mr':
      return AppLocalizationsMr();
    case 'pa':
      return AppLocalizationsPa();
    case 'ta':
      return AppLocalizationsTa();
    case 'te':
      return AppLocalizationsTe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
