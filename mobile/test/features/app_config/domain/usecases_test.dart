import 'package:flutter_test/flutter_test.dart';
import 'package:investor/core/utils/app_version.dart';
import 'package:investor/features/app_config/domain/entities/app_config.dart';
import 'package:investor/features/app_config/domain/entities/app_status.dart';
import 'package:investor/features/app_config/domain/usecases/check_app_status.dart';
import 'package:investor/features/app_config/domain/usecases/get_active_announcement.dart';
import 'package:investor/features/app_config/domain/usecases/get_active_banners.dart';
import 'package:investor/features/app_config/domain/usecases/get_home_sections.dart';
import 'package:investor/features/app_config/domain/usecases/resolve_active_theme.dart';

AppVersion v(String raw) => AppVersion.tryParse(raw)!;

void main() {
  final now = DateTime.utc(2026, 11, 8, 6);
  final yesterday = now.subtract(const Duration(days: 1));
  final tomorrow = now.add(const Duration(days: 1));

  group('GetActiveBanners', () {
    AppBanner banner(
      String id, {
      int priority = 100,
      DateTime? start,
      DateTime? end,
    }) => AppBanner(
      id: id,
      imageUrl: 'https://x.com/$id.png',
      title: id,
      priority: priority,
      start: start,
      end: end,
    );

    test('keeps banners in their window, by priority then id', () {
      final config = AppConfig(
        banners: [
          banner('c', priority: 2),
          banner('expired', end: yesterday),
          banner('b', priority: 1),
          banner('future', start: tomorrow),
          banner('a', priority: 2),
        ],
      );
      expect(const GetActiveBanners()(config, now).map((b) => b.id), [
        'b',
        'a',
        'c',
      ]);
    });
  });

  group('ResolveActiveTheme', () {
    const base = ThemeSpec(
      primaryArgb: 0xFF0F5D7A,
      fontFamily: 'Plus Jakarta Sans',
    );

    test('uses the base theme outside every festival', () {
      final config = AppConfig(
        theme: base,
        scheduledThemes: [
          ScheduledTheme(
            id: 'later',
            spec: const ThemeSpec(primaryArgb: 1),
            start: tomorrow,
          ),
        ],
      );
      final active = const ResolveActiveTheme()(config, now);
      expect(active.spec, base);
      expect(active.festivalId, isNull);
      expect(active.launcherIcon, 'default');
    });

    test('lays the festival over the base and switches the icon', () {
      final config = AppConfig(
        theme: base,
        scheduledThemes: [
          ScheduledTheme(
            id: 'diwali',
            spec: const ThemeSpec(primaryArgb: 0xFF9A3412),
            start: yesterday,
            end: tomorrow,
            launcherIcon: 'diwali',
          ),
        ],
      );
      final active = const ResolveActiveTheme()(config, now);
      expect(active.festivalId, 'diwali');
      expect(active.spec.primaryArgb, 0xFF9A3412);
      expect(active.spec.fontFamily, 'Plus Jakarta Sans');
      expect(active.launcherIcon, 'diwali');
    });

    test('the first listed wins when windows overlap', () {
      const config = AppConfig(
        scheduledThemes: [
          ScheduledTheme(id: 'first', spec: ThemeSpec(primaryArgb: 1)),
          ScheduledTheme(id: 'second', spec: ThemeSpec(primaryArgb: 2)),
        ],
      );
      expect(const ResolveActiveTheme()(config, now).festivalId, 'first');
    });
  });

  group('CheckAppStatus', () {
    AppConfig config({String? min, String? latest, bool maintenance = false}) =>
        AppConfig(
          update: UpdatePolicy(
            minVersion: AppVersion.tryParse(min),
            latestVersion: AppVersion.tryParse(latest),
          ),
          maintenance: MaintenanceInfo(enabled: maintenance),
        );

    test('maintenance outranks a forced update', () {
      expect(
        const CheckAppStatus()(
          config(min: '9.0.0', maintenance: true),
          current: v('1.0.0'),
        ),
        isA<AppStatusMaintenance>(),
      );
    });

    test('below the minimum is forced to update', () {
      expect(
        const CheckAppStatus()(config(min: '1.10.0'), current: v('1.9.3')),
        isA<AppStatusForceUpdate>(),
      );
    });

    test('below the latest is offered an update', () {
      final status = const CheckAppStatus()(
        config(min: '1.0.0', latest: '1.2.0'),
        current: v('1.1.0'),
      );
      expect(status, isA<AppStatusSoftUpdate>());
      expect((status as AppStatusSoftUpdate).latest, v('1.2.0'));
    });

    test('up to date, or unknown versions, are never blocked', () {
      expect(
        const CheckAppStatus()(
          config(min: '1.0.0', latest: '1.0.0'),
          current: v('1.0.0'),
        ),
        isA<AppStatusOk>(),
      );
      expect(
        const CheckAppStatus()(config(min: '2.0.0'), current: null),
        isA<AppStatusOk>(),
      );
    });
  });

  group('GetActiveAnnouncement', () {
    final announcement = Announcement(
      id: 'a1',
      title: 'Holiday',
      message: 'Markets closed',
      start: yesterday,
      end: tomorrow,
    );

    test('shows an active one not yet dismissed', () {
      expect(
        const GetActiveAnnouncement()(
          AppConfig(announcement: announcement),
          now,
          dismissed: const {},
        ),
        announcement,
      );
    });

    test('hides a once-only one already dismissed', () {
      expect(
        const GetActiveAnnouncement()(
          AppConfig(announcement: announcement),
          now,
          dismissed: const {'a1'},
        ),
        isNull,
      );
    });

    test('hides one outside its window', () {
      expect(
        const GetActiveAnnouncement()(
          AppConfig(announcement: announcement),
          tomorrow.add(const Duration(minutes: 1)),
          dismissed: const {},
        ),
        isNull,
      );
    });
  });

  group('GetHomeSections', () {
    test('keeps order and drops hidden, flagged-off and unknown sections', () {
      const config = AppConfig(
        featureFlags: {'show_offers': false},
        homeSections: [
          HomeSection(id: 'quick_links'),
          HomeSection(id: 'offers', flag: 'show_offers'),
          HomeSection(id: 'future_widget'),
          HomeSection(id: 'hidden', visible: false),
          HomeSection(id: 'banners'),
        ],
      );
      expect(
        const GetHomeSections()(
          config,
          drawable: {'banners', 'quick_links', 'offers', 'hidden'},
        ),
        ['quick_links', 'banners'],
      );
    });
  });
}
