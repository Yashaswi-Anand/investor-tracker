// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'Investor';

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
      'हम Investor को अपडेट कर रहे हैं। कुछ मिनट बाद फिर देखें।';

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
  String get quickLinkIposHint => 'GMP, सब्सक्रिप्शन और तारीखें';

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
  String get onboardingTitle2 => 'GMP और सब्सक्रिप्शन';

  @override
  String get onboardingBody2 =>
      'ग्रे मार्केट प्रीमियम और लाइव सब्सक्रिप्शन, दिन भर अपडेट।';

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
  String get logoLabel => 'Investor लोगो';
}
