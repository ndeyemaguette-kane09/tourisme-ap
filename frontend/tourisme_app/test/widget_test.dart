import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tourisme_app/screens/login_screen.dart';
import 'package:tourisme_app/services/api_client.dart';
import 'package:tourisme_app/services/session.dart';
import 'package:tourisme_app/theme/app_theme.dart';
import 'package:tourisme_app/widgets/kit.dart';

const _session = {"userId": 1, "token": "ancien", "refreshToken": "r1", "name": "Awa", "role": "USER"};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    await Session.clear();
  });

  test("la session survit à la fermeture de l'app", () async {
    await Session.open(_session);
    Session.token = null;
    Session.userId = null;

    expect(await Session.restore(), isTrue);
    expect(Session.token, "ancien");
    expect(Session.userName, "Awa");
  });

  test("un jeton expiré est renouvelé une seule fois puis la requête repart", () async {
    await Session.open(_session);
    var refreshes = 0;
    final client = ApiClient(MockClient((request) async {
      if (request.url.path == "/auth/refresh") {
        refreshes++;
        return http.Response(jsonEncode({..._session, "token": "nouveau"}), 200);
      }
      return http.Response("", request.headers["Authorization"] == "Bearer nouveau" ? 200 : 401);
    }));

    final responses = await Future.wait([
      client.get(Uri.parse("http://test/reservations/user/1"), headers: Session.headers),
      client.get(Uri.parse("http://test/notifications/user/1"), headers: Session.headers),
    ]);

    expect(responses.map((r) => r.statusCode), [200, 200]);
    expect(refreshes, 1);
    expect(Session.token, "nouveau");
  });

  test("sans renouvellement possible, la session est fermée", () async {
    await Session.open(_session);
    var expired = false;
    final client = ApiClient(MockClient((_) async => http.Response("", 401)))
      ..onSessionExpired = () => expired = true;

    await client.get(Uri.parse("http://test/reservations"), headers: Session.headers);

    expect(expired, isTrue);
    expect(Session.isLoggedIn, isFalse);
  });

  test("les montants sont groupés par milliers", () {
    expect(money(150000), "150\u202f000 FCFA");
    expect(money(null), "0 FCFA");
  });

  testWidgets("la connexion refuse un formulaire vide", (tester) async {
    await tester.pumpWidget(MaterialApp(theme: AppTheme.light(), home: const LoginScreen()));
    await tester.ensureVisible(find.text("Se connecter"));
    await tester.pump();
    await tester.tap(find.text("Se connecter"));
    await tester.pump();

    expect(find.text("Renseigne ton e-mail et ton mot de passe"), findsOneWidget);
  });
}
