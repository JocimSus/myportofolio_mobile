import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:portfolio_mobile/main.dart';
import 'package:portfolio_mobile/services/api_client.dart';

const experienceId = 'ad1dfbcf-847a-4e4d-bcdf-64402f9ed795';
const experience = {
  'id': experienceId,
  'title': 'Teaching Assistant',
  'description': 'Helped students learn Django.',
  'category': 'part-time',
  'thumbnail': null,
  'start_date': '2026-01-31',
  'end_date': null,
  'is_ongoing': true,
};

void main() {
  testWidgets('visitor can search and open server detail without login', (
    tester,
  ) async {
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      expect(request.headers['Authorization'], isNull);
      final body = request.url.path.endsWith('$experienceId/')
          ? {...experience, 'description': 'Full server description'}
          : [experience];
      return http.Response(jsonEncode(body), 200);
    });
    await tester.pumpWidget(MyApp(apiClient: ApiClient(client: client)));
    await tester.tap(find.text('Lihat Pengalaman'));
    await tester.pumpAndSettle();
    expect(find.text('Teaching Assistant'), findsOneWidget);
    expect(find.text('Part-Time'), findsOneWidget);
    await tester.enterText(find.byType(TextField), ' Django & Flutter ');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(requests.last.url.queryParameters, {'title': 'Django & Flutter'});
    await tester.tap(find.text('Teaching Assistant'));
    await tester.pumpAndSettle();
    expect(requests.last.url.path, '/api/v1/experiences/$experienceId/');
    expect(find.text('Full server description'), findsOneWidget);
  });

  testWidgets('drawer list handles loading, retry, empty, and refresh', (
    tester,
  ) async {
    final initialResponse = Completer<http.Response>();
    var calls = 0;
    final client = MockClient((request) async {
      calls++;
      return switch (calls) {
        1 => initialResponse.future,
        2 => http.Response('[]', 200),
        _ => http.Response(jsonEncode([experience]), 200),
      };
    });
    await tester.pumpWidget(MyApp(apiClient: ApiClient(client: client)));
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Experience List'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    initialResponse.complete(http.Response('{}', 500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada pengalaman yang ditambahkan.'), findsOneWidget);
    tester.state<RefreshIndicatorState>(find.byType(RefreshIndicator)).show();
    await tester.pumpAndSettle();
    expect(find.text('Teaching Assistant'), findsOneWidget);
  });

  testWidgets('create preserves draft across 403 and revoked-token login', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var logins = 0;
    var posts = 0;
    var reads = 0;
    var logouts = 0;
    final client = MockClient((request) async {
      if (request.url.path.endsWith('/auth/token/')) {
        return http.Response(jsonEncode({'token': 'token-${++logins}'}), 200);
      }
      if (request.method == 'GET') {
        reads++;
        return http.Response(jsonEncode([experience]), 200);
      }
      if (request.url.path.endsWith('/auth/logout/')) {
        logouts++;
        expect(request.headers['Authorization'], 'Token token-2');
        return http.Response('', 204);
      }
      posts++;
      expect(request.url.path, '/api/v1/experiences/');
      expect(
        request.headers['Authorization'],
        'Token token-${posts < 3 ? 1 : 2}',
      );
      expect(jsonDecode(request.body)['title'], 'Teaching Assistant');
      return switch (posts) {
        1 => http.Response('{}', 403),
        2 => http.Response('{}', 401),
        _ => http.Response(jsonEncode(experience), 201),
      };
    });
    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> login() async {
      await tester.enterText(find.byType(TextFormField).at(0), 'editor');
      await tester.enterText(find.byType(TextFormField).at(1), 'test-password');
      await tap(find.widgetWithText(ElevatedButton, 'Login'));
    }

    await tester.pumpWidget(MyApp(apiClient: ApiClient(client: client)));
    await tap(find.text('Tambah Pengalaman'));
    await login();
    final save = find.widgetWithText(ElevatedButton, 'Save');
    await tap(save);
    expect(posts, 0);
    final fields = find.byType(TextFormField);
    await tester.ensureVisible(fields.at(0));
    await tester.enterText(fields.at(0), 'Teaching Assistant');
    await tester.enterText(fields.at(1), 'Helped students learn Django.');
    await tap(fields.at(3));
    await tap(find.text('OK'));
    await tap(find.byType(SwitchListTile));
    await tap(save);
    expect(
      find.text('Akun ini tidak punya izin menambah pengalaman.'),
      findsOneWidget,
    );
    expect(logins, 1);
    await tap(save);
    await login();
    expect(posts, 2);
    expect(logouts, 0);
    expect(find.text('Teaching Assistant'), findsOneWidget);
    await tap(save);
    await tap(find.text('OK'));
    expect(posts, 3);
    expect(reads, 1);
    expect(find.text('Experience List'), findsOneWidget);
    expect(find.text('Teaching Assistant'), findsOneWidget);
    await tap(find.byTooltip('Open navigation menu'));
    await tap(find.text('Logout'));
    expect(logouts, 1);
    expect(find.text('Login'), findsOneWidget);
  });
}
