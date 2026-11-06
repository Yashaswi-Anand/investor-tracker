import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:investor/core/constants/storage_keys.dart';
import 'package:investor/core/result/result.dart';
import 'package:investor/core/utils/app_version.dart';
import 'package:investor/features/app_config/domain/entities/app_config.dart';
import 'package:investor/features/home/presentation/pages/home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/test_app.dart';

void main() {
  testWidgets('maintenance replaces the app, with the server wording', (
    tester,
  ) async {
    await pumpInvestorApp(
      tester,
      config: const AppConfig(
        maintenance: MaintenanceInfo(
          enabled: true,
          message: 'Upgrading the database until 6 pm.',
        ),
      ),
    );
    expect(find.text('Back shortly'), findsOneWidget);
    expect(find.text('Upgrading the database until 6 pm.'), findsOneWidget);
    expect(find.byType(HomePage), findsNothing);
  });

  testWidgets('maintenance lifts when a refresh brings a new config', (
    tester,
  ) async {
    final repository = await pumpInvestorApp(
      tester,
      config: const AppConfig(maintenance: MaintenanceInfo(enabled: true)),
    );
    repository.refreshResult = const Ok(AppConfig());
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('a version below the minimum must update', (tester) async {
    await pumpInvestorApp(
      tester,
      config: AppConfig(
        update: UpdatePolicy(minVersion: AppVersion.tryParse('1.2.0')),
      ),
    );
    expect(find.text('Update required'), findsOneWidget);
    expect(find.text('Update now'), findsOneWidget);
    expect(find.byType(HomePage), findsNothing);
  });

  testWidgets('a newer version is offered once, then remembered', (
    tester,
  ) async {
    await pumpInvestorApp(
      tester,
      config: AppConfig(
        update: UpdatePolicy(latestVersion: AppVersion.tryParse('1.1.0')),
      ),
    );
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.text('Update available'), findsOneWidget);

    await tester.tap(find.text('Later'));
    await tester.pumpAndSettle();
    expect(find.text('Update available'), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(StorageKeys.softUpdateDismissedFor), '1.1.0');
  });

  testWidgets('an announcement shows once and is remembered', (tester) async {
    await pumpInvestorApp(
      tester,
      config: const AppConfig(
        announcement: Announcement(
          id: 'holiday-1',
          title: 'Market holiday',
          message: 'Exchanges are closed today.',
        ),
      ),
    );
    expect(find.text('Market holiday'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Market holiday'), findsNothing);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList(StorageKeys.dismissedAnnouncements), [
      'holiday-1',
    ]);
  });

  testWidgets('an announcement already dismissed stays hidden', (tester) async {
    await pumpInvestorApp(
      tester,
      prefs: {
        StorageKeys.dismissedAnnouncements: ['holiday-1'],
      },
      config: const AppConfig(
        announcement: Announcement(
          id: 'holiday-1',
          title: 'Market holiday',
          message: 'x',
        ),
      ),
    );
    expect(find.text('Market holiday'), findsNothing);
    expect(find.byType(Dialog), findsNothing);
  });
}
