// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kannada (`kn`).
class AppLocalizationsKn extends AppLocalizations {
  AppLocalizationsKn([String locale = 'kn']) : super(locale);

  @override
  String get appTitle => 'IPO Investor';

  @override
  String get retry => 'ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ';

  @override
  String get close => 'ಮುಚ್ಚಿ';

  @override
  String get later => 'ನಂತರ';

  @override
  String get next => 'ಮುಂದೆ';

  @override
  String get skip => 'ಬಿಟ್ಟುಬಿಡಿ';

  @override
  String get getStarted => 'ಪ್ರಾರಂಭಿಸಿ';

  @override
  String get goHome => 'ಮುಖಪುಟಕ್ಕೆ ಹೋಗಿ';

  @override
  String get openInBrowser => 'ಬ್ರೌಸರ್‌ನಲ್ಲಿ ತೆರೆಯಿರಿ';

  @override
  String get maintenanceTitle => 'ಶೀಘ್ರದಲ್ಲೇ ಮರಳುತ್ತೇವೆ';

  @override
  String get maintenanceMessage =>
      'ನಾವು IPO Investor ಅನ್ನು ಅಪ್‌ಡೇಟ್ ಮಾಡುತ್ತಿದ್ದೇವೆ. ಕೆಲವು ನಿಮಿಷಗಳ ನಂತರ ಮತ್ತೆ ನೋಡಿ.';

  @override
  String get forceUpdateTitle => 'ಅಪ್‌ಡೇಟ್ ಅಗತ್ಯವಿದೆ';

  @override
  String get forceUpdateMessage =>
      'ಈ ಆವೃತ್ತಿಗೆ ಇನ್ನು ಬೆಂಬಲವಿಲ್ಲ. IPO ಗಳನ್ನು ಟ್ರ್ಯಾಕ್ ಮಾಡಲು ಅಪ್‌ಡೇಟ್ ಮಾಡಿ.';

  @override
  String get updateNow => 'ಈಗ ಅಪ್‌ಡೇಟ್ ಮಾಡಿ';

  @override
  String get softUpdateTitle => 'ಅಪ್‌ಡೇಟ್ ಲಭ್ಯವಿದೆ';

  @override
  String softUpdateMessage(String version) {
    return 'ಆವೃತ್ತಿ $version ಸಿದ್ಧವಾಗಿದೆ, ಸುಧಾರಣೆಗಳೊಂದಿಗೆ.';
  }

  @override
  String get notFoundTitle => 'ಪುಟ ಸಿಗಲಿಲ್ಲ';

  @override
  String get notFoundMessage => 'ಈ ಲಿಂಕ್ ಆ್ಯಪ್‌ನಲ್ಲಿ ಏನನ್ನೂ ತೆರೆಯುವುದಿಲ್ಲ.';

  @override
  String get homeGreeting => 'ಇಂದಿನ IPO ಗಳು';

  @override
  String get quickLinksTitle => 'ಅನ್ವೇಷಿಸಿ';

  @override
  String get quickLinkIpos => 'ಎಲ್ಲಾ IPO ಗಳು';

  @override
  String get quickLinkIposHint => 'ಚಂದಾದಾರಿಕೆ, ಬೆಲೆ ಶ್ರೇಣಿ ಮತ್ತು ದಿನಾಂಕಗಳು';

  @override
  String get quickLinkAllotment => 'ಅಲಾಟ್‌ಮೆಂಟ್';

  @override
  String get quickLinkAllotmentHint => 'ನಿಮ್ಮ PAN ಸ್ಥಿತಿ ನೋಡಿ';

  @override
  String get quickLinkNews => 'ಸುದ್ದಿ';

  @override
  String get quickLinkNewsHint => 'ಫೈಲಿಂಗ್ ಮತ್ತು ಲಿಸ್ಟಿಂಗ್';

  @override
  String get staleConfig =>
      'ಉಳಿಸಿದ ವಿಷಯ ತೋರಿಸಲಾಗುತ್ತಿದೆ. ರಿಫ್ರೆಶ್ ಮಾಡಲು ಕೆಳಗೆ ಎಳೆಯಿರಿ.';

  @override
  String get errorNetwork =>
      'ಸಂಪರ್ಕವಿಲ್ಲ. ಇಂಟರ್ನೆಟ್ ಪರಿಶೀಲಿಸಿ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get errorServer =>
      'ಸರ್ವರ್ ಸರಿಯಾಗಿ ಪ್ರತಿಕ್ರಿಯಿಸಲಿಲ್ಲ. ಸ್ವಲ್ಪ ಸಮಯದ ನಂತರ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get errorGeneric => 'ಏನೋ ತಪ್ಪಾಗಿದೆ. ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get onboardingTitle1 => 'ಎಲ್ಲಾ IPO ಒಂದೇ ಕಡೆ';

  @override
  String get onboardingBody1 =>
      'ಮೇನ್‌ಬೋರ್ಡ್ ಮತ್ತು SME ಇಶ್ಯೂಗಳು, ದಿನಾಂಕ, ಬೆಲೆ ಪಟ್ಟಿ ಮತ್ತು ಲಾಟ್ ಗಾತ್ರದೊಂದಿಗೆ.';

  @override
  String get onboardingTitle2 => 'ಲೈವ್ ಚಂದಾದಾರಿಕೆ';

  @override
  String get onboardingBody2 => 'ಲೈವ್ ಚಂದಾದಾರಿಕೆ, ದಿನವಿಡೀ ಅಪ್‌ಡೇಟ್ ಆಗುತ್ತದೆ.';

  @override
  String get onboardingTitle3 => 'ಒಂದೇ ಟ್ಯಾಪ್‌ನಲ್ಲಿ ಅಲಾಟ್‌ಮೆಂಟ್';

  @override
  String get onboardingBody3 =>
      'ನಿಮ್ಮ PAN ಗಳನ್ನು ಒಮ್ಮೆ ಉಳಿಸಿ, ಆ್ಯಪ್‌ನಿಂದಲೇ ಎಲ್ಲಾ ಅಲಾಟ್‌ಮೆಂಟ್ ಪರಿಶೀಲಿಸಿ.';

  @override
  String bannerLabel(String title, int index, int count) {
    return '$title. ಬ್ಯಾನರ್ $index / $count.';
  }

  @override
  String get logoLabel => 'IPO Investor ಲೋಗೋ';

  @override
  String get navHome => 'ಮುಖಪುಟ';

  @override
  String get navIpos => 'IPO ಗಳು';

  @override
  String get iposTitle => 'IPO ಗಳು';

  @override
  String get searchHint => 'ಹೆಸರು, ಸಿಂಬಲ್ ಅಥವಾ ಬೆಲೆ ಹುಡುಕಿ';

  @override
  String get filterAll => 'ಎಲ್ಲಾ';

  @override
  String get statusOpen => 'ತೆರೆದಿದೆ';

  @override
  String get statusLive => 'ಲೈವ್';

  @override
  String get statusUpcoming => 'ಮುಂಬರುವ';

  @override
  String get statusAllotment => 'ಅಲಾಟ್‌ಮೆಂಟ್';

  @override
  String get statusClosed => 'ಮುಚ್ಚಿದೆ';

  @override
  String get statusListed => 'ಲಿಸ್ಟ್ ಆಗಿದೆ';

  @override
  String get boardAll => 'ಎಲ್ಲಾ ಬೋರ್ಡ್‌ಗಳು';

  @override
  String get boardMainboard => 'ಮೇನ್‌ಬೋರ್ಡ್';

  @override
  String get boardSme => 'SME';

  @override
  String get sortLabel => 'ವಿಂಗಡಿಸಿ';

  @override
  String get sortLive => 'ಲೈವ್ ಇಶ್ಯೂಗಳು ಮೊದಲು';

  @override
  String get sortGmp => 'GMP (ಹೆಚ್ಚು → ಕಡಿಮೆ)';

  @override
  String get sortGmpPercent => 'GMP % (ಹೆಚ್ಚು → ಕಡಿಮೆ)';

  @override
  String get sortSubscription => 'ಚಂದಾದಾರಿಕೆ (ಹೆಚ್ಚು → ಕಡಿಮೆ)';

  @override
  String get sortClosingSoon => 'ಶೀಘ್ರ ಮುಚ್ಚುವುದು ಮೊದಲು (ಕೌಂಟ್‌ಡೌನ್)';

  @override
  String get sortIssueSize => 'ಇಶ್ಯೂ ಗಾತ್ರ (ದೊಡ್ಡದು → ಚಿಕ್ಕದು)';

  @override
  String get sortMinInvestment => 'ಕನಿಷ್ಠ ಹೂಡಿಕೆ (ಕಡಿಮೆ → ಹೆಚ್ಚು)';

  @override
  String get sortName => 'ಕಂಪನಿ (A → Z)';

  @override
  String get hotGmp => 'ಹೆಚ್ಚಿನ GMP';

  @override
  String get hotMostSubscribed => 'ಹೆಚ್ಚು ಚಂದಾದಾರಿಕೆ';

  @override
  String get settingsPrivacy => 'ಗೌಪ್ಯತೆ ಮತ್ತು ಡೇಟಾ';

  @override
  String get deleteDataTitle => 'ಖಾತೆ ಮತ್ತು ಡೇಟಾ ಅಳಿಸಿ';

  @override
  String get deleteDataSubtitle => 'ನಮ್ಮ ಬಳಿ ಇರುವ ನಿಮ್ಮ ಮಾಹಿತಿ ತೆಗೆದುಹಾಕಿ';

  @override
  String get settingsPrivacyPolicy => 'ಗೌಪ್ಯತಾ ನೀತಿ';

  @override
  String get settingsPrivacyPolicySubtitle =>
      'ನಿಮ್ಮ ಡೇಟಾವನ್ನು ನಾವು ಹೇಗೆ ನಿರ್ವಹಿಸುತ್ತೇವೆ';

  @override
  String get settingsTerms => 'ನಿಯಮ ಮತ್ತು ಷರತ್ತುಗಳು';

  @override
  String get settingsTermsSubtitle => 'IPO Investor ಬಳಸುವ ನಿಯಮಗಳು';

  @override
  String get deleteDataIntro =>
      'ಈ ಆ್ಯಪ್ ಸೈನ್ ಇನ್ ಕೇಳುವುದಿಲ್ಲ, ಆದ್ದರಿಂದ ಇದಕ್ಕೆ ತನ್ನದೇ ಖಾತೆ ಇಲ್ಲ. ನಮ್ಮ ಸರ್ವರ್‌ಗಳಲ್ಲಿ ಇದು ಉಳಿಸಿಕೊಳ್ಳುವುದು ಈ ಫೋನ್‌ನ ನೋಟಿಫಿಕೇಶನ್ ನೋಂದಣಿ ಮಾತ್ರ.';

  @override
  String get deleteDeviceTitle => 'ಈ ಫೋನ್';

  @override
  String get deleteDeviceBody =>
      'ನಿಮ್ಮ ಪುಶ್ ಟೋಕನ್ ಮತ್ತು ಅಲರ್ಟ್ ಆಯ್ಕೆಗಳು. ಅಳಿಸಿದರೆ ಈ ಫೋನ್‌ನಲ್ಲಿ IPO ಅಲರ್ಟ್‌ಗಳು ತಕ್ಷಣ ಆಫ್ ಆಗುತ್ತವೆ. ನಂತರ ಮತ್ತೆ ಆನ್ ಮಾಡಬಹುದು.';

  @override
  String get deleteDeviceAction => 'ಈ ಫೋನ್‌ನ ಡೇಟಾ ಅಳಿಸಿ';

  @override
  String get deleteDeviceConfirmTitle => 'ಈ ಫೋನ್‌ನ ಡೇಟಾ ಅಳಿಸಬೇಕೇ?';

  @override
  String get deleteDeviceConfirmBody =>
      'ನಿಮ್ಮ ನೋಟಿಫಿಕೇಶನ್ ನೋಂದಣಿ ಮತ್ತು ಅಲರ್ಟ್ ಆಯ್ಕೆಗಳು ನಮ್ಮ ಸರ್ವರ್‌ಗಳಿಂದ ಮತ್ತು ಈ ಫೋನ್‌ನಿಂದ ಅಳಿಸಲ್ಪಡುತ್ತವೆ. ಇದನ್ನು ಹಿಂಪಡೆಯಲು ಸಾಧ್ಯವಿಲ್ಲ.';

  @override
  String get deleteDeviceConfirmAction => 'ಅಳಿಸಿ';

  @override
  String get deleteDeviceDone => 'ಅಳಿಸಲಾಗಿದೆ';

  @override
  String get deleteAccountTitle => 'ವೆಬ್‌ಸೈಟ್ ಖಾತೆ';

  @override
  String get deleteAccountBody =>
      'ನೀವು investor.socialriser.com ನಲ್ಲಿ ಸೈನ್ ಇನ್ ಮಾಡಿದ್ದರೆ, ನಿಮ್ಮ ಖಾತೆ, ಉಳಿಸಿದ PAN ಗಳು ಮತ್ತು ಅಲಾಟ್‌ಮೆಂಟ್ ಇತಿಹಾಸ ಅಲ್ಲಿ ಇರುತ್ತವೆ. ವೆಬ್‌ಸೈಟ್‌ನ ನಿಮ್ಮ ಖಾತೆ ಪುಟದಿಂದ ಅವನ್ನು ಅಳಿಸಿ.';

  @override
  String get deleteAccountAction => 'ಖಾತೆ ಅಳಿಸುವ ಪುಟ ತೆರೆಯಿರಿ';

  @override
  String get cancel => 'ರದ್ದುಮಾಡಿ';

  @override
  String get filtersButton => 'ಫಿಲ್ಟರ್‌ಗಳು';

  @override
  String filtersActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ಫಿಲ್ಟರ್‌ಗಳು ಆನ್',
      one: '1 ಫಿಲ್ಟರ್ ಆನ್',
    );
    return '$_temp0';
  }

  @override
  String get filtersClose => 'ಫಿಲ್ಟರ್‌ಗಳನ್ನು ಮುಚ್ಚಿ';

  @override
  String get filterPeriod => 'ಅವಧಿ';

  @override
  String get periodAll => 'ಎಲ್ಲಾ ಕಾಲ';

  @override
  String get periodThisWeek => 'ಈ ವಾರ';

  @override
  String get periodLastWeek => 'ಕಳೆದ ವಾರ';

  @override
  String get periodThisMonth => 'ಈ ತಿಂಗಳು';

  @override
  String get periodLastMonth => 'ಕಳೆದ ತಿಂಗಳು';

  @override
  String get filterStatus => 'ಸ್ಥಿತಿ';

  @override
  String get filterPickMany => 'ಬೇಕಾದಷ್ಟು ಆಯ್ಕೆ ಮಾಡಿ';

  @override
  String get filterBoard => 'ಬೋರ್ಡ್';

  @override
  String get filterTiming => 'ಸಮಯ';

  @override
  String get closingToday => 'ಇಂದು ಮುಚ್ಚುತ್ತದೆ';

  @override
  String get filterReset => 'ರೀಸೆಟ್';

  @override
  String filterShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count IPO ತೋರಿಸಿ',
      one: '1 IPO ತೋರಿಸಿ',
      zero: 'ಯಾವ IPO ಹೊಂದಿಕೆಯಾಗಲಿಲ್ಲ',
    );
    return '$_temp0';
  }

  @override
  String filterSummary(int shown, int total) {
    return '$total IPO ಗಳಲ್ಲಿ $shown';
  }

  @override
  String filterRemove(String name) {
    return '$name ತೆಗೆಯಿರಿ';
  }

  @override
  String get noMatches => 'ಈ ಫಿಲ್ಟರ್‌ಗಳಿಗೆ ಯಾವ IPO ಹೊಂದಿಕೆಯಾಗಲಿಲ್ಲ.';

  @override
  String get clearFilters => 'ಫಿಲ್ಟರ್ ತೆರವುಗೊಳಿಸಿ';

  @override
  String get emptyList => 'ತೋರಿಸಲು ಇನ್ನೂ IPO ಗಳಿಲ್ಲ.';

  @override
  String offlineList(String time) {
    return 'ಆಫ್‌ಲೈನ್. $time ರಂದು ಉಳಿಸಿದ ಪಟ್ಟಿ ತೋರಿಸಲಾಗುತ್ತಿದೆ.';
  }

  @override
  String get opensToday => 'ಇಂದು ತೆರೆಯುತ್ತದೆ';

  @override
  String get opensTomorrow => 'ನಾಳೆ ತೆರೆಯುತ್ತದೆ';

  @override
  String opensInDays(int count) {
    return '$count ದಿನಗಳಲ್ಲಿ ತೆರೆಯುತ್ತದೆ';
  }

  @override
  String get lastDay => 'ಕೊನೆಯ ದಿನ';

  @override
  String get ringToOpen => 'ತೆರೆಯಲು';

  @override
  String get ringToList => 'ಲಿಸ್ಟಿಂಗ್‌ಗೆ';

  @override
  String get splitFresh => 'ಫ್ರೆಶ್';

  @override
  String get splitOfs => 'OFS';

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ದಿನ ಬಾಕಿ',
      one: '1 ದಿನ ಬಾಕಿ',
    );
    return '$_temp0';
  }

  @override
  String get listsToday => 'ಇಂದು ಲಿಸ್ಟ್ ಆಗುತ್ತದೆ';

  @override
  String get listsTomorrow => 'ನಾಳೆ ಲಿಸ್ಟ್ ಆಗುತ್ತದೆ';

  @override
  String listsInDays(int count) {
    return '$count ದಿನಗಳಲ್ಲಿ ಲಿಸ್ಟ್ ಆಗುತ್ತದೆ';
  }

  @override
  String get labelGmp => 'GMP';

  @override
  String get labelSubscription => 'ಚಂದಾದಾರಿಕೆ';

  @override
  String get labelPriceBand => 'ಬೆಲೆ ಪಟ್ಟಿ';

  @override
  String get labelIssueSize => 'ಇಶ್ಯೂ ಗಾತ್ರ';

  @override
  String get labelLotSize => 'ಲಾಟ್ ಗಾತ್ರ';

  @override
  String get labelMinInvestment => 'ಕನಿಷ್ಠ ಹೂಡಿಕೆ';

  @override
  String get labelEstListing => 'ಅಂದಾಜು ಲಿಸ್ಟಿಂಗ್';

  @override
  String get labelListedAt => 'ಲಿಸ್ಟ್ ಆದ ಬೆಲೆ';

  @override
  String get labelFaceValue => 'ಮುಖಬೆಲೆ';

  @override
  String get labelRegistrar => 'ರಿಜಿಸ್ಟ್ರಾರ್';

  @override
  String get labelListingAt => 'ಲಿಸ್ಟಿಂಗ್';

  @override
  String get labelFreshIssue => 'ಫ್ರೆಶ್ ಇಶ್ಯೂ';

  @override
  String get labelOfferForSale => 'ಆಫರ್ ಫಾರ್ ಸೇಲ್';

  @override
  String get labelIssueType => 'ಇಶ್ಯೂ ಪ್ರಕಾರ';

  @override
  String get labelSector => 'ಕ್ಷೇತ್ರ';

  @override
  String get labelPromoters => 'ಪ್ರವರ್ತಕರು';

  @override
  String shareCount(String count) {
    return '$count ಷೇರುಗಳು';
  }

  @override
  String minLotsNote(int lots, String shares) {
    String _temp0 = intl.Intl.pluralLogic(
      lots,
      locale: localeName,
      other: '$lots ಲಾಟ್',
      one: '1 ಲಾಟ್',
    );
    return '$_temp0 · $shares ಷೇರುಗಳು';
  }

  @override
  String get sectionIssueDetails => 'ಇಶ್ಯೂ ವಿವರಗಳು';

  @override
  String get sectionTimetable => 'ವೇಳಾಪಟ್ಟಿ';

  @override
  String get sectionGmpHistory => 'GMP ಇತಿಹಾಸ';

  @override
  String get sectionSubscription => 'ಚಂದಾದಾರಿಕೆ';

  @override
  String get sectionFinancials => 'ಹಣಕಾಸು';

  @override
  String sectionAbout(String name) {
    return '$name ಬಗ್ಗೆ';
  }

  @override
  String get sectionStrengths => 'ಸಾಮರ್ಥ್ಯಗಳು';

  @override
  String get sectionRisks => 'ಅಪಾಯಗಳು';

  @override
  String get sectionLeadManagers => 'ಲೀಡ್ ಮ್ಯಾನೇಜರ್‌ಗಳು';

  @override
  String get stepOpen => 'ಆರಂಭ';

  @override
  String get stepClose => 'ಮುಕ್ತಾಯ';

  @override
  String get stepAllotment => 'ಅಲಾಟ್‌ಮೆಂಟ್';

  @override
  String get stepRefunds => 'ರಿಫಂಡ್';

  @override
  String get stepDemat => 'ಡಿಮ್ಯಾಟ್ ಕ್ರೆಡಿಟ್';

  @override
  String get stepListing => 'ಲಿಸ್ಟಿಂಗ್';

  @override
  String get datesTba => 'ದಿನಾಂಕಗಳನ್ನು ಇನ್ನೂ ಘೋಷಿಸಿಲ್ಲ.';

  @override
  String get gmpEmpty => 'ಇನ್ನೂ GMP ದಾಖಲಾಗಿಲ್ಲ.';

  @override
  String get gmpDisclaimer =>
      'GMP ಅಧಿಕೃತವಲ್ಲ, ಕೇವಲ ಸೂಚಕ. ಇದು ಲಿಸ್ಟಿಂಗ್ ಬೆಲೆಯ ಖಾತರಿಯಲ್ಲ.';

  @override
  String gmpChartLabel(int count, String first, String last) {
    return 'GMP ಚಾರ್ಟ್, $count ದಿನ. ಮೊದಲು ₹$first, ಇತ್ತೀಚಿನದು ₹$last.';
  }

  @override
  String gmpUpdated(String time) {
    return '$time ಕ್ಕೆ ಅಪ್‌ಡೇಟ್';
  }

  @override
  String gmpSinceYesterday(String delta) {
    return 'ನಿನ್ನೆಯಿಂದ $delta';
  }

  @override
  String get subscriptionEmpty =>
      'ಬಿಡ್ಡಿಂಗ್ ಆರಂಭವಾದ ನಂತರ ಚಂದಾದಾರಿಕೆ ಅಂಕಿಅಂಶ ಕಾಣಿಸುತ್ತದೆ.';

  @override
  String get catQib => 'QIB';

  @override
  String get catNii => 'NII / HNI';

  @override
  String get catRetail => 'ರಿಟೇಲ್';

  @override
  String get catEmployee => 'ಉದ್ಯೋಗಿ';

  @override
  String get catTotal => 'ಒಟ್ಟು';

  @override
  String get finRevenue => 'ಆದಾಯ';

  @override
  String get finProfit => 'ಲಾಭ';

  @override
  String get finAssets => 'ಆಸ್ತಿ';

  @override
  String get finNetWorth => 'ನಿವ್ವಳ ಮೌಲ್ಯ';

  @override
  String get finEbitda => 'EBITDA';

  @override
  String get finBorrowing => 'ಸಾಲ';

  @override
  String get finUnit => 'ಅಂಕಿಅಂಶ ₹ ಕೋಟಿಯಲ್ಲಿ';

  @override
  String get actionShare => 'ಶೇರ್';

  @override
  String get actionCheckAllotment => 'ಅಲಾಟ್‌ಮೆಂಟ್ ನೋಡಿ';

  @override
  String get actionRegistrar => 'ರಿಜಿಸ್ಟ್ರಾರ್ ವೆಬ್‌ಸೈಟ್';

  @override
  String get seeAll => 'ಎಲ್ಲಾ ನೋಡಿ';

  @override
  String get seeMore => 'ಇನ್ನಷ್ಟು ನೋಡಿ';

  @override
  String get seeLess => 'ಕಡಿಮೆ ನೋಡಿ';

  @override
  String get homeOpenNow => 'ಈಗ ತೆರೆದಿದೆ';

  @override
  String get homeUpcoming => 'ಮುಂಬರುವ';

  @override
  String get homeNoneOpen => 'ಇಂದು ಯಾವ ಇಶ್ಯೂ ತೆರೆದಿಲ್ಲ';

  @override
  String get homeNoneUpcoming => 'ಇನ್ನೂ ಏನನ್ನೂ ಘೋಷಿಸಿಲ್ಲ';

  @override
  String homeNext(String name) {
    return 'ಮುಂದೆ: $name';
  }

  @override
  String get homeTopGmp => 'ಟಾಪ್ GMP';

  @override
  String get homeTopSubscribed => 'ಹೆಚ್ಚು ಚಂದಾದಾರಿಕೆ';

  @override
  String get homeAllotment => 'ಮುಂಬರುವ ಅಲಾಟ್‌ಮೆಂಟ್';

  @override
  String get allotToday => 'ಇಂದು';

  @override
  String get allotTomorrow => 'ನಾಳೆ';

  @override
  String allotInDays(int count) {
    return '$count ದಿನಗಳಲ್ಲಿ';
  }

  @override
  String get homeLiveTitle => 'ಲೈವ್ ಮತ್ತು ಮುಂಬರುವ';

  @override
  String get homeListedTitle => 'ಇತ್ತೀಚೆಗೆ ಲಿಸ್ಟ್ ಆದವು';

  @override
  String listedOn(String date) {
    return 'ಲಿಸ್ಟಿಂಗ್ $date';
  }

  @override
  String get labelIssuePrice => 'ಇಶ್ಯೂ ಬೆಲೆ';

  @override
  String get labelListingGain => 'ಲಿಸ್ಟಿಂಗ್ ಲಾಭ';

  @override
  String get labelListingLoss => 'ಲಿಸ್ಟಿಂಗ್ ನಷ್ಟ';

  @override
  String get ipoNotFound => 'ಈ IPO ನಮ್ಮ ಪಟ್ಟಿಯಲ್ಲಿ ಇಲ್ಲ.';

  @override
  String get loading => 'ಲೋಡ್ ಆಗುತ್ತಿದೆ';

  @override
  String get navNews => 'ಸುದ್ದಿ';

  @override
  String get newsTitle => 'IPO ಸುದ್ದಿ';

  @override
  String get newsKicker => 'ದಿನವಿಡೀ ಅಪ್‌ಡೇಟ್';

  @override
  String get newsLede => 'ಭಾರತೀಯ IPO ಗಳಲ್ಲಿ ಇಂದು ಏನಾಗುತ್ತಿದೆ, ಸರಳವಾಗಿ.';

  @override
  String get newsUnavailable => 'ಇನ್ನೂ ಸುದ್ದಿ ಇಲ್ಲ. ಸ್ವಲ್ಪ ಸಮಯದ ನಂತರ ನೋಡಿ.';

  @override
  String get newsDisclaimer =>
      'ಲೇಖನಗಳನ್ನು IPO Investor ವರದಿಯಾದ ಸಂಗತಿಗಳು ಮತ್ತು ನಮ್ಮ ಸ್ವಂತ IPO ಡೇಟಾದಿಂದ ಬರೆಯುತ್ತದೆ. ಇಲ್ಲಿರುವುದು ಯಾವುದೂ ಹೂಡಿಕೆ ಸಲಹೆಯಲ್ಲ.';

  @override
  String get newsReadStory => 'ಇನ್ನಷ್ಟು ಓದಿ';

  @override
  String get newsJustNow => 'ಈಗಷ್ಟೇ';

  @override
  String newsMinutesAgo(int count) {
    return '$count ನಿಮಿಷದ ಹಿಂದೆ';
  }

  @override
  String newsHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ಗಂಟೆ ಹಿಂದೆ',
      one: '1 ಗಂಟೆ ಹಿಂದೆ',
    );
    return '$_temp0';
  }

  @override
  String newsDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ದಿನ ಹಿಂದೆ',
      one: '1 ದಿನ ಹಿಂದೆ',
    );
    return '$_temp0';
  }

  @override
  String get newsInTheNews => 'ಸುದ್ದಿಯಲ್ಲಿ';

  @override
  String get newsAll => 'ಎಲ್ಲಾ';

  @override
  String get newsCompanies => 'ಸುದ್ದಿಯಲ್ಲಿರುವ ಕಂಪನಿಗಳು';

  @override
  String get homeNewsTitle => 'ಇತ್ತೀಚಿನ ಸುದ್ದಿ';

  @override
  String newsOffline(String time) {
    return 'ಆಫ್‌ಲೈನ್. $time ರಂದು ಉಳಿಸಿದ ಸುದ್ದಿ ತೋರಿಸಲಾಗುತ್ತಿದೆ.';
  }

  @override
  String get notifTitle => 'ನೋಟಿಫಿಕೇಶನ್‌ಗಳು';

  @override
  String get notifTooltip => 'ಸೆಟ್ಟಿಂಗ್ಸ್';

  @override
  String get notifAlertsTitle => 'IPO ಅಲರ್ಟ್‌ಗಳು';

  @override
  String get notifOnHere => 'ಈ ಫೋನ್‌ಗೆ ಆನ್ ಆಗಿದೆ.';

  @override
  String get notifPitch => 'ಆ್ಯಪ್ ತೆರೆಯದೆಯೇ ಮುಖ್ಯ ದಿನಗಳಲ್ಲಿ ಅಲರ್ಟ್ ಪಡೆಯಿರಿ.';

  @override
  String get notifUnavailable =>
      'ಈ ಬಿಲ್ಡ್‌ನಲ್ಲಿ ನೋಟಿಫಿಕೇಶನ್ ಇನ್ನೂ ಸೆಟ್ ಆಗಿಲ್ಲ.';

  @override
  String get notifBlocked =>
      'IPO Investor ಗೆ ನೋಟಿಫಿಕೇಶನ್ ನಿರ್ಬಂಧಿಸಲಾಗಿದೆ. ಫೋನ್ ಸೆಟ್ಟಿಂಗ್ಸ್‌ನಲ್ಲಿ ಅನುಮತಿಸಿ, ನಂತರ ಹಿಂತಿರುಗಿ.';

  @override
  String get notifOpenSettings => 'ಸೆಟ್ಟಿಂಗ್ಸ್ ತೆರೆಯಿರಿ';

  @override
  String get notifAsks => 'ಇದನ್ನು ಆನ್ ಮಾಡಿದಾಗ ನಿಮ್ಮ ಫೋನ್ ಅನುಮತಿ ಕೇಳುತ್ತದೆ.';

  @override
  String get notifNewIpo => 'ಹೊಸ IPO ಘೋಷಣೆ';

  @override
  String get notifNewIpoHint => 'ಮುಂಬರುವ IPO ಮೊದಲ ಬಾರಿ ಕಾಣಿಸಿದಾಗ.';

  @override
  String get notifOpen => 'IPO ತೆರೆಯುತ್ತದೆ';

  @override
  String get notifOpenHint => 'ಬಿಡ್ಡಿಂಗ್ ಆರಂಭವಾಗುವ ದಿನ.';

  @override
  String get notifClosing => 'ಇಂದು ಮುಚ್ಚುತ್ತದೆ';

  @override
  String get notifClosingHint => 'ಅರ್ಜಿ ಸಲ್ಲಿಸಲು ಕೊನೆಯ ದಿನ.';

  @override
  String get notifAllotment => 'ಅಲಾಟ್‌ಮೆಂಟ್ ದಿನಾಂಕ';

  @override
  String get notifAllotmentHint =>
      'ಅಲಾಟ್‌ಮೆಂಟ್ ಅಂತಿಮವಾಗುವ ದಿನ, ಪರಿಶೀಲಿಸಲು ಲಿಂಕ್‌ನೊಂದಿಗೆ.';

  @override
  String get notifListing => 'ಲಿಸ್ಟಿಂಗ್ ದಿನಾಂಕ';

  @override
  String get notifListingHint => 'ಷೇರುಗಳು ಲಿಸ್ಟ್ ಆಗುವ ಬೆಳಿಗ್ಗೆ.';

  @override
  String get notifResult => 'ಲಿಸ್ಟಿಂಗ್ ಲಾಭ ಅಥವಾ ನಷ್ಟ';

  @override
  String get notifResultHint =>
      'ತಿಳಿದ ನಂತರ, ಇಶ್ಯೂ ಬೆಲೆಗೆ ಹೋಲಿಸಿದ ನಿಜವಾದ ಲಿಸ್ಟಿಂಗ್ ಬೆಲೆ.';

  @override
  String get notifSavedHere => 'ಈ ಫೋನ್‌ನಲ್ಲಿ ಉಳಿಸಲಾಗಿದೆ.';

  @override
  String get notifSaveFailed =>
      'ಉಳಿಸಲಾಗಲಿಲ್ಲ. ಸಂಪರ್ಕ ಪರಿಶೀಲಿಸಿ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get notifDeviceId => 'ಸಾಧನ ID (ಸಹಾಯಕ್ಕಾಗಿ)';

  @override
  String get notifView => 'ನೋಡಿ';

  @override
  String get notifHistoryTitle => 'ಇತ್ತೀಚಿನ ಅಲರ್ಟ್‌ಗಳು';

  @override
  String get notifHistoryHint => 'ಆ್ಯಪ್‌ಗೆ ಕಳುಹಿಸಿದ ಕೊನೆಯ 15 ಅಲರ್ಟ್‌ಗಳು.';

  @override
  String get notifHistoryEmpty => 'ಇನ್ನೂ ಯಾವ ಅಲರ್ಟ್ ಕಳುಹಿಸಿಲ್ಲ.';

  @override
  String get notifHistoryError => 'ಇತ್ತೀಚಿನ ಅಲರ್ಟ್‌ಗಳನ್ನು ಲೋಡ್ ಮಾಡಲಾಗಲಿಲ್ಲ.';

  @override
  String get notifHistoryRetry => 'ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ';

  @override
  String get notifHistoryTooltip => 'ನೋಟಿಫಿಕೇಶನ್‌ಗಳು';

  @override
  String get notifHistoryPageTitle => 'ನೋಟಿಫಿಕೇಶನ್‌ಗಳು';

  @override
  String get settingsTitle => 'ಸೆಟ್ಟಿಂಗ್ಸ್';

  @override
  String get settingsNotifications => 'ನೋಟಿಫಿಕೇಶನ್‌ಗಳು';

  @override
  String get settingsAppearance => 'ನೋಟ';

  @override
  String get settingsTheme => 'ಥೀಮ್';

  @override
  String get settingsThemeSystem => 'ಸಿಸ್ಟಮ್';

  @override
  String get settingsThemeLight => 'ಲೈಟ್';

  @override
  String get settingsThemeDark => 'ಡಾರ್ಕ್';

  @override
  String get settingsThemeHint =>
      'ಸಿಸ್ಟಮ್ ನಿಮ್ಮ ಫೋನ್‌ನ ಲೈಟ್ ಅಥವಾ ಡಾರ್ಕ್ ಮೋಡ್ ಅನ್ನು ಅನುಸರಿಸುತ್ತದೆ.';

  @override
  String get settingsAbout => 'ಬಗ್ಗೆ';

  @override
  String get settingsVersion => 'ಆ್ಯಪ್ ಆವೃತ್ತಿ';

  @override
  String get splashTagline =>
      'IPO ದಿನಾಂಕ, ಬೆಲೆ ಶ್ರೇಣಿ ಮತ್ತು ಚಂದಾದಾರಿಕೆ ಒಂದೇ ಕಡೆ';

  @override
  String get splashChipDates => 'IPO ದಿನಾಂಕಗಳು';

  @override
  String get splashChipGmp => 'ಬೆಲೆ ಶ್ರೇಣಿ';

  @override
  String get splashChipSubscription => 'ಚಂದಾದಾರಿಕೆ';

  @override
  String get notifToday => 'ಇಂದು';

  @override
  String get notifYesterday => 'ನಿನ್ನೆ';

  @override
  String get playUpdateReady => 'ಅಪ್‌ಡೇಟ್ ಸಿದ್ಧವಾಗಿದೆ';

  @override
  String get playUpdateRestart => 'ರೀಸ್ಟಾರ್ಟ್';

  @override
  String get newsArticleDisclaimer =>
      'ಈ ಲೇಖನ ಮಾಹಿತಿಗಾಗಿ ಮಾತ್ರ, ಹೂಡಿಕೆ ಸಲಹೆಯಲ್ಲ.';

  @override
  String get newsViewIpo => 'IPO ವಿವರ ನೋಡಿ';

  @override
  String get newsArticleMissing => 'ಈ ಲೇಖನ ಈಗ ಲಭ್ಯವಿಲ್ಲ.';

  @override
  String get sectionApplicationSizes => 'ಅರ್ಜಿ ಗಾತ್ರಗಳು';

  @override
  String get sectionAllotmentChance => 'ಅಲಾಟ್‌ಮೆಂಟ್ ಸಾಧ್ಯತೆ';

  @override
  String get sectionDocuments => 'ಆಫರ್ ದಾಖಲೆಗಳು';

  @override
  String get sectionRegistrarContact => 'ರಿಜಿಸ್ಟ್ರಾರ್ ಸಂಪರ್ಕ';

  @override
  String get rungRetailMin => 'ರಿಟೇಲ್ (ಕನಿಷ್ಠ)';

  @override
  String get rungRetailMax => 'ರಿಟೇಲ್ (ಗರಿಷ್ಠ)';

  @override
  String get rungIndividualMin => 'ವೈಯಕ್ತಿಕ (ಕನಿಷ್ಠ)';

  @override
  String get rungShniMin => 'sHNI (ಕನಿಷ್ಠ)';

  @override
  String get rungShniMax => 'sHNI (ಗರಿಷ್ಠ)';

  @override
  String get rungBhniMin => 'bHNI (ಕನಿಷ್ಠ)';

  @override
  String get ladderLots => 'ಲಾಟ್';

  @override
  String get ladderShares => 'ಷೇರುಗಳು';

  @override
  String get ladderAmount => 'ಮೊತ್ತ';

  @override
  String get ladderFoot =>
      'ಬೆಲೆ ಪಟ್ಟಿಯ ಗರಿಷ್ಠ ಬೆಲೆಯಲ್ಲಿ. ರಿಟೇಲ್ ₹2 ಲಕ್ಷದವರೆಗೆ, sHNI ₹2–10 ಲಕ್ಷ, bHNI ₹10 ಲಕ್ಷಕ್ಕಿಂತ ಹೆಚ್ಚು.';

  @override
  String get ladderFootSme =>
      'ಬೆಲೆ ಪಟ್ಟಿಯ ಗರಿಷ್ಠ ಬೆಲೆಯಲ್ಲಿ. SME ನಲ್ಲಿ ವ್ಯಕ್ತಿಗಳು ಕನಿಷ್ಠ ಅರ್ಜಿ ಮಾತ್ರ ಸಲ್ಲಿಸುತ್ತಾರೆ; ಅದಕ್ಕಿಂತ ದೊಡ್ಡದು HNI (sHNI ₹10 ಲಕ್ಷದವರೆಗೆ).';

  @override
  String get catShni => 'sNII · ₹2L–₹10L';

  @override
  String get catBhni => 'bNII · ₹10L ಮೇಲೆ';

  @override
  String get catEmployeeShort => 'ಉದ್ಯೋಗಿ';

  @override
  String get catShareholder => 'ಷೇರುದಾರ';

  @override
  String get bookBid => 'ಬಿಡ್';

  @override
  String get bookApplications => 'ಅರ್ಜಿಗಳು';

  @override
  String get bookDemand => 'ಬೇಡಿಕೆ';

  @override
  String get bookTitle => 'ವರ್ಗವಾರು ಬಿಡ್ಡಿಂಗ್';

  @override
  String bookFootNse(String at) {
    return 'NSE ನಲ್ಲಿನ ಬಿಡ್‌ಗಳು, $at ರಂತೆ. sNII ಮತ್ತು bNII NII ನ ಭಾಗಗಳು. ಬೇಡಿಕೆ ಬೆಲೆ ಪಟ್ಟಿಯ ಗರಿಷ್ಠದಲ್ಲಿ.';
  }

  @override
  String bookFootAll(String at) {
    return 'NSE ಮತ್ತು BSE ಎರಡರ ಬಿಡ್‌ಗಳು, $at ರಂತೆ. sNII ಮತ್ತು bNII NII ನ ಭಾಗಗಳು. ಬೇಡಿಕೆ ಬೆಲೆ ಪಟ್ಟಿಯ ಗರಿಷ್ಠದಲ್ಲಿ.';
  }

  @override
  String chanceOneIn(String count) {
    return 'ಕನಿಷ್ಠ $count ರಲ್ಲಿ 1';
  }

  @override
  String get chanceAll => 'ಪ್ರತಿ ಮಾನ್ಯ ಅರ್ಜಿಗೆ ಷೇರು ಸಿಗಬೇಕು';

  @override
  String get chanceHigh => 'ಹೆಚ್ಚು';

  @override
  String get chanceGood => 'ಒಳ್ಳೆಯದು';

  @override
  String get chanceLow => 'ಕಡಿಮೆ';

  @override
  String get chanceVeryLow => 'ತುಂಬಾ ಕಡಿಮೆ';

  @override
  String get chanceRetail => 'ರಿಟೇಲ್';

  @override
  String get chanceShni => 'sHNI';

  @override
  String get docRhp => 'ರೆಡ್ ಹೆರಿಂಗ್ ಪ್ರಾಸ್ಪೆಕ್ಟಸ್';

  @override
  String get docRatios => 'ಇಶ್ಯೂ ಬೆಲೆಯ ಆಧಾರ';

  @override
  String get docAnchor => 'ಆಂಕರ್ ಹಂಚಿಕೆ';

  @override
  String get docForms => 'ಅರ್ಜಿ ನಮೂನೆ';

  @override
  String get labelContact => 'ಸಂಪರ್ಕ';

  @override
  String get labelAddress => 'ವಿಳಾಸ';

  @override
  String get zoneIndividual => 'ವೈಯಕ್ತಿಕ';

  @override
  String get zoneBhni => 'bHNI';

  @override
  String get demandShareTitle => 'ಹಣ ಎಲ್ಲಿದೆ';

  @override
  String get demandTotal => 'ಒಟ್ಟು ಬೇಡಿಕೆ';

  @override
  String applicationsCount(String count) {
    return '$count ಅರ್ಜಿಗಳು';
  }

  @override
  String get chanceNoteAll =>
      'ಕನಿಷ್ಠ ಅರ್ಜಿಗಾಗಿ ಪ್ರತಿ ವರ್ಗದ ಚಂದಾದಾರಿಕೆಯಿಂದ ಲೆಕ್ಕಹಾಕಿದ್ದು. ಕೆಲವರು ಒಂದಕ್ಕಿಂತ ಹೆಚ್ಚು ಲಾಟ್‌ಗೆ ಬಿಡ್ ಮಾಡುವುದರಿಂದ ನಿಜವಾದ ಸಾಧ್ಯತೆ ಸ್ವಲ್ಪ ಉತ್ತಮ.';

  @override
  String lotsExact(String count) {
    return '$count ಲಾಟ್';
  }

  @override
  String lotsRange(String from, String to) {
    return '$from–$to ಲಾಟ್';
  }

  @override
  String lotsFrom(String count) {
    return '$count+ ಲಾಟ್';
  }

  @override
  String get sortPrice => 'ಬೆಲೆ (ಹೆಚ್ಚು → ಕಡಿಮೆ)';

  @override
  String get sortOpenDate => 'ಆರಂಭ ದಿನಾಂಕ (ಇತ್ತೀಚಿನದು ಮೊದಲು)';

  @override
  String get sortCloseDate => 'ಮುಕ್ತಾಯ ದಿನಾಂಕ (ಇತ್ತೀಚಿನದು ಮೊದಲು)';

  @override
  String get sortAllotmentDate => 'ಅಲಾಟ್‌ಮೆಂಟ್ ದಿನಾಂಕ (ಇತ್ತೀಚಿನದು ಮೊದಲು)';

  @override
  String get sortListingDate => 'ಲಿಸ್ಟಿಂಗ್ ದಿನಾಂಕ (ಇತ್ತೀಚಿನದು ಮೊದಲು)';

  @override
  String get applicationsTitle => 'ಅರ್ಜಿಗಳು';

  @override
  String applicationsUpTo(String count) {
    return '≤ $count';
  }

  @override
  String get applicationsReported => 'NSE ವರದಿ ಮಾಡಿದಂತೆ';

  @override
  String applicationsMinimum(String lots) {
    return 'ಚಿಕ್ಕ ಅರ್ಜಿ: $lots';
  }

  @override
  String get applicationsFoot =>
      '≤ ಎಂದರೆ ಗರಿಷ್ಠ ಸಾಧ್ಯ ಸಂಖ್ಯೆ: ಬಿಡ್ ಮಾಡಿದ ಷೇರುಗಳನ್ನು ಆ ವರ್ಗದ ಚಿಕ್ಕ ಅರ್ಜಿಯಿಂದ ಭಾಗಿಸಿದ್ದು. ಹೆಚ್ಚು ಬಿಡ್ ಮಾಡಿದವರಿದ್ದರೆ ನಿಜವಾದ ಸಂಖ್ಯೆ ಕಡಿಮೆ.';

  @override
  String get sectionKeyIndicators => 'ಪ್ರಮುಖ ಸೂಚಕಗಳು';

  @override
  String get kpiRoe => 'ROE';

  @override
  String get kpiRoce => 'ROCE';

  @override
  String get kpiRonw => 'RoNW';

  @override
  String get kpiDebtEquity => 'ಡೆಬ್ಟ್ / ಈಕ್ವಿಟಿ';

  @override
  String get kpiPatMargin => 'PAT ಮಾರ್ಜಿನ್';

  @override
  String get kpiEbitdaMargin => 'EBITDA ಮಾರ್ಜಿನ್';

  @override
  String get kpiPriceToBook => 'ಪ್ರೈಸ್ ಟು ಬುಕ್';

  @override
  String get kpiNegative => 'ಋಣಾತ್ಮಕ';

  @override
  String get valuationTitle => 'ಮೌಲ್ಯಮಾಪನ';

  @override
  String get valuationPre => 'ಇಶ್ಯೂ ಮೊದಲು';

  @override
  String get valuationPost => 'ಇಶ್ಯೂ ನಂತರ';

  @override
  String get valuationEps => 'EPS';

  @override
  String get valuationPe => 'P/E';

  @override
  String get valuationPromoter => 'ಪ್ರವರ್ತಕರ ಪಾಲು';

  @override
  String get valuationMarketCap => 'ಮಾರ್ಕೆಟ್ ಕ್ಯಾಪ್';

  @override
  String get peersTitle => 'ಲಿಸ್ಟ್ ಆದ ಸಮಾನ ಕಂಪನಿಗಳು, RHP ಯಿಂದ';

  @override
  String get peersPe => 'P/E';

  @override
  String get peersRonw => 'RoNW';

  @override
  String get peersEps => 'EPS';

  @override
  String get peersThisIpo => 'ಈ IPO';

  @override
  String get peersNoPe => 'RHP ಯಲ್ಲಿ ಇಶ್ಯೂದಾರರಿಗೆ P/E ಇಲ್ಲ';

  @override
  String get kpiFoot =>
      'ಕಂಪನಿ ತನ್ನ ಆಫರ್ ದಾಖಲೆಯಲ್ಲಿ ತಿಳಿಸಿದಂತೆ. ಇವು ಇಶ್ಯೂದಾರರ ಸ್ವಂತ ಅಂಕಿಅಂಶಗಳು, ರೇಟಿಂಗ್ ಅಲ್ಲ.';

  @override
  String get settingsHelpTitle => 'ಸಹಾಯ ಮತ್ತು ಪ್ರತಿಕ್ರಿಯೆ';

  @override
  String get settingsRateApp => 'ಆ್ಯಪ್‌ಗೆ ರೇಟಿಂಗ್ ನೀಡಿ';

  @override
  String get settingsRateAppSubtitle =>
      'Google Play ಯಲ್ಲಿ ವಿಮರ್ಶೆ ಇತರರಿಗೆ ನಮ್ಮನ್ನು ಹುಡುಕಲು ಸಹಾಯ ಮಾಡುತ್ತದೆ';

  @override
  String get settingsShareApp => 'ಆ್ಯಪ್ ಶೇರ್ ಮಾಡಿ';

  @override
  String get settingsShareAppSubtitle =>
      'IPO Investor ಅನ್ನು ಸ್ನೇಹಿತರಿಗೆ ಕಳುಹಿಸಿ';

  @override
  String settingsShareMessage(String url) {
    return 'IPO ಚಂದಾದಾರಿಕೆ, ಅಲಾಟ್‌ಮೆಂಟ್ ಸಾಧ್ಯತೆ ಮತ್ತು ಲಿಸ್ಟಿಂಗ್ ದಿನಾಂಕಗಳನ್ನು ಒಂದೇ ಆ್ಯಪ್‌ನಲ್ಲಿ ಟ್ರ್ಯಾಕ್ ಮಾಡಿ: $url';
  }

  @override
  String get settingsFaq => 'FAQ ಗಳು';

  @override
  String get settingsFaqSubtitle =>
      'ಚಂದಾದಾರಿಕೆ, ಅಲಾಟ್‌ಮೆಂಟ್ ಮತ್ತು ಇನ್ನಷ್ಟು, ಸರಳವಾಗಿ';

  @override
  String get settingsSupport => 'ಸಹಾಯ ಮತ್ತು ಬೆಂಬಲ';

  @override
  String get settingsSupportSubtitle => 'ತಪ್ಪು ಅಂಕಿಅಂಶ ಅಥವಾ ಸಮಸ್ಯೆ ವರದಿ ಮಾಡಿ';

  @override
  String get liveTitle => 'ಲೈವ್ ನೋಡಿ';

  @override
  String get livePhaseOpen => 'ಲೈವ್';

  @override
  String get livePhasePreOpen => 'ಪ್ರೀ-ಓಪನ್';

  @override
  String get livePhaseBefore => 'ಬೆಳಿಗ್ಗೆ 9:15 ಕ್ಕೆ ತೆರೆಯುತ್ತದೆ';

  @override
  String get livePhaseClosed => 'ಮಾರುಕಟ್ಟೆ ಮುಚ್ಚಿದೆ';

  @override
  String get livePhaseWeekend => 'ವಾರಾಂತ್ಯಕ್ಕೆ ಮುಚ್ಚಿದೆ';

  @override
  String liveUpdated(String time) {
    return '$time ರಂತೆ';
  }

  @override
  String liveStale(String time) {
    return 'ನಮ್ಮ ಬಳಿ ಇರುವ ಕೊನೆಯ ಬೆಲೆ, $time ರಿಂದ';
  }

  @override
  String get liveOpen => 'ಓಪನ್';

  @override
  String get liveHigh => 'ದಿನದ ಗರಿಷ್ಠ';

  @override
  String get liveLow => 'ದಿನದ ಕನಿಷ್ಠ';

  @override
  String get livePrevClose => 'ಹಿಂದಿನ ಕ್ಲೋಸ್';

  @override
  String get liveVolume => 'ವಾಲ್ಯೂಮ್';

  @override
  String get liveListingHigh => 'ಲಿಸ್ಟಿಂಗ್ ನಂತರದ ಗರಿಷ್ಠ';

  @override
  String get liveListingLow => 'ಲಿಸ್ಟಿಂಗ್ ನಂತರದ ಕನಿಷ್ಠ';

  @override
  String liveVsIssue(String change, String price) {
    return 'ಇಶ್ಯೂ ಬೆಲೆ $price ಗೆ ಹೋಲಿಸಿದರೆ $change';
  }

  @override
  String get liveRange5m => '5 ನಿಮಿಷ';

  @override
  String get liveRange15m => '15 ನಿಮಿಷ';

  @override
  String get liveRangeDaily => 'ದೈನಿಕ';

  @override
  String get liveNoChart => 'ಷೇರು ವಹಿವಾಟಾದ ನಂತರ ಚಾರ್ಟ್ ತುಂಬುತ್ತದೆ.';

  @override
  String get liveUnavailable => 'ಲೈವ್ ಬೆಲೆ ಈಗ ಲಭ್ಯವಿಲ್ಲ.';

  @override
  String get liveFoot =>
      'NSE ನಲ್ಲಿ ಕೊನೆಯ ವಹಿವಾಟು ಬೆಲೆ. ಮಾರುಕಟ್ಟೆ ತೆರೆದಿರುವಾಗ ಪ್ರತಿ 30 ಸೆಕೆಂಡಿಗೆ ರಿಫ್ರೆಶ್ ಆಗುತ್ತದೆ.';

  @override
  String get settingsLanguage => 'ಭಾಷೆ';

  @override
  String get settingsLanguageSystem => 'ಫೋನ್‌ನ ಭಾಷೆ';

  @override
  String get updateYourVersion => 'ನಿಮ್ಮ ವರ್ಷನ್';

  @override
  String get updateNewVersion => 'ಹೊಸ ವರ್ಷನ್';

  @override
  String get updatePointQuick => 'ಒಂದು ನಿಮಿಷಕ್ಕಿಂತ ಕಡಿಮೆ ಸಮಯ ಸಾಕು';

  @override
  String get updatePointSafe =>
      'ನಿಮ್ಮ ಅಲರ್ಟ್‌ಗಳು ಮತ್ತು ಸೆಟ್ಟಿಂಗ್‌ಗಳು ಹಾಗೆಯೇ ಉಳಿಯುತ್ತವೆ';

  @override
  String get updatePointFree => 'Google Play ನಲ್ಲಿ ಉಚಿತ';

  @override
  String get playUpdateReadyMessage =>
      'ಇನ್‌ಸ್ಟಾಲ್ ಪೂರ್ಣಗೊಳಿಸಲು ರೀಸ್ಟಾರ್ಟ್ ಮಾಡಿ.';

  @override
  String get adLabel => 'ಜಾಹೀರಾತು';

  @override
  String get adChoices => 'ಜಾಹೀರಾತು ಆಯ್ಕೆಗಳು';

  @override
  String get adTesterOn => 'ಈ ಫೋನ್‌ನಲ್ಲಿ ಪರೀಕ್ಷಾ ಜಾಹೀರಾತುಗಳು ಆನ್ ಆಗಿವೆ';

  @override
  String get adTesterOff => 'ಈ ಫೋನ್‌ನಲ್ಲಿ ಪರೀಕ್ಷಾ ಜಾಹೀರಾತುಗಳು ಆಫ್ ಆಗಿವೆ';
}
