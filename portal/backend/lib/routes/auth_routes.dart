import 'package:dart_frog/dart_frog.dart';
import 'package:souverainsuite_portal_backend/services/keycloak_service.dart';
import 'package:shelf_router/shelf_router.dart';

class AuthRoutes {
  final KeycloakService keycloakService;
  
  AuthRoutes({required this.keycloakService});
  
  Router get router {
    final router = Router();

    // Login - redirect to Keycloak
    router.get('/login', (context) {
      final redirectUri = Uri.encodeComponent(
        '${Uri.base.origin}/auth/callback'
      );
      return Response.redirect(
        Uri.parse(
          '${keycloakService.keycloakUrl}/realms/${keycloakService.realm}'
          '/protocol/openid-connect/auth'
          '?client_id=portal'
          '&redirect_uri=$redirectUri'
          '&response_type=code'
          '&scope=openid%20profile%20email'
        ),
      );
    });

    // OAuth callback
    router.get('/callback', (context) async {
      final code = context.request.uri.queryParameters['code'];
      if (code == null) {
        return Response.json(
          statusCode: 400,
          body: {'error': 'No authorization code provided'},
        );
      }

      final tokenData = await keycloakService.exchangeCodeForToken(code);
      if (tokenData == null) {
        return Response.json(
          statusCode: 400,
          body: {'error': 'Failed to exchange code for token'},
        );
      }

      // Return tokens to client
      return Response.json(body: tokenData);
    });

    // Refresh token
    router.post('/refresh', (context) async {
      final body = await context.request.json();
      final refreshToken = body['refresh_token'] as String?;
      
      if (refreshToken == null) {
        return Response.json(
          statusCode: 400,
          body: {'error': 'Refresh token required'},
        );
      }

      final tokenData = await keycloakService.refreshToken(refreshToken);
      if (tokenData == null) {
        return Response.json(
          statusCode: 401,
          body: {'error': 'Failed to refresh token'},
        );
      }

      return Response.json(body: tokenData);
    });

    // Logout
    router.post('/logout', (context) async {
      final body = await context.request.json();
      final refreshToken = body['refresh_token'] as String?;
      
      if (refreshToken != null) {
        await keycloakService.logout(refreshToken);
      }

      return Response.json(body: {'message': 'Logged out successfully'});
    });

    // Get Keycloak config for frontend
    router.get('/config', (context) {
      return Response.json(body: {
        'url': keycloakService.keycloakUrl,
        'realm': keycloakService.realm,
        'clientId': 'portal',
      });
    });

    return router;
  }
}
