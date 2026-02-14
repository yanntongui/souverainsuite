import 'package:dart_frog/dart_frog.dart';
import 'package:souverainsuite_portal_backend/services/keycloak_service.dart';
import 'package:shelf_router/shelf_router.dart';

class NotificationRoutes {
  final KeycloakService keycloakService;
  
  NotificationRoutes({required this.keycloakService});
  
  Router get router {
    final router = Router();

    // Get all notifications
    router.get('/', (context) {
      return Response.json(body: {
        'notifications': [
          {
            'id': '1',
            'type': 'info',
            'title': 'Bienvenue sur SouverainSuite',
            'message': 'Votre espace de travail numérique souverain est prêt.',
            'read': false,
            'timestamp': DateTime.now().toIso8601String(),
            'source': 'system',
          },
          {
            'id': '2',
            'type': 'success',
            'title': 'Compte créé',
            'message': 'Votre compte a été configuré avec succès.',
            'read': false,
            'timestamp': DateTime.now().toIso8601String(),
            'source': 'auth',
          },
        ],
        'unread_count': 2,
      });
    });

    // Mark notification as read
    router.patch('/<id>', (context, String id) {
      return Response.json(body: {
        'id': id,
        'read': true,
        'message': 'Notification marked as read',
      });
    });

    // Mark all as read
    router.post('/read-all', (context) {
      return Response.json(body: {
        'message': 'All notifications marked as read',
      });
    });

    // Delete notification
    router.delete('/<id>', (context, String id) {
      return Response.json(body: {
        'id': id,
        'message': 'Notification deleted',
      });
    });

    return router;
  }
}
