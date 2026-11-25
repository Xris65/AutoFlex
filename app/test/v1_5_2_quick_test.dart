import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:auto_flex/api_service.dart';
import 'package:auto_flex/storage_service.dart';
import 'package:auto_flex/models/colleague.dart';
import 'package:auto_flex/screens/login_screen.dart';
import 'package:auto_flex/utils/windows_webview_helper.dart';
import 'package:auto_flex/widgets/colleague_selection_dialog.dart';

class _FailingWindowsWebViewHelper extends WindowsWebViewHelper {
  int initCalls = 0;

  @override
  Future<void> initialize() async {
    initCalls++;
    throw Exception('WebView2 Runtime missing');
  }
}

class FakeSecureStorage extends FlutterSecureStorage {
  final Map<String, String> map;
  final bool throwOnOperations;

  FakeSecureStorage({
    Map<String, String>? initialData,
    this.throwOnOperations = false,
  }) : map = initialData != null ? Map.from(initialData) : {};

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (throwOnOperations) throw MissingPluginException();
    if (value == null) {
      map.remove(key);
    } else {
      map[key] = value;
    }
  }

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (throwOnOperations) throw MissingPluginException();
    return map[key];
  }

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (throwOnOperations) throw MissingPluginException();
    map.remove(key);
  }

  @override
  Future<void> deleteAll({
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (throwOnOperations) throw MissingPluginException();
    map.clear();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('v1.6.0 Quick Tests Suite (< 5s, 100% Anonymized)', () {
    // -------------------------------------------------------------------------
    // 1. WebView error fallback (native login only, no third-party password form)
    // -------------------------------------------------------------------------
    testWidgets('1. LoginScreen: displays retry error screen when native WebView fails without third-party form', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      try {
        final fakeStorage = FakeSecureStorage();
        final storage = StorageService(secureStorage: fakeStorage);
        final failingHelper = _FailingWindowsWebViewHelper();

        await tester.pumpWidget(
          MaterialApp(
            home: LoginScreen(
              storageService: storage,
              windowsWebViewFactory: () => failingHelper,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(failingHelper.initCalls, equals(1));
        expect(find.text('Connexion impossible'), findsOneWidget);
        expect(find.byKey(const ValueKey<String>('login_retry_button')), findsOneWidget);
        expect(find.text('Réessayer'), findsOneWidget);
        expect(find.byType(TextFormField), findsNothing);

        // Tapping Réessayer retries WebView initialization without showing any password form
        await tester.tap(find.byKey(const ValueKey<String>('login_retry_button')));
        await tester.pumpAndSettle();
        expect(failingHelper.initCalls, equals(2));
        expect(find.text('Connexion impossible'), findsOneWidget);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    // -------------------------------------------------------------------------
    // 2. Mémorisation de l'email dans StorageService
    // -------------------------------------------------------------------------
    test('2. StorageService: preserves remembered email across clearAllData', () async {
      final fakeStorage = FakeSecureStorage();
      final storage = StorageService(secureStorage: fakeStorage);

      // Activer la mémorisation et enregistrer un email anonymisé
      await storage.saveRememberEmail(true);
      await storage.saveSavedEmail('alex.martin@example.com');

      expect(await storage.getRememberEmail(), isTrue);
      expect(await storage.getSavedEmail(), equals('alex.martin@example.com'));

      // clearAllData() doit préserver l'email mémorisé si rememberEmail == true
      await storage.clearAllData();
      expect(await storage.getRememberEmail(), isTrue);
      expect(await storage.getSavedEmail(), equals('alex.martin@example.com'));

      // Désactivation de la mémorisation puis déconnexion / clearAllData
      await storage.saveRememberEmail(false);
      await storage.clearAllData();

      expect(await storage.getSavedEmail(), isNull);
    });

    // -------------------------------------------------------------------------
    // 3. mergeFavoriteColleagues qui préserve un collègue externe local
    // -------------------------------------------------------------------------
    test('3. mergeFavoriteColleagues: preserves local external colleague and integrates remote favorites', () async {
      final fakeStorage = FakeSecureStorage();
      final storage = StorageService(secureStorage: fakeStorage);

      final localExternalColleague = Colleague(
        id: 'ext_local_01',
        name: 'Alex Martin',
        email: 'alex.martin@example.com',
        isFavorite: true,
      );

      // Enregistrer le collègue local existant
      await storage.saveFavoriteColleagues([localExternalColleague]);

      // Nouveaux favoris renvoyés par l'API
      final remoteFavorites = [
        Colleague(
          id: 'usr_remote_01',
          name: 'Taylor Smith',
          email: 'taylor.smith@example.com',
          isFavorite: true,
          favoriteId: 'fav_remote_99',
        ),
      ];

      // Fusionner les favoris
      await storage.mergeFavoriteColleagues(remoteFavorites);

      final mergedFavorites = await storage.getFavoriteColleagues();
      expect(mergedFavorites.length, equals(2));

      // Vérifier que le collègue local externe a été strictement préservé
      final hasLocal = mergedFavorites.any(
        (c) => c.id == 'ext_local_01' && c.name == 'Alex Martin' && c.email == 'alex.martin@example.com',
      );
      expect(hasLocal, isTrue);

      // Vérifier que le collègue distant a été ajouté
      final hasRemote = mergedFavorites.any(
        (c) => c.id == 'usr_remote_01' && c.name == 'Taylor Smith' && c.favoriteId == 'fav_remote_99',
      );
      expect(hasRemote, isTrue);
    });

    // -------------------------------------------------------------------------
    // 4. Détection des collègues déjà assis dans un dialogue ou une liste
    // -------------------------------------------------------------------------
    testWidgets('4. ColleagueSelectionDialog: detects already seated colleagues and prevents selection', (tester) async {
      final seatedColleague = Colleague(
        id: 'usr_seated_01',
        name: 'Alex Martin',
        email: 'alex.martin@example.com',
        isFavorite: true,
      );

      final unseatedColleague = Colleague(
        id: 'usr_free_02',
        name: 'Taylor Smith',
        email: 'taylor.smith@example.com',
        isFavorite: true,
      );

      SharedPreferences.setMockInitialValues({
        'favorite_colleagues': jsonEncode([
          seatedColleague.toJson(),
          unseatedColleague.toJson(),
        ]),
      });

      Colleague? selectedResult;
      final mockApi = FlexApiService(
        client: MockClient((req) async => http.Response('[]', 200)),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ColleagueSelectionDialog(
              date: '2026-10-15',
              apiService: mockApi,
              alreadySeatedColleagues: {'usr_seated_01': 'Desk A-01'},
              onColleagueSelected: (c) => selectedResult = c,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Les deux collègues sont présents dans la liste
      expect(find.text('Alex Martin'), findsOneWidget);
      expect(find.text('Taylor Smith'), findsOneWidget);

      // Le collègue assis affiche sa place occupée en sous-titre
      expect(find.text('A déjà une place (Desk A-01)'), findsOneWidget);

      // Le collègue libre n'affiche pas la mention d'occupation
      expect(find.text('taylor.smith@example.com'), findsOneWidget);

      // Clic sur le collègue déjà assis (onTap désactivé, empêche la réservation)
      await tester.tap(find.text('Alex Martin'), warnIfMissed: false);
      await tester.pumpAndSettle();

      // Aucun dialogue de confirmation de réservation n'est ouvert pour Alex Martin
      expect(find.text('Confirmer la réservation'), findsNothing);
      expect(selectedResult, isNull);
    });
  });
}
