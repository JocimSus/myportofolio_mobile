import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:portfolio_mobile/models/experience.dart';
import 'package:portfolio_mobile/services/api_client.dart';

import 'experience_flow_test.dart' show experience, experienceId;

void main() {
  test('maps DRF dates and optional fields without writing server fields', () {
    final model = Experience.fromJson(experience);
    expect(model.id, experienceId);
    expect(model.isOngoing, isTrue);
    expect(model.thumbnailUrl, isEmpty);
    expect(model.toJson(), {
      'title': 'Teaching Assistant',
      'description': 'Helped students learn Django.',
      'category': 'part-time',
      'thumbnail': null,
      'start_date': '2026-01-31',
      'end_date': null,
    });
    final finished = Experience.fromJson({
      ...experience,
      'end_date': '2026-02-01',
    });
    expect(finished.isOngoing, isFalse);
    expect(finished.toJson()['end_date'], '2026-02-01');
  });

  test('sends token and JSON for create and propagates API failures', () async {
    final model = Experience.fromJson(experience);
    var status = 201;
    final client = ApiClient(
      client: MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/api/v1/experiences/');
        expect(request.headers['Authorization'], 'Token test-token');
        expect(jsonDecode(request.body), model.toJson());
        return http.Response(jsonEncode(experience), status);
      }),
    );
    expect(
      (await client.createExperience(model, token: 'test-token')).id,
      experienceId,
    );
    for (final code in [400, 401, 403]) {
      status = code;
      await expectLater(
        client.createExperience(model, token: 'test-token'),
        throwsA(
          isA<ApiException>().having(
            (error) => error.statusCode,
            'status',
            code,
          ),
        ),
      );
    }
  });
}
