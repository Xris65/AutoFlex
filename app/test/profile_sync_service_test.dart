import 'package:auto_flex/models/colleague.dart';
import 'package:auto_flex/services/profile_sync_service.dart';
import 'package:auto_flex/storage_service.dart';
import 'package:auto_flex/token_crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ProfileSyncService full round-trip & security', () {
    setUp(() {
      SharedPreferences.setMockInitialValues(<String, Object>{});
    });

    test(
        'exportProfileCode (.autoflex mode) omits auth token and importBundle preserves existing refresh token',
        () async {
      final StorageService source = StorageService();
      await source.saveRefreshToken('source-secret-token-should-not-export');
      await source.saveSiteId('s1');
      await source.saveFloorId('f2');
      await source.saveWorkspaceId('w3');
      await source.saveWorkspaceName('Bureau Nord');
      await source.saveAutomationRules(<AutomationRule>[
        const AutomationRule(
          id: 'w3',
          siteId: 's1',
          floorId: 'f2',
          workspaceId: 'w3',
          workspaceName: 'Bureau Nord',
          days: <int>[2, 4],
        ),
      ]);
      await source.saveFavoriteColleagues(<Colleague>[
        const Colleague(
          id: 'col-1',
          name: 'Jean Test',
          email: 'jean@example.com',
          isFavorite: true,
        ),
      ]);
      await source.saveVacations(<Map<String, String>>[
        <String, String>{'start': '2026-08-01', 'end': '2026-08-15'},
      ]);
      await source.saveRequestedDates(<String>['2026-09-01']);
      await source.saveRequestedWorkspacesMap(<String, String>{
        '2026-09-01': 'w99',
      });
      await source.saveRequestedWorkspaceNamesMap(<String, String>{
        '2026-09-01': 'Bureau 99',
      });
      await source.saveIgnoredDates(<String>['2026-09-02']);
      await source.saveThemeModeIndex(2);
      await source.saveThemeColorIndex(3);
      await source.saveFontFamilyIndex(1);
      await source.saveUiScale(1.15);
      await source.saveCompactMode(true);
      await source.saveHideWeekends(false);
      await source.saveSkipPublicHolidays(false);
      await source.saveHolidayCountryCode('BE');
      await source.saveAutomationEnabled(true);
      await source.saveAutomationTime(7, 45);
      await source.saveNotifySuccess(false);
      await source.saveNotifyFailure(false);
      await source.saveShowFavoriteWeekIndicators(false);
      await source.saveInitialTab(2);
      await source.saveShowDelegatedBookings(false);
      await source.savePullToRefresh(false);

      final String autoflexCode = await ProfileSyncService.exportProfileCode(
        source,
        includeAuthToken: false,
      );
      expect(autoflexCode, startsWith('AUTOFLEX2:'));
      expect(autoflexCode, isNot(contains('source-secret-token-should-not-export')));

      // Destination already has its own active auth session
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final StorageService dest = StorageService();
      dest.clearMemoryCache();
      await dest.saveRefreshToken('existing-dest-refresh-token');

      final ProfileImportResult result = await ProfileSyncService.importBundle(
        autoflexCode,
        dest,
        applyAuthToken: false,
      );

      expect(result.success, isTrue);
      expect(result.authTokenApplied, isFalse);
      expect(result.restoredRulesCount, equals(1));
      expect(result.restoredFavoritesCount, equals(1));
      expect(result.restoredVacationsCount, equals(1));
      expect(result.errorMessage, isNull);

      // Existing token MUST remain intact!
      expect(
        await dest.getRefreshToken(),
        equals('existing-dest-refresh-token'),
      );

      // Verify full configuration restoration
      expect(await dest.getSiteId(), equals('s1'));
      expect(await dest.getFloorId(), equals('f2'));
      expect(await dest.getWorkspaceId(), equals('w3'));
      expect(await dest.getWorkspaceName(), equals('Bureau Nord'));
      expect((await dest.getAutomationRules()).length, equals(1));
      expect((await dest.getFavoriteColleagues()).first.name, 'Jean Test');
      expect((await dest.getVacations()).first['start'], '2026-08-01');
      expect(await dest.getRequestedDates(), <String>['2026-09-01']);
      expect(
        await dest.getRequestedWorkspacesMap(),
        <String, String>{'2026-09-01': 'w99'},
      );
      expect(
        await dest.getRequestedWorkspaceNamesMap(),
        <String, String>{'2026-09-01': 'Bureau 99'},
      );
      expect(await dest.getIgnoredDates(), <String>['2026-09-02']);
      expect(await dest.getThemeModeIndex(), equals(2));
      expect(await dest.getThemeColorIndex(), equals(3));
      expect(await dest.getFontFamilyIndex(), equals(1));
      expect(await dest.getUiScale(), equals(1.15));
      expect(await dest.getCompactMode(), isTrue);
      expect(await dest.getHideWeekends(), isFalse);
      expect(await dest.getSkipPublicHolidays(), isFalse);
      expect(await dest.getHolidayCountryCode(), equals('BE'));
      expect(await dest.getAutomationEnabled(), isTrue);
      expect(
        await dest.getAutomationTime(),
        <String, int>{'hour': 7, 'minute': 45},
      );
      expect(await dest.getNotifySuccess(), isFalse);
      expect(await dest.getNotifyFailure(), isFalse);
      expect(await dest.getShowFavoriteWeekIndicators(), isFalse);
      expect(await dest.getInitialTab(), equals(2));
      expect(await dest.getShowDelegatedBookings(), isFalse);
      expect(await dest.getPullToRefresh(), isFalse);
    });

    test(
        'importBundle ignores rt field even if present when applyAuthToken is false',
        () async {
      final StorageService source = StorageService();
      await source.saveRefreshToken('token-in-bundle');
      final String bundleWithToken = await ProfileSyncService.exportProfileCode(
        source,
        includeAuthToken: true,
      );

      SharedPreferences.setMockInitialValues(<String, Object>{});
      final StorageService dest = StorageService();
      dest.clearMemoryCache();
      await dest.saveRefreshToken('original-token');

      final ProfileImportResult result = await ProfileSyncService.importBundle(
        bundleWithToken,
        dest,
        applyAuthToken: false,
      );

      expect(result.success, isTrue);
      expect(result.authTokenApplied, isFalse);
      expect(await dest.getRefreshToken(), equals('original-token'));
    });

    test('importBundle rejects empty, corrupt, or tampered inputs gracefully',
        () async {
      final StorageService dest = StorageService();

      expect((await ProfileSyncService.importBundle('', dest)).success, isFalse);
      expect(
        (await ProfileSyncService.importBundle('AUTOFLEX2:', dest)).success,
        isFalse,
      );
      expect(
        (await ProfileSyncService.importBundle('AUTOFLEX2:v2_corrupt', dest))
            .success,
        isFalse,
      );

      final String plainEncrypted =
          await TokenCryptoService.encryptToken('not-gzip-not-json');
      expect(
        (await ProfileSyncService.importBundle(plainEncrypted, dest)).success,
        isFalse,
      );
    });
  });
}
