import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/app_version.dart';
import '../../../../core/utils/hex_color.dart';
import '../../../../core/utils/url_utils.dart';
import '../../domain/entities/app_config.dart';
import 'app_config_model.dart';

/// Model → entity, with the validation that needs domain knowledge.
///
/// This is where a config that parsed is checked for making sense: colours
/// that are colours, image URLs that are web URLs, launcher icons this build
/// actually ships. What fails is dropped or defaulted, never passed on.
extension AppConfigModelMapper on AppConfigModel {
  AppConfig toEntity({required ConfigOrigin origin, DateTime? fetchedAt}) {
    final seen = <String>{};
    return AppConfig(
      schemaVersion: schemaVersion,
      logoUrl: isWebUrl(appLogo) ? appLogo : null,
      splashImageUrl: isWebUrl(splashImage) ? splashImage : null,
      theme: theme.toSpec(),
      scheduledThemes: [for (final theme in festivalThemes) theme.toEntity()],
      launcherIcon:
          _launcherIcon(launcherIcon) ?? AppConstants.defaultLauncherIcon,
      banners: [
        for (final banner in banners)
          // The first of any duplicate id wins, so a copy-pasted banner
          // cannot appear twice.
          if (isWebUrl(banner.image) && seen.add(banner.id)) banner.toEntity(),
      ],
      featureFlags: Map.unmodifiable(featureFlags),
      update: UpdatePolicy(
        minVersion: AppVersion.tryParse(minAppVersion),
        latestVersion: AppVersion.tryParse(latestAppVersion),
        androidStoreUrl: isWebUrl(storeUrls.android) ? storeUrls.android : null,
        iosStoreUrl: isWebUrl(storeUrls.ios) ? storeUrls.ios : null,
      ),
      maintenance: MaintenanceInfo(
        // Either switch turns it on: the documented feature flag, or the
        // object that also carries the wording.
        enabled: maintenance.enabled || (featureFlags['maintenance'] ?? false),
        title: maintenance.title,
        message: maintenance.message,
      ),
      announcement: announcement?.toEntity(),
      texts: texts,
      onboarding: [
        for (final slide in onboarding)
          OnboardingSlide(
            title: slide.title,
            body: slide.body,
            imageUrl: isWebUrl(slide.image) ? slide.image : null,
          ),
      ],
      homeSections: [
        for (final section in homeSections)
          HomeSection(
            id: section.id,
            visible: section.visible,
            flag: section.flag,
          ),
      ],
      origin: origin,
      fetchedAt: fetchedAt,
    );
  }
}

extension on ThemeModel {
  ThemeSpec toSpec() => ThemeSpec(
    primaryArgb: parseHexArgb(primary),
    secondaryArgb: parseHexArgb(secondary),
    fontFamily: fontFamily,
    preference: _preference(mode),
  );
}

extension on ScheduledThemeModel {
  ScheduledTheme toEntity() => ScheduledTheme(
    id: id,
    spec: ThemeSpec(
      primaryArgb: parseHexArgb(primary),
      secondaryArgb: parseHexArgb(secondary),
      fontFamily: fontFamily,
      preference: _preference(mode),
    ),
    start: start,
    end: end,
    launcherIcon: _launcherIcon(launcherIcon),
  );
}

extension on BannerModel {
  AppBanner toEntity() => AppBanner(
    id: id,
    imageUrl: image,
    title: title,
    subtitle: subtitle,
    deepLink: deepLink,
    priority: priority,
    start: start,
    end: end,
  );
}

extension on AnnouncementModel {
  Announcement toEntity() => Announcement(
    id: id,
    title: title,
    message: message,
    ctaLabel: ctaLabel,
    deepLink: deepLink,
    start: start,
    end: end,
    once: once,
  );
}

ThemePreference? _preference(String? mode) =>
    ThemePreference.values.asNameMap()[mode?.toLowerCase()];

/// Only icons compiled into this build can be switched to.
String? _launcherIcon(String? name) =>
    AppConstants.bundledLauncherIcons.contains(name) ? name : null;
