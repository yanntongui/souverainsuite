#!/bin/bash

# SouverainSuite Health Check Script

echo "🔍 SouverainSuite - Health Check"
echo "=================================="

# Couleurs
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

check_service() {
    local name=$1
    local url=$2
    
    if curl -sf "$url" &> /dev/null; then
        echo -e "${GREEN}✅ $name${NC}"
        return 0
    else
        echo -e "${RED}❌ $name${NC}"
        return 1
    fi
}

echo -e "\n${YELLOW}Services Docker:${NC}"
docker ps --filter "name=souverainsuite" --format "table {{.Names}}\t{{.Status}}"

echo -e "\n${YELLOW}Vérification des endpoints:${NC}"
check_service "Portal" "https://souverainsuite.local" || true
check_service "Keycloak" "https://auth.souverainsuite.local/realms/souverain-suite" || true
check_service "Traefik Dashboard" "https://traefik.souverainsuite.local" || true
check_service "API Backend" "https://api.souverainsuite.local/health" || true

echo -e "\n${YELLOW}Logs récents (Keycloak):${NC}"
docker logs souverainsuite-keycloak --tail 5 2>&1 | grep -E "(Started|ERROR|WARN)" || true

echo ""
