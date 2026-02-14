# SouverainSuite Phase 1 - Guide d'Installation

## Vue d'ensemble

La Phase 1 de SouverainSuite comprend l'infrastructure core :

- **Traefik** : Reverse proxy avec SSL automatique
- **Keycloak** : Authentification SSO centralisée
- **Portal** : Application Flutter Web/PWA

## Prérequis

### Matériel minimum
- CPU : 4 cœurs
- RAM : 8 Go
- Stockage : 50 Go SSD

### Logiciel
- Docker 20.10 2+
- Docker Compose.0+
- Accès root/sudo

## Installation

### 1. Préparation

```bash
# Cloner le projet
cd /opt
git clone https://github.com/votre-repo/souverainsuite.git
cd souverainsuite

# Copier le fichier d'environnement
cp .env.example .env

# Éditer les variables sensibles
nano .env
```

### 2. Configuration du fichier .env

```env
DOMAIN=souverainsuite.local
KEYCLOAK_ADMIN_USER=admin
KEYCLOAK_ADMIN_PASSWORD=votre_mot_de_passe_secure
KEYCLOAK_CLIENT_SECRET=votre_client_secret
JWT_SECRET=votre_jwt_secret_très_long
```

### 3. Configuration DNS

Ajoutez les lignes suivantes dans `/etc/hosts` :

```
127.0.0.1 souverainsuite.local
127.0.0.1 auth.souverainsuite.local
127.0.0.1 cloud.souverainsuite.local
127.0.0.1 chat.souverainsuite.local
127.0.0.1 meet.souverainsuite.local
127.0.0.1 project.souverainsuite.local
127.0.0.1 api.souverainsuite.local
127.0.0.1 traefik.souverainsuite.local
```

### 4. Lancement

```bash
# Script automatique
sudo ./scripts/install.sh

# Ou manuel
docker-compose up -d
```

### 5. Vérification

```bash
./scripts/health-check.sh
```

## Configuration Keycloak

### Accès Admin

1. Allez sur https://auth.souverainsuite.local
2. Connectez-vous avec : `admin` / mot de passe configuré
3. Changez le mot de passe admin

### Realm SouverainSuite

Le realm `souverain-suite` est pré-configuré avec :
- Client "portal" pour le Flutter app
- Rôles : admin, user, citizen

### Ajout d'utilisateurs

1. Users → Add user
2. Remplir les informations
3. Set password
4. Assign roles

## URLs des Services

| Service | URL |
|---------|-----|
| Portal | https://souverainsuite.local |
| Keycloak | https://auth.souverainsuite.local |
| Traefik | https://traefik.souverainsuite.local |
| API | https://api.souverainsuite.local |

## Commandes Utiles

```bash
# Voir les logs
docker-compose logs -f keycloak
docker-compose logs -f portal-backend
docker-compose logs -f traefik

# Redémarrer un service
docker-compose restart keycloak

# Arrêter tout
docker-compose down

# Recréer un service
docker-compose up -d --force-recreate keycloak
```

## Dépannage

### Keycloak lent au démarrage
C'est normal lors du premier lancement (2-3 minutes). Attendez et vérifiez :
```bash
docker logs souverainsuite-keycloak
```

### Erreur SSL
Vérifiez que les ports 80 et 443 ne sont pas utilisés :
```bash
sudo netstat -tlnp | grep -E ':(80|443)'
```

### Impossible de se connecter
1. Vérifiez que Keycloak est prêt : `curl http://localhost:8080/health/ready`
2. Vérifiez les logs : `docker-compose logs keycloak`

## Prochaines Phases

### Phase 2 : Collaboration
- Nextcloud (fichiers)
- ONLYOFFICE Docs (bureautique)
- Jitsi Meet (visioconférence)
- Roundcube (email)

### Phase 3 : Communication
- Matrix/Synapse (messagerie)
- Element (client chat)

### Phase 4 : Organisation
- OpenProject (gestion projet)
- Grist (bases de données)
- Baserow (no-code)
- XWiki (wiki)

### Phase 5 : Intelligence Artificielle
- Ollama (LLM local)
- Qdrant (vector DB)
- AnythingLLM (interface IA)

### Phase 6 : Citoyen
- Decidim (participation)
- Framaforms (formulaires)

## Support

Pour toute question ou problème :
- GitHub Issues : https://github.com/votre-repo/souverainsuite/issues
- Documentation : docs/
