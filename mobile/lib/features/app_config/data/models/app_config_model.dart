import 'package:freezed_annotation/freezed_annotation.dart';

import 'config_json_readers.dart';

part 'app_config_model.freezed.dart';
part 'app_config_model.g.dart';

/// The base theme, as written in the config.
@freezed
abstract class ThemeModel with _$ThemeModel {
  const factory ThemeModel({
    String? primary,
    String? secondary,
    String? fontFamily,

    /// "light", "dark" or "system".
    String? mode,
  }) = _ThemeModel;

  factory ThemeModel.fromJson(Map<String, dynamic> json) =>
      _$ThemeModelFromJson(json);
}

/// A dated theme: Diwali, Eid, Christmas, a sale.
@freezed
abstract class ScheduledThemeModel with _$ScheduledThemeModel {
  const factory ScheduledThemeModel({
    required String id,
    String? primary,
    String? secondary,
    String? fontFamily,
    String? mode,
    DateTime? start,
    DateTime? end,
    String? launcherIcon,
  }) = _ScheduledThemeModel;

  factory ScheduledThemeModel.fromJson(Map<String, dynamic> json) =>
      _$ScheduledThemeModelFromJson(json);
}

/// A home banner. `start` and `end` are ISO-8601; an unparseable one drops
/// the banner rather than silently making it permanent.
@freezed
abstract class BannerModel with _$BannerModel {
  const factory BannerModel({
    required String id,
    required String image,
    required String title,
    String? subtitle,
    String? deepLink,
    @JsonKey(fromJson: readPriority) @Default(100) int priority,
    DateTime? start,
    DateTime? end,
  }) = _BannerModel;

  factory BannerModel.fromJson(Map<String, dynamic> json) =>
      _$BannerModelFromJson(json);
}

@freezed
abstract class AnnouncementModel with _$AnnouncementModel {
  const factory AnnouncementModel({
    required String id,
    required String title,
    required String message,
    String? ctaLabel,
    String? deepLink,
    DateTime? start,
    DateTime? end,
    @Default(true) bool once,
  }) = _AnnouncementModel;

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) =>
      _$AnnouncementModelFromJson(json);
}

@freezed
abstract class OnboardingSlideModel with _$OnboardingSlideModel {
  const factory OnboardingSlideModel({
    required String title,
    required String body,
    String? image,
  }) = _OnboardingSlideModel;

  factory OnboardingSlideModel.fromJson(Map<String, dynamic> json) =>
      _$OnboardingSlideModelFromJson(json);
}

@freezed
abstract class HomeSectionModel with _$HomeSectionModel {
  const factory HomeSectionModel({
    required String id,
    @Default(true) bool visible,
    String? flag,
  }) = _HomeSectionModel;

  factory HomeSectionModel.fromJson(Map<String, dynamic> json) =>
      _$HomeSectionModelFromJson(json);
}

@freezed
abstract class StoreUrlsModel with _$StoreUrlsModel {
  const factory StoreUrlsModel({String? android, String? ios}) =
      _StoreUrlsModel;

  factory StoreUrlsModel.fromJson(Map<String, dynamic> json) =>
      _$StoreUrlsModelFromJson(json);
}

@freezed
abstract class MaintenanceModel with _$MaintenanceModel {
  const factory MaintenanceModel({
    @Default(false) bool enabled,
    String? title,
    String? message,
  }) = _MaintenanceModel;

  factory MaintenanceModel.fromJson(Map<String, dynamic> json) =>
      _$MaintenanceModelFromJson(json);
}

/// The whole config document.
///
/// Built with [AppConfigModel.parse], not the generated `fromJson`: that one
/// throws on the first malformed field, and a config is edited by hand.
@freezed
abstract class AppConfigModel with _$AppConfigModel {
  const factory AppConfigModel({
    required int schemaVersion,
    String? appLogo,
    String? splashImage,
    @Default(ThemeModel()) ThemeModel theme,
    @Default(<ScheduledThemeModel>[]) List<ScheduledThemeModel> festivalThemes,
    String? launcherIcon,
    @Default(<BannerModel>[]) List<BannerModel> banners,
    @Default(<String, bool>{}) Map<String, bool> featureFlags,
    String? minAppVersion,
    String? latestAppVersion,
    @Default(StoreUrlsModel()) StoreUrlsModel storeUrls,
    @Default(MaintenanceModel()) MaintenanceModel maintenance,
    AnnouncementModel? announcement,
    @Default(<String, Map<String, String>>{})
    Map<String, Map<String, String>> texts,
    @Default(<OnboardingSlideModel>[]) List<OnboardingSlideModel> onboarding,
    @Default(<HomeSectionModel>[]) List<HomeSectionModel> homeSections,
  }) = _AppConfigModel;

  factory AppConfigModel.fromJson(Map<String, dynamic> json) =>
      _$AppConfigModelFromJson(json);

  /// Reads a config document, keeping every part that is well formed.
  ///
  /// `schema_version` is the one required field: it is what distinguishes a
  /// config from some other JSON object a misconfigured server returned, and
  /// accepting that would replace a good cached config with an empty one.
  static AppConfigModel parse(Map<String, dynamic> json) {
    final schema = json['schema_version'];
    if (schema is! num) {
      throw const FormatException('Not an app config: no schema_version.');
    }
    return AppConfigModel(
      schemaVersion: schema.toInt(),
      appLogo: readString(json['app_logo']),
      splashImage: readString(json['splash_image']),
      theme:
          readObject(json['theme'], ThemeModel.fromJson) ?? const ThemeModel(),
      festivalThemes: readList(
        json['festival_themes'],
        ScheduledThemeModel.fromJson,
      ),
      launcherIcon: readString(json['launcher_icon']),
      banners: readList(json['banners'], BannerModel.fromJson),
      featureFlags: readBoolMap(json['feature_flags']),
      minAppVersion: readString(json['min_app_version']),
      latestAppVersion: readString(json['latest_app_version']),
      storeUrls:
          readObject(json['store_urls'], StoreUrlsModel.fromJson) ??
          const StoreUrlsModel(),
      maintenance:
          readObject(json['maintenance'], MaintenanceModel.fromJson) ??
          const MaintenanceModel(),
      announcement: readObject(
        json['announcement'],
        AnnouncementModel.fromJson,
      ),
      texts: readTexts(json['texts']),
      onboarding: readList(json['onboarding'], OnboardingSlideModel.fromJson),
      homeSections: readList(json['home_sections'], HomeSectionModel.fromJson),
    );
  }
}
