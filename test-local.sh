#!/bin/bash

# Test automatique pour vérifier que les données locales fonctionnent

echo "================================================"
echo "  TEST DES DONNEES LOCALES"
echo "================================================"
echo ""

# Couleurs
GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
SERVER="http://localhost:8000"

echo -e "${BLUE}1. Verification de la configuration...${NC}"
USE_LOCAL=$(grep "const USE_LOCAL_DATA" js/util.js | grep -o "true\|false")
if [ "$USE_LOCAL" = "true" ]; then
    echo -e "   ${GREEN}✓${NC} USE_LOCAL_DATA = true"
else
    echo -e "   ${RED}✗${NC} USE_LOCAL_DATA = false (PROBLEME!)"
    exit 1
fi

echo ""
echo -e "${BLUE}2. Test du serveur HTTP...${NC}"
if curl -s -o /dev/null -w "%{http_code}" "$SERVER" | grep -q "200"; then
    echo -e "   ${GREEN}✓${NC} Serveur actif sur $SERVER"
else
    echo -e "   ${RED}✗${NC} Serveur non accessible"
    exit 1
fi

echo ""
echo -e "${BLUE}3. Test d'acces aux fichiers de donnees locales...${NC}"

FILES=(
    "gamedata/en_US/gamedata/excel/story_table.json"
    "gamedata/en_US/gamedata/excel/character_table.json"
    "gamedata/en_US/gamedata/story/story_variables.json"
)

SUCCESS=0
TOTAL=${#FILES[@]}

for file in "${FILES[@]}"; do
    STATUS=$(curl -s -o /dev/null -w "%{http_code}" "$SERVER/$file")
    if [ "$STATUS" = "200" ]; then
        echo -e "   ${GREEN}✓${NC} $file"
        ((SUCCESS++))
    else
        echo -e "   ${RED}✗${NC} $file (HTTP $STATUS)"
    fi
done

echo ""
echo "================================================"
if [ $SUCCESS -eq $TOTAL ]; then
    echo -e "${GREEN}✓ TOUS LES TESTS REUSSIS ($SUCCESS/$TOTAL)${NC}"
    echo ""
    echo "Les donnees locales sont correctement configurees!"
    echo ""
    echo "Ouvrez maintenant votre navigateur sur:"
    echo "  → $SERVER/test-local-data.html"
    echo "  → $SERVER/story/"
    echo ""
    echo "Et verifiez dans la console (F12) que:"
    echo "  - Loading from: LOCAL"
    echo "  - Les URLs commencent par /gamedata/"
else
    echo -e "${RED}✗ ECHEC ($SUCCESS/$TOTAL tests reussis)${NC}"
    exit 1
fi
echo "================================================"
