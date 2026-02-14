import 'package:dart_frog/dart_frog.dart';
import 'package:souverainsuite_portal_backend/routes/auth_routes.dart';
import 'package:souverainsuite_portal_backend/routes/app_routes.dart';
import 'package:souverainsuite_portal_backend/routes/search_routes.dart';
import 'package:souverainsuite_portal_backend/routes/notification_routes.dart';
import 'package:souverainsuite_portal_backend/services/keycloak_service.dart';

Router createRouter({required KeycloakService keycloakService}) {
  final router = Router();

  // Health check
  router.get('/health', (context) => Response.json(body: {
    'status': 'healthy',
    'service': 'SouverainSuite Portal API',
    'version': '1.0.0',
  }));

  // Auth routes
  router.mount('/api/v1/auth', AuthRoutes(keycloakService: keycloakService).router);

  // App routes (list of applications)
  router.mount('/api/v1/apps', AppRoutes(keycloakService: keycloakService).router);

  // Search routes
  router.mount('/api/v1/search', SearchRoutes(keycloakService: keycloakService).router);

  // Notification routes
  router.mount('/api/v1/notifications', NotificationRoutes(keycloakService: keycloakService).router);

  // User routes
  router.get('/api/v1/user', (context) async {
    final authHeader = context.request.headers['authorization'];
    if (authHeader == null || !authHeader.startsWith('Bearer ')) {
      return Response.json(statusCode: 401, body: {'error': 'Unauthorized'});
    }
    
    final token = authHeader.substring(7);
    final user = await keycloakService.getUserInfo(token);
    
    if (user == null) {
      return Response.json(statusCode: 401, body: {'error': 'Invalid token'});
    }
    
    return Response.json(body: user);
  });

  return router;
}
