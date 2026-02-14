import 'package:dart_frog/dart_frog.dart';
import 'package:souverainsuite_portal_backend/services/keycloak_service.dart';
import 'package:shelf_router/shelf_router.dart';

class SearchRoutes {
  final KeycloakService keycloakService;
  
  SearchRoutes({required this.keycloakService});
  
  Router get router {
    final router = Router();

    // Global search across all services
    router.get('/', (context) async {
      final query = context.request.uri.queryParameters['q'] ?? '';
      if (query.isEmpty) {
        return Response.json(
          statusCode: 400,
          body: {'error': 'Query parameter "q" is required'},
        );
      }

      // In production, this would search:
      // - Nextcloud files
      // - Matrix messages
      // - XWiki pages
      // - Grist records
      // - etc.
      
      // Mock results for demonstration
      return Response.json(body: {
        'query': query,
        'results': [
          {
            'type': 'file',
            'title': 'Document_$query.pdf',
            'source': 'Cloud',
            'url': 'https://cloud.souverainsuite.local/f/1',
            'preview': 'Excerpt containing $query...',
          },
          {
            'type': 'message',
            'title': 'Discussion: $query',
            'source': 'Chat',
            'url': 'https://chat.souverainsuite.local/#/room/!room:matrix.souverainsuite.local',
            'preview': 'Messages containing $query...',
          },
          {
            'type': 'page',
            'title': 'Page: $query',
            'source': 'Wiki',
            'url': 'https://wiki.souverainsuite.local/xwiki/bin/view/Main/$query',
            'preview': 'Content mentioning $query...',
          },
        ],
        'total': 3,
      });
    });

    // Search in specific service
    router.get('/<service>', (context, String service) async {
      final query = context.request.uri.queryParameters['q'] ?? '';
      if (query.isEmpty) {
        return Response.json(
          statusCode: 400,
          body: {'error': 'Query parameter "q" is required'},
        );
      }

      // Service-specific search implementation
      return Response.json(body: {
        'service': service,
        'query': query,
        'results': [],
        'total': 0,
      });
    });

    return router;
  }
}
