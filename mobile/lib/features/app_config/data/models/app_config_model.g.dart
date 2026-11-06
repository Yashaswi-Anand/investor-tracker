// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_config_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ThemeModel _$ThemeModelFromJson(Map<String, dynamic> json) => _ThemeModel(
  primary: json['primary'] as String?,
  secondary: json['secondary'] as String?,
  fontFamily: json['font_family'] as String?,
  mode: json['mode'] as String?,
);

Map<String, dynamic> _$ThemeModelToJson(_ThemeModel instance) =>
    <String, dynamic>{
      'primary': instance.primary,
      'secondary': instance.secondary,
      'font_family': instance.fontFamily,
      'mode': instance.mode,
    };

_ScheduledThemeModel _$ScheduledThemeModelFromJson(Map<String, dynamic> json) =>
    _ScheduledThemeModel(
      id: json['id'] as String,
      primary: json['primary'] as String?,
      secondary: json['secondary'] as String?,
      fontFamily: json['font_family'] as String?,
      mode: json['mode'] as String?,
      start: json['start'] == null
          ? null
          : DateTime.parse(json['start'] as String),
      end: json['end'] == null ? null : DateTime.parse(json['end'] as String),
      launcherIcon: json['launcher_icon'] as String?,
    );

Map<String, dynamic> _$ScheduledThemeModelToJson(
  _ScheduledThemeModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'primary': instance.primary,
  'secondary': instance.secondary,
  'font_family': instance.fontFamily,
  'mode': instance.mode,
  'start': instance.start?.toIso8601String(),
  'end': instance.end?.toIso8601String(),
  'launcher_icon': instance.launcherIcon,
};

_BannerModel _$BannerModelFromJson(Map<String, dynamic> json) => _BannerModel(
  id: json['id'] as String,
  image: json['image'] as String,
  title: json['title'] as String,
  subtitle: json['subtitle'] as String?,
  deepLink: json['deep_link'] as String?,
  priority: json['priority'] == null ? 100 : readPriority(json['priority']),
  start: json['start'] == null ? null : DateTime.parse(json['start'] as String),
  end: json['end'] == null ? null : DateTime.parse(json['end'] as String),
);

Map<String, dynamic> _$BannerModelToJson(_BannerModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'image': instance.image,
      'title': instance.title,
      'subtitle': instance.subtitle,
      'deep_link': instance.deepLink,
      'priority': instance.priority,
      'start': instance.start?.toIso8601String(),
      'end': instance.end?.toIso8601String(),
    };

_AnnouncementModel _$AnnouncementModelFromJson(Map<String, dynamic> json) =>
    _AnnouncementModel(
      id: json['id'] as String,
      title: json['title'] as String,
      message: json['message'] as String,
      ctaLabel: json['cta_label'] as String?,
      deepLink: json['deep_link'] as String?,
      start: json['start'] == null
          ? null
          : DateTime.parse(json['start'] as String),
      end: json['end'] == null ? null : DateTime.parse(json['end'] as String),
      once: json['once'] as bool? ?? true,
    );

Map<String, dynamic> _$AnnouncementModelToJson(_AnnouncementModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'message': instance.message,
      'cta_label': instance.ctaLabel,
      'deep_link': instance.deepLink,
      'start': instance.start?.toIso8601String(),
      'end': instance.end?.toIso8601String(),
      'once': instance.once,
    };

_OnboardingSlideModel _$OnboardingSlideModelFromJson(
  Map<String, dynamic> json,
) => _OnboardingSlideModel(
  title: json['title'] as String,
  body: json['body'] as String,
  image: json['image'] as String?,
);

Map<String, dynamic> _$OnboardingSlideModelToJson(
  _OnboardingSlideModel instance,
) => <String, dynamic>{
  'title': instance.title,
  'body': instance.body,
  'image': instance.image,
};

_HomeSectionModel _$HomeSectionModelFromJson(Map<String, dynamic> json) =>
    _HomeSectionModel(
      id: json['id'] as String,
      visible: json['visible'] as bool? ?? true,
      flag: json['flag'] as String?,
    );

Map<String, dynamic> _$HomeSectionModelToJson(_HomeSectionModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'visible': instance.visible,
      'flag': instance.flag,
    };

_StoreUrlsModel _$StoreUrlsModelFromJson(Map<String, dynamic> json) =>
    _StoreUrlsModel(
      android: json['android'] as String?,
      ios: json['ios'] as String?,
    );

Map<String, dynamic> _$StoreUrlsModelToJson(_StoreUrlsModel instance) =>
    <String, dynamic>{'android': instance.android, 'ios': instance.ios};

_MaintenanceModel _$MaintenanceModelFromJson(Map<String, dynamic> json) =>
    _MaintenanceModel(
      enabled: json['enabled'] as bool? ?? false,
      title: json['title'] as String?,
      message: json['message'] as String?,
    );

Map<String, dynamic> _$MaintenanceModelToJson(_MaintenanceModel instance) =>
    <String, dynamic>{
      'enabled': instance.enabled,
      'title': instance.title,
      'message': instance.message,
    };

_AppConfigModel _$AppConfigModelFromJson(
  Map<String, dynamic> json,
) => _AppConfigModel(
  schemaVersion: (json['schema_version'] as num).toInt(),
  appLogo: json['app_logo'] as String?,
  splashImage: json['splash_image'] as String?,
  theme: json['theme'] == null
      ? const ThemeModel()
      : ThemeModel.fromJson(json['theme'] as Map<String, dynamic>),
  festivalThemes:
      (json['festival_themes'] as List<dynamic>?)
          ?.map((e) => ScheduledThemeModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ScheduledThemeModel>[],
  launcherIcon: json['launcher_icon'] as String?,
  banners:
      (json['banners'] as List<dynamic>?)
          ?.map((e) => BannerModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <BannerModel>[],
  featureFlags:
      (json['feature_flags'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as bool),
      ) ??
      const <String, bool>{},
  minAppVersion: json['min_app_version'] as String?,
  latestAppVersion: json['latest_app_version'] as String?,
  storeUrls: json['store_urls'] == null
      ? const StoreUrlsModel()
      : StoreUrlsModel.fromJson(json['store_urls'] as Map<String, dynamic>),
  maintenance: json['maintenance'] == null
      ? const MaintenanceModel()
      : MaintenanceModel.fromJson(json['maintenance'] as Map<String, dynamic>),
  announcement: json['announcement'] == null
      ? null
      : AnnouncementModel.fromJson(
          json['announcement'] as Map<String, dynamic>,
        ),
  texts:
      (json['texts'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, Map<String, String>.from(e as Map)),
      ) ??
      const <String, Map<String, String>>{},
  onboarding:
      (json['onboarding'] as List<dynamic>?)
          ?.map((e) => OnboardingSlideModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <OnboardingSlideModel>[],
  homeSections:
      (json['home_sections'] as List<dynamic>?)
          ?.map((e) => HomeSectionModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <HomeSectionModel>[],
);

Map<String, dynamic> _$AppConfigModelToJson(
  _AppConfigModel instance,
) => <String, dynamic>{
  'schema_version': instance.schemaVersion,
  'app_logo': instance.appLogo,
  'splash_image': instance.splashImage,
  'theme': instance.theme.toJson(),
  'festival_themes': instance.festivalThemes.map((e) => e.toJson()).toList(),
  'launcher_icon': instance.launcherIcon,
  'banners': instance.banners.map((e) => e.toJson()).toList(),
  'feature_flags': instance.featureFlags,
  'min_app_version': instance.minAppVersion,
  'latest_app_version': instance.latestAppVersion,
  'store_urls': instance.storeUrls.toJson(),
  'maintenance': instance.maintenance.toJson(),
  'announcement': instance.announcement?.toJson(),
  'texts': instance.texts,
  'onboarding': instance.onboarding.map((e) => e.toJson()).toList(),
  'home_sections': instance.homeSections.map((e) => e.toJson()).toList(),
};
