import 'dart:io';

import 'package:dart_frog/dart_frog.dart';
import 'package:souverainsuite_portal_backend/routes/routes.dart';
import 'package:souverainsuite_portal_backend/services/keycloak_service.dart';
import 'package:souverainsuite_portal_backend/middleware/security.dart';

void main(List<String> args) async {
  final keycloakService = KeycloakService();
  await keycloakService.initialize();

  final router = createRouter(keycloakService: keycloakService);

  final server = HttpServer(
    (context) => router,
    configuration: const HttpServerConfiguration(
      port: int.tryParse(Platform.environment['PORT'] ?? '8080') ?? 8080,
    ),
  );

  print('🚀 SouverainSuite Portal Backend running on port ${server.port}');
  print('📋 API Endpoints available at /api/v1');
  
  await server.start();
}
