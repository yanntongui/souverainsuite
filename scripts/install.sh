#!/bin/bash

# SouverainSuite Phase 1 - Installation Script
# ============================================

set -e

echo "🚀 SouverainSuite - Phase 1 Installation"
echo "========================================"

# Couleurs pour l'output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Vérifications pré-installation
echo -e "\n${BLUE}📋 Vérifications pré-installation...${NC}"

# Vérifier Docker
if ! command -v docker &> /dev/null; then
    echo -e "${RED}❌ Docker n'est pas installé. Veuillez installer Docker.${NC}"
    exit 1
fi
echo -e "${GREEN}✅ Docker installé: $(docker --version)${NC}"

# Vérifier Docker Compose
if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
    echo -e "${RED}❌ Docker Compose n'est pas installé.${NC}"
    exit 1
fi
echo -e "${GREEN}✅ Docker Compose disponible${NC}"

# Créer le fichier .env s'il n'existe pas
if [ ! -f .env ]; then
    echo -e "\n${YELLOW}⚠️  Fichier .env non trouvé. Création à partir du template...${NC}"
    cp .env.example .env
    echo -e "${YELLOW}⚠️  Veuillez configurer le fichier .env avec vos valeurs${NC}"
    echo "Éditez le fichier .env puis relancez ce script."
    exit 0
fi

# Créer le réseau Docker
echo -e "\n${BLUE}🌐 Création du réseau Docker...${NC}"
docker network create souverainsuite-network 2>/dev/null || true
echo -e "${GREEN}✅ Réseau Docker créé${NC}"

# Créer les dossiers nécessaires
echo -e "\n${BLUE}📁 Création des dossiers...${NC}"
mkdir -p traefik/config/dynamic
mkdir -p keycloak/data
mkdir -p keycloak/themes/souverain
echo -e "${GREEN}✅ Dossiers créés${NC}"

# Construction et démarrage des containers
echo -e "\n${BLUE}🐳 Construction et démarrage des containers...${NC}"

# Docker Compose V1 ou V2
if docker compose version &> /dev/null; then
    COMPOSE_CMD="docker compose"
else
    COMPOSE_CMD="docker-compose"
fi

# Démarrer les services
echo -e "${YELLOW}⏳ Démarrage de Traefik...${NC}"
$COMPOSE_CMD up -d traefik

echo -e "${YELLOW}⏳ Démarrage de la base de données Keycloak...${NC}"
$COMPOSE_CMD up -d keycloak-db

echo -e "${YELLOW}⏳ Démarrage de Keycloak (peut prendre 2-3 minutes)...${NC}"
$COMPOSE_CMD up -d keycloak

# Attendre que Keycloak soit prêt
echo -e "${YELLOW}⏳ Attente de Keycloak...${NC}"
for i in {1..60}; do
    if curl -sf http://localhost:8080/health/ready &> /dev/null; then
        echo -e "${GREEN}✅ Keycloak est prêt!${NC}"
        break
    fi
    echo -e "${YELLOW}⏳ Attente... ($i/60)${NC}"
    sleep 5
done

# Démarrer le backend
echo -e "${YELLOW}⏳ Démarrage du Portal Backend...${NC}"
$COMPOSE_CMD up -d portal-backend

# Démarrer le frontend
echo -e "${YELLOW}⏳ Démarrage du Portal Frontend...${NC}"
$COMPOSE_CMD up -d portal-frontend

# Vérification finale
echo -e "\n${BLUE}✅ Vérification des services...${NC}"
$COMPOSE_CMD ps

echo -e "\n${GREEN}=========================================="
echo -e "🎉 Installation Phase 1 terminée!"
echo -e "=========================================="
echo ""
echo -e "🌐 Accès au Portal:      https://souverainsuite.local"
echo -e "🔐 Accès à Keycloak:     https://auth.souverainsuite.local"
echo -e "📊 Accès à Traefik:      https://traefik.souverainsuite.local"
echo ""
echo -e "${YELLOW}⚠️  Notes importantes:${NC}"
echo -e "  1. Ajoutez 'souverainsuite.local' dans votre fichier hosts"
echo -e "  2. Configurez Keycloak via l'interface d'admin"
echo -e "  3. Le premier démarrage de Keycloak peut prendre 2-3 minutes"
echo ""
