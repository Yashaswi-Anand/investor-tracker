import '../entities/app_config.dart';

/// The home sections to draw, in the config's order.
///
/// A section shows only if it is visible, its flag (when it names one) is
/// on, and this build knows how to draw it. That last rule is what lets the
/// server list a section ahead of the release that adds it.
final class GetHomeSections {
  const GetHomeSections();

  List<String> call(AppConfig config, {required Set<String> drawable}) => [
    for (final section in config.homeSections)
      if (section.visible &&
          drawable.contains(section.id) &&
          (section.flag == null || config.flag(section.flag!)))
        section.id,
  ];
}
