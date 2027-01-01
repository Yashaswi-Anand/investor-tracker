// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malayalam (`ml`).
class AppLocalizationsMl extends AppLocalizations {
  AppLocalizationsMl([String locale = 'ml']) : super(locale);

  @override
  String get appTitle => 'IPO Investor';

  @override
  String get retry => 'വീണ്ടും ശ്രമിക്കുക';

  @override
  String get close => 'അടയ്ക്കുക';

  @override
  String get later => 'പിന്നീട്';

  @override
  String get next => 'അടുത്തത്';

  @override
  String get skip => 'ഒഴിവാക്കുക';

  @override
  String get getStarted => 'തുടങ്ങാം';

  @override
  String get goHome => 'ഹോമിലേക്ക് പോകുക';

  @override
  String get openInBrowser => 'ബ്രൗസറിൽ തുറക്കുക';

  @override
  String get maintenanceTitle => 'ഉടൻ തിരിച്ചെത്തും';

  @override
  String get maintenanceMessage =>
      'ഞങ്ങൾ IPO Investor അപ്ഡേറ്റ് ചെയ്യുകയാണ്. കുറച്ച് മിനിറ്റ് കഴിഞ്ഞ് വീണ്ടും നോക്കുക.';

  @override
  String get forceUpdateTitle => 'അപ്ഡേറ്റ് ആവശ്യമാണ്';

  @override
  String get forceUpdateMessage =>
      'ഈ വേർഷന് ഇനി പിന്തുണയില്ല. IPO ട്രാക്ക് ചെയ്യാൻ അപ്ഡേറ്റ് ചെയ്യുക.';

  @override
  String get updateNow => 'ഇപ്പോൾ അപ്ഡേറ്റ് ചെയ്യുക';

  @override
  String get softUpdateTitle => 'അപ്ഡേറ്റ് ലഭ്യമാണ്';

  @override
  String softUpdateMessage(String version) {
    return 'വേർഷൻ $version തയ്യാറാണ്, മെച്ചപ്പെടുത്തലുകളോടെ.';
  }

  @override
  String get notFoundTitle => 'പേജ് കണ്ടെത്തിയില്ല';

  @override
  String get notFoundMessage => 'ഈ ലിങ്ക് ആപ്പിൽ ഒന്നും തുറക്കുന്നില്ല.';

  @override
  String get homeGreeting => 'ഇന്നത്തെ IPO';

  @override
  String get quickLinksTitle => 'പര്യവേക്ഷണം';

  @override
  String get quickLinkIpos => 'എല്ലാ IPO';

  @override
  String get quickLinkIposHint => 'സബ്സ്ക്രിപ്ഷൻ, പ്രൈസ് ബാൻഡ്, തീയതികൾ';

  @override
  String get quickLinkAllotment => 'അലോട്ട്മെന്റ്';

  @override
  String get quickLinkAllotmentHint => 'നിങ്ങളുടെ PAN-ന്റെ സ്റ്റാറ്റസ് നോക്കുക';

  @override
  String get quickLinkNews => 'വാർത്തകൾ';

  @override
  String get quickLinkNewsHint => 'ഫയലിങ്ങുകളും ലിസ്റ്റിങ്ങുകളും';

  @override
  String get staleConfig =>
      'സേവ് ചെയ്ത വിവരങ്ങൾ കാണിക്കുന്നു. റിഫ്രഷ് ചെയ്യാൻ താഴേക്ക് വലിക്കുക.';

  @override
  String get errorNetwork =>
      'കണക്ഷൻ ഇല്ല. ഇന്റർനെറ്റ് പരിശോധിച്ച് വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get errorServer =>
      'സെർവർ ശരിയായി പ്രതികരിച്ചില്ല. കുറച്ച് കഴിഞ്ഞ് ശ്രമിക്കുക.';

  @override
  String get errorGeneric => 'എന്തോ പിശക് സംഭവിച്ചു. വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get onboardingTitle1 => 'എല്ലാ IPO-യും, ഒരിടത്ത്';

  @override
  String get onboardingBody1 =>
      'മെയിൻബോർഡ്, SME ഇഷ്യൂകൾ — തീയതികൾ, പ്രൈസ് ബാൻഡ്, ലോട്ട് സൈസ് സഹിതം.';

  @override
  String get onboardingTitle2 => 'ലൈവ് സബ്സ്ക്രിപ്ഷൻ';

  @override
  String get onboardingBody2 => 'ലൈവ് സബ്സ്ക്രിപ്ഷൻ, ദിവസം മുഴുവൻ അപ്ഡേറ്റ്.';

  @override
  String get onboardingTitle3 => 'ഒറ്റ ടാപ്പിൽ അലോട്ട്മെന്റ്';

  @override
  String get onboardingBody3 =>
      'നിങ്ങളുടെ PAN ഒരിക്കൽ സേവ് ചെയ്യൂ, എല്ലാ അലോട്ട്മെന്റും ആപ്പിൽ നിന്ന് നോക്കൂ.';

  @override
  String bannerLabel(String title, int index, int count) {
    return '$title. ബാനർ $index / $count.';
  }

  @override
  String get logoLabel => 'IPO Investor ലോഗോ';

  @override
  String get navHome => 'ഹോം';

  @override
  String get navIpos => 'IPO';

  @override
  String get iposTitle => 'IPO';

  @override
  String get searchHint => 'പേര്, സിംബൽ, വില എന്നിവ തിരയുക';

  @override
  String get filterAll => 'എല്ലാം';

  @override
  String get statusOpen => 'തുറന്നത്';

  @override
  String get statusLive => 'ലൈവ്';

  @override
  String get statusUpcoming => 'വരാനിരിക്കുന്നത്';

  @override
  String get statusAllotment => 'അലോട്ട്മെന്റ്';

  @override
  String get statusClosed => 'അടച്ചത്';

  @override
  String get statusListed => 'ലിസ്റ്റഡ്';

  @override
  String get boardAll => 'എല്ലാ ബോർഡും';

  @override
  String get boardMainboard => 'മെയിൻബോർഡ്';

  @override
  String get boardSme => 'SME';

  @override
  String get sortLabel => 'ക്രമം';

  @override
  String get sortLive => 'ലൈവ് ഇഷ്യൂ ആദ്യം';

  @override
  String get sortGmp => 'GMP (കൂടിയത് → കുറഞ്ഞത്)';

  @override
  String get sortGmpPercent => 'GMP % (കൂടിയത് → കുറഞ്ഞത്)';

  @override
  String get sortSubscription => 'സബ്സ്ക്രിപ്ഷൻ (കൂടിയത് → കുറഞ്ഞത്)';

  @override
  String get sortClosingSoon => 'ഏറ്റവും അടുത്തത് ആദ്യം (കൗണ്ട്ഡൗൺ)';

  @override
  String get sortIssueSize => 'ഇഷ്യൂ സൈസ് (വലുത് → ചെറുത്)';

  @override
  String get sortMinInvestment => 'കുറഞ്ഞ നിക്ഷേപം (കുറവ് → കൂടുതൽ)';

  @override
  String get sortName => 'കമ്പനി (A → Z)';

  @override
  String get hotGmp => 'ഉയർന്ന GMP';

  @override
  String get hotMostSubscribed => 'ഏറ്റവും കൂടുതൽ സബ്സ്ക്രൈബ് ചെയ്തത്';

  @override
  String get settingsPrivacy => 'സ്വകാര്യതയും ഡാറ്റയും';

  @override
  String get deleteDataTitle => 'അക്കൗണ്ടും ഡാറ്റയും ഇല്ലാതാക്കുക';

  @override
  String get deleteDataSubtitle =>
      'ഞങ്ങളുടെ പക്കലുള്ള നിങ്ങളുടെ ഡാറ്റ നീക്കം ചെയ്യുക';

  @override
  String get settingsPrivacyPolicy => 'സ്വകാര്യതാ നയം';

  @override
  String get settingsPrivacyPolicySubtitle =>
      'നിങ്ങളുടെ ഡാറ്റ ഞങ്ങൾ എങ്ങനെ കൈകാര്യം ചെയ്യുന്നു';

  @override
  String get settingsTerms => 'നിബന്ധനകളും വ്യവസ്ഥകളും';

  @override
  String get settingsTermsSubtitle => 'IPO Investor ഉപയോഗിക്കാനുള്ള നിയമങ്ങൾ';

  @override
  String get deleteDataIntro =>
      'ഈ ആപ്പ് സൈൻ-ഇൻ ചോദിക്കുന്നില്ല, അതിനാൽ ഇതിന് സ്വന്തമായി അക്കൗണ്ട് ഇല്ല. ഞങ്ങളുടെ സെർവറിൽ ഇത് സൂക്ഷിക്കുന്നത് ഈ ഫോണിന്റെ നോട്ടിഫിക്കേഷൻ രജിസ്ട്രേഷൻ മാത്രമാണ്.';

  @override
  String get deleteDeviceTitle => 'ഈ ഫോൺ';

  @override
  String get deleteDeviceBody =>
      'നിങ്ങളുടെ പുഷ് ടോക്കണും അലേർട്ട് തിരഞ്ഞെടുപ്പുകളും. ഇവ ഇല്ലാതാക്കിയാൽ ഈ ഫോണിൽ IPO അലേർട്ടുകൾ ഉടൻ ഓഫാകും. പിന്നീട് അലേർട്ടുകൾ വീണ്ടും ഓണാക്കാം.';

  @override
  String get deleteDeviceAction => 'ഈ ഫോണിന്റെ ഡാറ്റ ഇല്ലാതാക്കുക';

  @override
  String get deleteDeviceConfirmTitle => 'ഈ ഫോണിന്റെ ഡാറ്റ ഇല്ലാതാക്കണോ?';

  @override
  String get deleteDeviceConfirmBody =>
      'നിങ്ങളുടെ നോട്ടിഫിക്കേഷൻ രജിസ്ട്രേഷനും അലേർട്ട് തിരഞ്ഞെടുപ്പുകളും ഞങ്ങളുടെ സെർവറിൽ നിന്നും ഈ ഫോണിൽ നിന്നും ഇല്ലാതാക്കും. ഇത് തിരികെ എടുക്കാനാവില്ല.';

  @override
  String get deleteDeviceConfirmAction => 'ഇല്ലാതാക്കുക';

  @override
  String get deleteDeviceDone => 'ഇല്ലാതാക്കി';

  @override
  String get deleteAccountTitle => 'വെബ്സൈറ്റ് അക്കൗണ്ട്';

  @override
  String get deleteAccountBody =>
      'നിങ്ങൾ investor.socialriser.com-ൽ സൈൻ-ഇൻ ചെയ്തിട്ടുണ്ടെങ്കിൽ, നിങ്ങളുടെ അക്കൗണ്ട്, സേവ് ചെയ്ത PAN, അലോട്ട്മെന്റ് ഹിസ്റ്ററി എന്നിവ അവിടെയാണ് സൂക്ഷിച്ചിരിക്കുന്നത്. വെബ്സൈറ്റിലെ അക്കൗണ്ട് പേജിൽ നിന്ന് അവ ഇല്ലാതാക്കുക.';

  @override
  String get deleteAccountAction => 'അക്കൗണ്ട് ഇല്ലാതാക്കൽ പേജ് തുറക്കുക';

  @override
  String get cancel => 'റദ്ദാക്കുക';

  @override
  String get filtersButton => 'ഫിൽട്ടർ';

  @override
  String filtersActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ഫിൽട്ടർ ഓണാണ്',
      one: '1 ഫിൽട്ടർ ഓണാണ്',
    );
    return '$_temp0';
  }

  @override
  String get filtersClose => 'ഫിൽട്ടർ അടയ്ക്കുക';

  @override
  String get filterPeriod => 'കാലയളവ്';

  @override
  String get periodAll => 'എല്ലാ സമയവും';

  @override
  String get periodThisWeek => 'ഈ ആഴ്ച';

  @override
  String get periodLastWeek => 'കഴിഞ്ഞ ആഴ്ച';

  @override
  String get periodThisMonth => 'ഈ മാസം';

  @override
  String get periodLastMonth => 'കഴിഞ്ഞ മാസം';

  @override
  String get filterStatus => 'സ്റ്റാറ്റസ്';

  @override
  String get filterPickMany => 'ഇഷ്ടമുള്ളത്ര തിരഞ്ഞെടുക്കാം';

  @override
  String get filterBoard => 'ബോർഡ്';

  @override
  String get filterTiming => 'സമയം';

  @override
  String get closingToday => 'ഇന്ന് അടയ്ക്കുന്നത്';

  @override
  String get filterReset => 'റീസെറ്റ്';

  @override
  String filterShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count IPO കാണിക്കുക',
      one: '1 IPO കാണിക്കുക',
      zero: 'IPO ഒന്നും ഇല്ല',
    );
    return '$_temp0';
  }

  @override
  String filterSummary(int shown, int total) {
    return '$total IPO-യിൽ $shown';
  }

  @override
  String filterRemove(String name) {
    return '$name നീക്കം ചെയ്യുക';
  }

  @override
  String get noMatches => 'ഈ ഫിൽട്ടറുകൾക്ക് യോജിച്ച IPO ഇല്ല.';

  @override
  String get clearFilters => 'ഫിൽട്ടറുകൾ നീക്കുക';

  @override
  String get emptyList => 'കാണിക്കാൻ IPO ഒന്നും ഇതുവരെ ഇല്ല.';

  @override
  String offlineList(String time) {
    return 'ഓഫ്‌ലൈൻ. $time-ന് സേവ് ചെയ്ത പട്ടിക കാണിക്കുന്നു.';
  }

  @override
  String get opensToday => 'ഇന്ന് തുറക്കും';

  @override
  String get opensTomorrow => 'നാളെ തുറക്കും';

  @override
  String opensInDays(int count) {
    return '$count ദിവസത്തിൽ തുറക്കും';
  }

  @override
  String get lastDay => 'അവസാന ദിവസം';

  @override
  String get ringToOpen => 'തുറക്കാൻ';

  @override
  String get ringToList => 'ലിസ്റ്റിംഗിന്';

  @override
  String get splitFresh => 'ഫ്രഷ്';

  @override
  String get splitOfs => 'OFS';

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ദിവസം ബാക്കി',
      one: '1 ദിവസം ബാക്കി',
    );
    return '$_temp0';
  }

  @override
  String get listsToday => 'ഇന്ന് ലിസ്റ്റിങ്';

  @override
  String get listsTomorrow => 'നാളെ ലിസ്റ്റിങ്';

  @override
  String listsInDays(int count) {
    return '$count ദിവസത്തിൽ ലിസ്റ്റിങ്';
  }

  @override
  String get labelGmp => 'GMP';

  @override
  String get labelSubscription => 'സബ്സ്ക്രിപ്ഷൻ';

  @override
  String get labelPriceBand => 'പ്രൈസ് ബാൻഡ്';

  @override
  String get labelIssueSize => 'ഇഷ്യൂ സൈസ്';

  @override
  String get labelLotSize => 'ലോട്ട് സൈസ്';

  @override
  String get labelMinInvestment => 'കുറഞ്ഞ നിക്ഷേപം';

  @override
  String get labelEstListing => 'കണക്കാക്കിയ ലിസ്റ്റിങ്';

  @override
  String get labelListedAt => 'ലിസ്റ്റിങ് വില';

  @override
  String get labelFaceValue => 'ഫേസ് വാല്യൂ';

  @override
  String get labelRegistrar => 'രജിസ്ട്രാർ';

  @override
  String get labelListingAt => 'ലിസ്റ്റിങ്';

  @override
  String get labelFreshIssue => 'ഫ്രഷ് ഇഷ്യൂ';

  @override
  String get labelOfferForSale => 'ഓഫർ ഫോർ സെയിൽ';

  @override
  String get labelIssueType => 'ഇഷ്യൂ തരം';

  @override
  String get labelSector => 'സെക്ടർ';

  @override
  String get labelPromoters => 'പ്രമോട്ടർമാർ';

  @override
  String shareCount(String count) {
    return '$count ഷെയർ';
  }

  @override
  String minLotsNote(int lots, String shares) {
    String _temp0 = intl.Intl.pluralLogic(
      lots,
      locale: localeName,
      other: '$lots ലോട്ട്',
      one: '1 ലോട്ട്',
    );
    return '$_temp0 · $shares ഷെയർ';
  }

  @override
  String get sectionIssueDetails => 'ഇഷ്യൂ വിവരങ്ങൾ';

  @override
  String get sectionTimetable => 'സമയക്രമം';

  @override
  String get sectionGmpHistory => 'GMP ചരിത്രം';

  @override
  String get sectionSubscription => 'സബ്സ്ക്രിപ്ഷൻ';

  @override
  String get sectionFinancials => 'സാമ്പത്തിക വിവരങ്ങൾ';

  @override
  String sectionAbout(String name) {
    return '$name — വിവരങ്ങൾ';
  }

  @override
  String get sectionStrengths => 'ശക്തികൾ';

  @override
  String get sectionRisks => 'റിസ്കുകൾ';

  @override
  String get sectionLeadManagers => 'ലീഡ് മാനേജർമാർ';

  @override
  String get stepOpen => 'തുറക്കൽ';

  @override
  String get stepClose => 'അടയ്ക്കൽ';

  @override
  String get stepAllotment => 'അലോട്ട്മെന്റ്';

  @override
  String get stepRefunds => 'റീഫണ്ട്';

  @override
  String get stepDemat => 'ഡീമാറ്റ് ക്രെഡിറ്റ്';

  @override
  String get stepListing => 'ലിസ്റ്റിങ്';

  @override
  String get datesTba => 'തീയതികൾ ഇതുവരെ പ്രഖ്യാപിച്ചിട്ടില്ല.';

  @override
  String get gmpEmpty => 'GMP ഇതുവരെ രേഖപ്പെടുത്തിയിട്ടില്ല.';

  @override
  String get gmpDisclaimer =>
      'GMP അനൗദ്യോഗികവും സൂചന മാത്രവുമാണ്. ഇത് ലിസ്റ്റിങ് വിലയ്ക്ക് ഉറപ്പ് നൽകുന്നില്ല.';

  @override
  String gmpChartLabel(int count, String first, String last) {
    return 'GMP ചാർട്ട്, $count ദിവസം. ആദ്യം ₹$first, ഏറ്റവും പുതിയത് ₹$last.';
  }

  @override
  String gmpUpdated(String time) {
    return '$time-ന് അപ്ഡേറ്റ് ചെയ്തു';
  }

  @override
  String gmpSinceYesterday(String delta) {
    return 'ഇന്നലെ മുതൽ $delta';
  }

  @override
  String get subscriptionEmpty =>
      'ബിഡ്ഡിങ് തുടങ്ങിയാൽ സബ്സ്ക്രിപ്ഷൻ കണക്കുകൾ കാണാം.';

  @override
  String get catQib => 'QIB';

  @override
  String get catNii => 'NII / HNI';

  @override
  String get catRetail => 'റീട്ടെയിൽ';

  @override
  String get catEmployee => 'ജീവനക്കാർ';

  @override
  String get catTotal => 'ആകെ';

  @override
  String get finRevenue => 'വരുമാനം';

  @override
  String get finProfit => 'ലാഭം';

  @override
  String get finAssets => 'ആസ്തികൾ';

  @override
  String get finNetWorth => 'നെറ്റ് വർത്ത്';

  @override
  String get finEbitda => 'EBITDA';

  @override
  String get finBorrowing => 'കടബാധ്യത';

  @override
  String get finUnit => 'കണക്കുകൾ ₹ കോടിയിൽ';

  @override
  String get actionShare => 'ഷെയർ ചെയ്യുക';

  @override
  String get actionCheckAllotment => 'അലോട്ട്മെന്റ് നോക്കുക';

  @override
  String get actionRegistrar => 'രജിസ്ട്രാർ വെബ്സൈറ്റ്';

  @override
  String get seeAll => 'എല്ലാം കാണുക';

  @override
  String get seeMore => 'കൂടുതൽ കാണുക';

  @override
  String get seeLess => 'കുറച്ച് കാണുക';

  @override
  String get homeOpenNow => 'ഇപ്പോൾ തുറന്നത്';

  @override
  String get homeUpcoming => 'വരാനിരിക്കുന്നത്';

  @override
  String get homeNoneOpen => 'ഇന്ന് തുറന്ന ഇഷ്യൂ ഇല്ല';

  @override
  String get homeNoneUpcoming => 'ഇതുവരെ ഒന്നും പ്രഖ്യാപിച്ചിട്ടില്ല';

  @override
  String homeNext(String name) {
    return 'അടുത്തത്: $name';
  }

  @override
  String get homeTopGmp => 'ടോപ്പ് GMP';

  @override
  String get homeTopSubscribed => 'ഏറ്റവും കൂടുതൽ സബ്സ്ക്രൈബ് ചെയ്തത്';

  @override
  String get homeAllotment => 'വരാനിരിക്കുന്ന അലോട്ട്മെന്റ്';

  @override
  String get allotToday => 'ഇന്ന്';

  @override
  String get allotTomorrow => 'നാളെ';

  @override
  String allotInDays(int count) {
    return '$count ദിവസത്തിൽ';
  }

  @override
  String get homeLiveTitle => 'ലൈവും വരാനിരിക്കുന്നതും';

  @override
  String get homeListedTitle => 'അടുത്തിടെ ലിസ്റ്റ് ചെയ്തവ';

  @override
  String listedOn(String date) {
    return 'ലിസ്റ്റിങ് $date';
  }

  @override
  String get labelIssuePrice => 'ഇഷ്യൂ വില';

  @override
  String get labelListingGain => 'ലിസ്റ്റിങ് നേട്ടം';

  @override
  String get labelListingLoss => 'ലിസ്റ്റിങ് നഷ്ടം';

  @override
  String get ipoNotFound => 'ഈ IPO ഞങ്ങളുടെ പട്ടികയിൽ ഇല്ല.';

  @override
  String get loading => 'ലോഡ് ചെയ്യുന്നു';

  @override
  String get navNews => 'വാർത്തകൾ';

  @override
  String get newsTitle => 'IPO വാർത്തകൾ';

  @override
  String get newsKicker => 'ദിവസം മുഴുവൻ അപ്ഡേറ്റ്';

  @override
  String get newsLede => 'ഇന്ത്യൻ IPO-കളിൽ ഇന്ന് എന്ത് നടക്കുന്നു, ലളിതമായി.';

  @override
  String get newsUnavailable => 'വാർത്തകൾ ഇതുവരെ ഇല്ല. അൽപ്പം കഴിഞ്ഞ് നോക്കുക.';

  @override
  String get newsDisclaimer =>
      'ലേഖനങ്ങൾ IPO Investor റിപ്പോർട്ട് ചെയ്ത വസ്തുതകളും ഞങ്ങളുടെ സ്വന്തം IPO ഡാറ്റയും ഉപയോഗിച്ച് എഴുതിയതാണ്. ഇവിടെയുള്ളതൊന്നും നിക്ഷേപ ഉപദേശമല്ല.';

  @override
  String get newsReadStory => 'കൂടുതൽ വായിക്കുക';

  @override
  String get newsJustNow => 'ഇപ്പോൾ';

  @override
  String newsMinutesAgo(int count) {
    return '$count മിനിറ്റ് മുമ്പ്';
  }

  @override
  String newsHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count മണിക്കൂർ മുമ്പ്',
      one: '1 മണിക്കൂർ മുമ്പ്',
    );
    return '$_temp0';
  }

  @override
  String newsDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ദിവസം മുമ്പ്',
      one: '1 ദിവസം മുമ്പ്',
    );
    return '$_temp0';
  }

  @override
  String get newsInTheNews => 'വാർത്തകളിൽ';

  @override
  String get newsAll => 'എല്ലാം';

  @override
  String get newsCompanies => 'വാർത്തകളിലെ കമ്പനികൾ';

  @override
  String get homeNewsTitle => 'പുതിയ വാർത്തകൾ';

  @override
  String newsOffline(String time) {
    return 'ഓഫ്‌ലൈൻ. $time-ന് സേവ് ചെയ്ത തലക്കെട്ടുകൾ കാണിക്കുന്നു.';
  }

  @override
  String get notifTitle => 'നോട്ടിഫിക്കേഷൻ';

  @override
  String get notifTooltip => 'സെറ്റിങ്സ്';

  @override
  String get notifAlertsTitle => 'IPO അലേർട്ടുകൾ';

  @override
  String get notifOnHere => 'ഈ ഫോണിൽ ഓൺ.';

  @override
  String get notifPitch =>
      'പ്രധാനപ്പെട്ട ദിവസങ്ങളിൽ ആപ്പ് തുറക്കാതെ തന്നെ അലേർട്ട് നേടുക.';

  @override
  String get notifUnavailable =>
      'ഈ ബിൽഡിൽ നോട്ടിഫിക്കേഷൻ ഇതുവരെ സജ്ജമാക്കിയിട്ടില്ല.';

  @override
  String get notifBlocked =>
      'IPO Investor-ന് നോട്ടിഫിക്കേഷൻ തടഞ്ഞിരിക്കുന്നു. ഫോൺ സെറ്റിങ്സിൽ അനുവദിച്ച ശേഷം തിരികെ വരൂ.';

  @override
  String get notifOpenSettings => 'സെറ്റിങ്സ് തുറക്കുക';

  @override
  String get notifAsks => 'ഇത് ഓണാക്കുമ്പോൾ ഫോൺ അനുമതി ചോദിക്കും.';

  @override
  String get notifNewIpo => 'പുതിയ IPO പ്രഖ്യാപിച്ചു';

  @override
  String get notifNewIpoHint => 'വരാനിരിക്കുന്ന ഒരു IPO ആദ്യമായി കാണുമ്പോൾ.';

  @override
  String get notifOpen => 'IPO തുറക്കൽ';

  @override
  String get notifOpenHint => 'ബിഡ്ഡിങ് തുടങ്ങുന്ന ദിവസം.';

  @override
  String get notifClosing => 'ഇന്ന് അടയ്ക്കും';

  @override
  String get notifClosingHint => 'അപേക്ഷിക്കാനുള്ള അവസാന ദിവസം.';

  @override
  String get notifAllotment => 'അലോട്ട്മെന്റ് തീയതി';

  @override
  String get notifAllotmentHint =>
      'അലോട്ട്മെന്റ് അന്തിമമാകുന്ന ദിവസം, പരിശോധിക്കാനുള്ള ലിങ്കോടെ.';

  @override
  String get notifListing => 'ലിസ്റ്റിങ് തീയതി';

  @override
  String get notifListingHint => 'ഷെയറുകൾ ലിസ്റ്റ് ചെയ്യുന്ന പ്രഭാതം.';

  @override
  String get notifResult => 'ലിസ്റ്റിങ് നേട്ടം അല്ലെങ്കിൽ നഷ്ടം';

  @override
  String get notifResultHint =>
      'ഇഷ്യൂ വിലയുമായി താരതമ്യം ചെയ്ത യഥാർത്ഥ ലിസ്റ്റിങ് വില, അറിഞ്ഞാലുടൻ.';

  @override
  String get notifSavedHere => 'ഈ ഫോണിൽ സേവ് ചെയ്തു.';

  @override
  String get notifSaveFailed =>
      'സേവ് ചെയ്യാനായില്ല. കണക്ഷൻ പരിശോധിച്ച് വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get notifDeviceId => 'ഡിവൈസ് ID (സപ്പോർട്ടിന്)';

  @override
  String get notifView => 'കാണുക';

  @override
  String get notifHistoryTitle => 'സമീപകാല അലേർട്ടുകൾ';

  @override
  String get notifHistoryHint => 'ആപ്പിലേക്ക് അയച്ച അവസാന 15 അലേർട്ടുകൾ.';

  @override
  String get notifHistoryEmpty => 'ഇതുവരെ അലേർട്ടുകൾ ഒന്നും അയച്ചിട്ടില്ല.';

  @override
  String get notifHistoryError => 'സമീപകാല അലേർട്ടുകൾ ലോഡ് ചെയ്യാനായില്ല.';

  @override
  String get notifHistoryRetry => 'വീണ്ടും ശ്രമിക്കുക';

  @override
  String get notifHistoryTooltip => 'നോട്ടിഫിക്കേഷൻ';

  @override
  String get notifHistoryPageTitle => 'നോട്ടിഫിക്കേഷൻ';

  @override
  String get settingsTitle => 'സെറ്റിങ്സ്';

  @override
  String get settingsNotifications => 'നോട്ടിഫിക്കേഷൻ';

  @override
  String get settingsAppearance => 'രൂപം';

  @override
  String get settingsTheme => 'തീം';

  @override
  String get settingsThemeSystem => 'സിസ്റ്റം';

  @override
  String get settingsThemeLight => 'ലൈറ്റ്';

  @override
  String get settingsThemeDark => 'ഡാർക്ക്';

  @override
  String get settingsThemeHint =>
      'സിസ്റ്റം എന്നത് ഫോണിന്റെ ലൈറ്റ് അല്ലെങ്കിൽ ഡാർക്ക് മോഡ് പിന്തുടരും.';

  @override
  String get settingsAbout => 'ആപ്പിനെക്കുറിച്ച്';

  @override
  String get settingsVersion => 'ആപ്പ് വേർഷൻ';

  @override
  String get splashTagline =>
      'IPO തീയതികൾ, പ്രൈസ് ബാൻഡ്, സബ്സ്ക്രിപ്ഷൻ ഒരിടത്ത്';

  @override
  String get splashChipDates => 'IPO തീയതികൾ';

  @override
  String get splashChipGmp => 'പ്രൈസ് ബാൻഡ്';

  @override
  String get splashChipSubscription => 'സബ്സ്ക്രിപ്ഷൻ';

  @override
  String get notifToday => 'ഇന്ന്';

  @override
  String get notifYesterday => 'ഇന്നലെ';

  @override
  String get playUpdateReady => 'അപ്ഡേറ്റ് തയ്യാർ';

  @override
  String get playUpdateRestart => 'റീസ്റ്റാർട്ട്';

  @override
  String get newsArticleDisclaimer =>
      'ഈ ലേഖനം വിവരത്തിന് മാത്രമാണ്, നിക്ഷേപ ഉപദേശമല്ല.';

  @override
  String get newsViewIpo => 'IPO വിവരങ്ങൾ കാണുക';

  @override
  String get newsArticleMissing => 'ഈ ലേഖനം ഇപ്പോൾ ലഭ്യമല്ല.';

  @override
  String get sectionApplicationSizes => 'അപേക്ഷയുടെ വലുപ്പം';

  @override
  String get sectionAllotmentChance => 'അലോട്ട്മെന്റ് സാധ്യത';

  @override
  String get sectionDocuments => 'ഓഫർ രേഖകൾ';

  @override
  String get sectionRegistrarContact => 'രജിസ്ട്രാർ വിവരങ്ങൾ';

  @override
  String get rungRetailMin => 'റീട്ടെയിൽ (കുറഞ്ഞത്)';

  @override
  String get rungRetailMax => 'റീട്ടെയിൽ (കൂടിയത്)';

  @override
  String get rungIndividualMin => 'വ്യക്തിഗതം (കുറഞ്ഞത്)';

  @override
  String get rungShniMin => 'sHNI (കുറഞ്ഞത്)';

  @override
  String get rungShniMax => 'sHNI (കൂടിയത്)';

  @override
  String get rungBhniMin => 'bHNI (കുറഞ്ഞത്)';

  @override
  String get ladderLots => 'ലോട്ട്';

  @override
  String get ladderShares => 'ഷെയർ';

  @override
  String get ladderAmount => 'തുക';

  @override
  String get ladderFoot =>
      'പ്രൈസ് ബാൻഡിന്റെ ഉയർന്ന വിലയിൽ. റീട്ടെയിൽ ₹2 ലക്ഷം വരെ, sHNI ₹2–10 ലക്ഷം, bHNI ₹10 ലക്ഷത്തിന് മുകളിൽ.';

  @override
  String get ladderFootSme =>
      'പ്രൈസ് ബാൻഡിന്റെ ഉയർന്ന വിലയിൽ. SME-യിൽ വ്യക്തികൾ കുറഞ്ഞ അപേക്ഷ മാത്രമേ നൽകൂ; അതിലും വലുത് HNI ആണ് (sHNI ₹10 ലക്ഷം വരെ).';

  @override
  String get catShni => 'sNII · ₹2L–₹10L';

  @override
  String get catBhni => 'bNII · ₹10L-ന് മുകളിൽ';

  @override
  String get catEmployeeShort => 'ജീവനക്കാർ';

  @override
  String get catShareholder => 'ഓഹരിയുടമകൾ';

  @override
  String get bookBid => 'ബിഡ്';

  @override
  String get bookApplications => 'അപേക്ഷകൾ';

  @override
  String get bookDemand => 'ഡിമാൻഡ്';

  @override
  String get bookTitle => 'വിഭാഗം തിരിച്ചുള്ള ബിഡ്ഡിങ്';

  @override
  String bookFootNse(String at) {
    return 'NSE-യിലെ ബിഡ്ഡുകൾ, $at വരെ. sNII, bNII എന്നിവ NII-യുടെ ഭാഗമാണ്. ഡിമാൻഡ് പ്രൈസ് ബാൻഡിന്റെ ഉയർന്ന വിലയിൽ.';
  }

  @override
  String bookFootAll(String at) {
    return 'NSE, BSE എന്നിവയിലെ മൊത്തം ബിഡ്ഡുകൾ, $at വരെ. sNII, bNII എന്നിവ NII-യുടെ ഭാഗമാണ്. ഡിമാൻഡ് പ്രൈസ് ബാൻഡിന്റെ ഉയർന്ന വിലയിൽ.';
  }

  @override
  String chanceOneIn(String count) {
    return 'ചുരുങ്ങിയത് $count-ൽ 1';
  }

  @override
  String get chanceAll => 'സാധുവായ എല്ലാ അപേക്ഷയ്ക്കും ഷെയർ കിട്ടണം';

  @override
  String get chanceHigh => 'ഉയർന്നത്';

  @override
  String get chanceGood => 'നല്ലത്';

  @override
  String get chanceLow => 'കുറവ്';

  @override
  String get chanceVeryLow => 'വളരെ കുറവ്';

  @override
  String get chanceRetail => 'റീട്ടെയിൽ';

  @override
  String get chanceShni => 'sHNI';

  @override
  String get docRhp => 'റെഡ് ഹെറിങ് പ്രോസ്പെക്ടസ്';

  @override
  String get docRatios => 'ഇഷ്യൂ വിലയുടെ അടിസ്ഥാനം';

  @override
  String get docAnchor => 'ആങ്കർ അലോക്കേഷൻ';

  @override
  String get docForms => 'അപേക്ഷാ ഫോം';

  @override
  String get labelContact => 'ബന്ധപ്പെടാൻ';

  @override
  String get labelAddress => 'വിലാസം';

  @override
  String get zoneIndividual => 'വ്യക്തിഗതം';

  @override
  String get zoneBhni => 'bHNI';

  @override
  String get demandShareTitle => 'പണം എവിടെയാണ്';

  @override
  String get demandTotal => 'മൊത്തം ഡിമാൻഡ്';

  @override
  String applicationsCount(String count) {
    return '$count അപേക്ഷകൾ';
  }

  @override
  String get chanceNoteAll =>
      'ഓരോ വിഭാഗത്തിന്റെയും സബ്സ്ക്രിപ്ഷനിൽ നിന്ന്, കുറഞ്ഞ അപേക്ഷയ്ക്ക് കണക്കാക്കിയത്. ചിലർ ഒന്നിലധികം ലോട്ടിന് ബിഡ് ചെയ്യുന്നതിനാൽ യഥാർത്ഥ സാധ്യത അൽപ്പം കൂടുതലാണ്.';

  @override
  String lotsExact(String count) {
    return '$count ലോട്ട്';
  }

  @override
  String lotsRange(String from, String to) {
    return '$from–$to ലോട്ട്';
  }

  @override
  String lotsFrom(String count) {
    return '$count+ ലോട്ട്';
  }

  @override
  String get sortPrice => 'വില (കൂടിയത് → കുറഞ്ഞത്)';

  @override
  String get sortOpenDate => 'തുറക്കുന്ന തീയതി (പുതിയത് ആദ്യം)';

  @override
  String get sortCloseDate => 'അടയ്ക്കുന്ന തീയതി (പുതിയത് ആദ്യം)';

  @override
  String get sortAllotmentDate => 'അലോട്ട്മെന്റ് തീയതി (പുതിയത് ആദ്യം)';

  @override
  String get sortListingDate => 'ലിസ്റ്റിങ് തീയതി (പുതിയത് ആദ്യം)';

  @override
  String get applicationsTitle => 'അപേക്ഷകൾ';

  @override
  String applicationsUpTo(String count) {
    return '≤ $count';
  }

  @override
  String get applicationsReported => 'NSE റിപ്പോർട്ട് പ്രകാരം';

  @override
  String applicationsMinimum(String lots) {
    return 'ഏറ്റവും ചെറിയ അപേക്ഷ: $lots';
  }

  @override
  String get applicationsFoot =>
      '≤ എന്നാൽ പരമാവധി: ബിഡ് ചെയ്ത ഷെയറുകളെ ആ വിഭാഗത്തിലെ ഏറ്റവും ചെറിയ അപേക്ഷ കൊണ്ട് ഹരിച്ചത്. കൂടുതൽ ബിഡ് ചെയ്തവർ ഉള്ളപ്പോൾ യഥാർത്ഥ എണ്ണം കുറയും.';

  @override
  String get sectionKeyIndicators => 'പ്രധാന സൂചകങ്ങൾ';

  @override
  String get kpiRoe => 'ROE';

  @override
  String get kpiRoce => 'ROCE';

  @override
  String get kpiRonw => 'RoNW';

  @override
  String get kpiDebtEquity => 'കടം / ഇക്വിറ്റി';

  @override
  String get kpiPatMargin => 'PAT മാർജിൻ';

  @override
  String get kpiEbitdaMargin => 'EBITDA മാർജിൻ';

  @override
  String get kpiPriceToBook => 'പ്രൈസ് ടു ബുക്ക്';

  @override
  String get kpiNegative => 'നെഗറ്റീവ്';

  @override
  String get valuationTitle => 'വാല്യുവേഷൻ';

  @override
  String get valuationPre => 'ഇഷ്യൂവിന് മുമ്പ്';

  @override
  String get valuationPost => 'ഇഷ്യൂവിന് ശേഷം';

  @override
  String get valuationEps => 'EPS';

  @override
  String get valuationPe => 'P/E';

  @override
  String get valuationPromoter => 'പ്രമോട്ടർ ഓഹരി';

  @override
  String get valuationMarketCap => 'മാർക്കറ്റ് ക്യാപ്';

  @override
  String get peersTitle => 'ലിസ്റ്റഡ് എതിരാളികൾ, RHP-യിൽ നിന്ന്';

  @override
  String get peersPe => 'P/E';

  @override
  String get peersRonw => 'RoNW';

  @override
  String get peersEps => 'EPS';

  @override
  String get peersThisIpo => 'ഈ IPO';

  @override
  String get peersNoPe => 'RHP-യിൽ ഇഷ്യൂവറുടെ P/E ഇല്ല';

  @override
  String get kpiFoot =>
      'കമ്പനി അതിന്റെ ഓഫർ ഡോക്യുമെന്റിൽ പറഞ്ഞതുപോലെ. ഇവ ഇഷ്യൂവറുടെ സ്വന്തം കണക്കുകളാണ്, ഞങ്ങളുടെ റേറ്റിങ് അല്ല.';

  @override
  String get settingsHelpTitle => 'സഹായവും അഭിപ്രായവും';

  @override
  String get settingsRateApp => 'ആപ്പിന് റേറ്റ് ചെയ്യുക';

  @override
  String get settingsRateAppSubtitle =>
      'Google Play-യിലെ റിവ്യൂ മറ്റുള്ളവർക്ക് ഞങ്ങളെ കണ്ടെത്താൻ സഹായിക്കും';

  @override
  String get settingsShareApp => 'ആപ്പ് ഷെയർ ചെയ്യുക';

  @override
  String get settingsShareAppSubtitle =>
      'IPO Investor ഒരു സുഹൃത്തിന് അയയ്ക്കുക';

  @override
  String settingsShareMessage(String url) {
    return 'IPO സബ്സ്ക്രിപ്ഷൻ, അലോട്ട്മെന്റ് സാധ്യത, ലിസ്റ്റിങ് തീയതികൾ ഒരു ആപ്പിൽ: $url';
  }

  @override
  String get settingsFaq => 'പതിവ് ചോദ്യങ്ങൾ (FAQ)';

  @override
  String get settingsFaqSubtitle =>
      'സബ്സ്ക്രിപ്ഷൻ, അലോട്ട്മെന്റ് തുടങ്ങിയവ, ലളിതമായി';

  @override
  String get settingsSupport => 'സഹായവും സപ്പോർട്ടും';

  @override
  String get settingsSupportSubtitle => 'തെറ്റായ കണക്കോ പ്രശ്നമോ അറിയിക്കുക';

  @override
  String get liveTitle => 'ലൈവ് കാണുക';

  @override
  String get livePhaseOpen => 'ലൈവ്';

  @override
  String get livePhasePreOpen => 'പ്രീ-ഓപ്പൺ';

  @override
  String get livePhaseBefore => 'രാവിലെ 9:15-ന് തുറക്കും';

  @override
  String get livePhaseClosed => 'വിപണി അടച്ചു';

  @override
  String get livePhaseWeekend => 'വാരാന്ത്യത്തിൽ അടച്ചിരിക്കും';

  @override
  String liveUpdated(String time) {
    return '$time വരെ';
  }

  @override
  String liveStale(String time) {
    return 'ഞങ്ങളുടെ പക്കലുള്ള അവസാന വില, $time-ലെ';
  }

  @override
  String get liveOpen => 'ഓപ്പൺ';

  @override
  String get liveHigh => 'ദിവസത്തെ ഹൈ';

  @override
  String get liveLow => 'ദിവസത്തെ ലോ';

  @override
  String get livePrevClose => 'മുൻ ക്ലോസ്';

  @override
  String get liveVolume => 'വോളിയം';

  @override
  String get liveListingHigh => 'ലിസ്റ്റിങ്ങിന് ശേഷമുള്ള ഹൈ';

  @override
  String get liveListingLow => 'ലിസ്റ്റിങ്ങിന് ശേഷമുള്ള ലോ';

  @override
  String liveVsIssue(String change, String price) {
    return 'ഇഷ്യൂ വില $price-നെതിരെ $change';
  }

  @override
  String get liveRange5m => '5 മിനിറ്റ്';

  @override
  String get liveRange15m => '15 മിനിറ്റ്';

  @override
  String get liveRangeDaily => 'ദിവസേന';

  @override
  String get liveNoChart => 'ഷെയറിൽ ട്രേഡിങ് നടന്നാലുടൻ ചാർട്ട് വരും.';

  @override
  String get liveUnavailable => 'ലൈവ് വില ഇപ്പോൾ ലഭ്യമല്ല.';

  @override
  String get liveFoot =>
      'NSE-യിലെ അവസാന ട്രേഡ് വില. വിപണി തുറന്നിരിക്കുമ്പോൾ ഓരോ 30 സെക്കൻഡിലും പുതുക്കും.';

  @override
  String get settingsLanguage => 'ഭാഷ';

  @override
  String get settingsLanguageSystem => 'ഫോണിന്റെ ഭാഷ';

  @override
  String get updateYourVersion => 'നിങ്ങളുടെ വേർഷൻ';

  @override
  String get updateNewVersion => 'പുതിയ വേർഷൻ';

  @override
  String get updatePointQuick => 'ഒരു മിനിറ്റിൽ താഴെ മതി';

  @override
  String get updatePointSafe =>
      'നിങ്ങളുടെ അലേർട്ടുകളും സെറ്റിങ്സും അതേപടി തുടരും';

  @override
  String get updatePointFree => 'Google Play-യിൽ സൗജന്യം';

  @override
  String get playUpdateReadyMessage =>
      'ഇൻസ്റ്റാൾ പൂർത്തിയാക്കാൻ റീസ്റ്റാർട്ട് ചെയ്യുക.';

  @override
  String get adLabel => 'പരസ്യം';

  @override
  String get adChoices => 'പരസ്യ ഓപ്ഷനുകൾ';

  @override
  String get adTesterOn => 'ഈ ഫോണിൽ ടെസ്റ്റ് പരസ്യങ്ങൾ ഓണാണ്';

  @override
  String get adTesterOff => 'ഈ ഫോണിൽ ടെസ്റ്റ് പരസ്യങ്ങൾ ഓഫാണ്';
}
