import 'package:dart_frog/dart_frog.dart';
import 'package:souverainsuite_portal_backend/services/keycloak_service.dart';
import 'package:shelf_router/shelf_router.dart';

class AppRoutes {
  final KeycloakService keycloakService;
  
  AppRoutes({required this.keycloakService});
  
  Router get router {
    final router = Router();

    // Get all available applications
    router.get('/', (context) {
      return Response.json(body: {
        'apps': [
          {
            'id': 'cloud',
            'name': 'Cloud',
            'description': 'Stockage et partage de fichiers',
            'url': 'https://cloud.souverainsuite.local',
            'icon': 'cloud',
            'category': 'collaboration',
            'enabled': true,
          },
          {
            'id': 'docs',
            'name': 'Bureautique',
            'description': 'Documents Word, Excel, PowerPoint',
            'url': 'https://docs.souverainsuite.local',
            'icon': 'description',
            'category': 'collaboration',
            'enabled': true,
          },
          {
            'id': 'mail',
            'name': 'Courrier',
            'description': 'Client email interne',
            'url': 'https://mail.souverainsuite.local',
            'icon': 'email',
            'category': 'collaboration',
            'enabled': true,
          },
          {
            'id': 'chat',
            'name': 'Messagerie',
            'description': 'Chat instantané sécurisé',
            'url': 'https://chat.souverainsuite.local',
            'icon': 'chat',
            'category': 'communication',
            'enabled': true,
          },
          {
            'id': 'meet',
            'name': 'Visioconférence',
            'description': 'Réunions vidéo',
            'url': 'https://meet.souverainsuite.local',
            'icon': 'videocam',
            'category': 'communication',
            'enabled': true,
          },
          {
            'id': 'project',
            'name': 'Projets',
            'description': 'Gestion de projets et tâches',
            'url': 'https://project.souverainsuite.local',
            'icon': 'assignment',
            'category': 'organisation',
            'enabled': true,
          },
          {
            'id': 'data',
            'name': 'Données',
            'description': 'Bases de données collaboratives',
            'url': 'https://data.souverainsuite.local',
            'icon': 'storage',
            'category': 'organisation',
            'enabled': true,
          },
          {
            'id': 'apps',
            'name': 'Applications',
            'description': 'Créer des applications sans code',
            'url': 'https://apps.souverainsuite.local',
            'icon': 'apps',
            'category': 'organisation',
            'enabled': true,
          },
          {
            'id': 'wiki',
            'name': 'Wiki',
            'description': 'Base de connaissances',
            'url': 'https://wiki.souverainsuite.local',
            'icon': 'menu_book',
            'category': 'organisation',
            'enabled': true,
          },
          {
            'id': 'ai',
            'name': 'Assistant IA',
            'description': 'Intelligence artificielle locale',
            'url': 'https://ai.souverainsuite.local',
            'icon': 'psychology',
            'category': 'ia',
            'enabled': true,
          },
          {
            'id': 'participate',
            'name': 'Participation',
            'description': 'Consultations citoyennes',
            'url': 'https://participate.souverainsuite.local',
            'icon': 'how_to_vote',
            'category': 'citizen',
            'enabled': true,
          },
          {
            'id': 'forms',
            'name': 'Formulaires',
            'description': 'Formulaires administratifs',
            'url': 'https://forms.souverainsuite.local',
            'icon': 'fact_check',
            'category': 'citizen',
            'enabled': true,
          },
        ],
        'categories': [
          {'id': 'collaboration', 'name': 'Collaboration', 'icon': 'folder'},
          {'id': 'communication', 'name': 'Communication', 'icon': 'forum'},
          {'id': 'organisation', 'name': 'Organisation', 'icon': 'dashboard'},
          {'id': 'ia', 'name': 'Intelligence Artificielle', 'icon': 'psychology'},
          {'id': 'citizen', 'name': 'Citoyen', 'icon': 'people'},
        ],
      });
    });

    // Get app by ID
    router.get('/<id>', (context, String id) {
      final apps = <String, Map<String, dynamic>>{
        'cloud': {
          'id': 'cloud',
          'name': 'Cloud',
          'description': 'Stockage et partage de fichiers',
          'url': 'https://cloud.souverainsuite.local',
          'icon': 'cloud',
          'category': 'collaboration',
        },
        'chat': {
          'id': 'chat',
          'name': 'Messagerie',
          'description': 'Chat instantané sécurisé',
          'url': 'https://chat.souverainsuite.local',
          'icon': 'chat',
          'category': 'communication',
        },
        'ai': {
          'id': 'ai',
          'name': 'Assistant IA',
          'description': 'Intelligence artificielle locale',
          'url': 'https://ai.souverainsuite.local',
          'icon': 'psychology',
          'category': 'ia',
        },
      };

      final app = apps[id];
      if (app == null) {
        return Response.json(
          statusCode: 404,
          body: {'error': 'Application not found'},
        );
      }

      return Response.json(body: app);
    });

    return router;
  }
}
