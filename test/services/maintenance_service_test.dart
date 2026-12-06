import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile_app/services/maintenance_service.dart';

void main() {
  group('MaintenanceService.resolveConfigBaseUrl', () {
    test('uses explicit config URL and trims trailing slashes', () {
      expect(
        MaintenanceService.resolveConfigBaseUrl(
          explicitConfigUrl: 'http://127.0.0.1:8000//api/config/',
          fallbackServiceUrl: 'http://127.0.0.1:8000//api/auth_module',
        ),
        'http://127.0.0.1:8000//api/config',
      );
    });

    test('falls back to /api/config on service origin when explicit URL missing', () {
      expect(
        MaintenanceService.resolveConfigBaseUrl(
          explicitConfigUrl: '   ',
          fallbackServiceUrl: 'http://192.168.100.5:8000/api/auth_module',
        ),
        'http://192.168.100.5:8000/api/config',
      );
    });
  });

  group('MaintenanceService.checkMaintenanceMode', () {
    test('sets isInMaintenance to true when backend returns maintenance_mode: true', () async {
      Uri? requestedUri;
      final client = MockClient((request) async {
        requestedUri = request.url;
        return http.Response(jsonEncode({'maintenance_mode': true}), 200);
      });

      final service = MaintenanceService(
        configBaseUrl: 'http://127.0.0.1:8000//api/config',
        httpClient: client,
      );

      final result = await service.checkMaintenanceMode();

      expect(result, isTrue);
      expect(service.isInMaintenance, isTrue);
      expect(
        requestedUri.toString(),
        'http://127.0.0.1:8000//api/config/check_website_maintenance_mode',
      );
    });

    test('sets isInMaintenance to false when backend returns maintenance_mode: false', () async {
      final client = MockClient(
        (_) async => http.Response(jsonEncode({'maintenance_mode': false}), 200),
      );

      final service = MaintenanceService(
        configBaseUrl: 'http://127.0.0.1:8000//api/config',
        httpClient: client,
      );

      final result = await service.checkMaintenanceMode();

      expect(result, isFalse);
      expect(service.isInMaintenance, isFalse);
    });

    test('treats HTTP 503 as active maintenance mode', () async {
      final client = MockClient((_) async => http.Response('Unavailable', 503));

      final service = MaintenanceService(
        configBaseUrl: 'http://127.0.0.1:8000//api/config',
        httpClient: client,
      );

      final result = await service.checkMaintenanceMode();

      expect(result, isTrue);
      expect(service.isInMaintenance, isTrue);
    });

    test('defaults to false when backend is unreachable', () async {
      final client = MockClient((_) async => throw Exception('No network'));

      final service = MaintenanceService(
        configBaseUrl: 'http://127.0.0.1:8000//api/config',
        httpClient: client,
      );

      final result = await service.checkMaintenanceMode();

      expect(result, isFalse);
      expect(service.isInMaintenance, isFalse);
    });

    test('refreshStatus sets statusMessage while active and clears when resolved', () async {
      var active = true;
      final client = MockClient(
        (_) async => http.Response(jsonEncode({'maintenance_mode': active}), 200),
      );

      final service = MaintenanceService(
        configBaseUrl: 'http://127.0.0.1:8000//api/config',
        httpClient: client,
      );

      expect(await service.refreshStatus(), isTrue);
      expect(service.statusMessage, isNotNull);

      active = false;
      expect(await service.refreshStatus(), isFalse);
      expect(service.statusMessage, isNull);
    });
  });
}
