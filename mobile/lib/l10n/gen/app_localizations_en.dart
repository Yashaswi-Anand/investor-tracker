// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Investor';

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
      'We\'re updating Investor. Please check again in a few minutes.';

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
  String get quickLinkIposHint => 'GMP, subscription and dates';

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
  String get onboardingTitle2 => 'GMP and subscription';

  @override
  String get onboardingBody2 =>
      'Grey market premium and live subscription, updated through the day.';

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
  String get logoLabel => 'Investor logo';
}
