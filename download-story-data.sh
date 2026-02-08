#!/bin/bash

# Script pour télécharger les données du mode story
# Usage: ./download-story-data.sh [en|jp|kr|cn]

# Couleurs pour les messages
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Paramètre optionnel pour la langue (par défaut: en)
LANG="${1:-en}"

# Mapping des langues
case $LANG in
  en)
    SERVER="en_US"
    REPO_PATH="en"
    ;;
  jp)
    SERVER="ja_JP"
    REPO_PATH="jp"
    ;;
  kr)
    SERVER="ko_KR"
    REPO_PATH="kr"
    ;;
  cn)
    SERVER="zh_CN"
    REPO_PATH="cn"
    ;;
  *)
    echo -e "${RED}Langue non supportée. Utilisez: en, jp, kr, ou cn${NC}"
    exit 1
    ;;
esac

BASE_URL="https://raw.githubusercontent.com/ArknightsAssets/ArknightsGamedata/master/${REPO_PATH}"
BASE_DIR="gamedata/${SERVER}"

echo -e "${BLUE}=== Téléchargement des données Story pour ${LANG} (${SERVER}) ===${NC}"

# Créer les dossiers nécessaires
mkdir -p "${BASE_DIR}/gamedata/excel"
mkdir -p "${BASE_DIR}/gamedata/story"

# Liste des fichiers Excel à télécharger
EXCEL_FILES=(
  "character_table.json"
  "char_patch_table.json"
  "uniequip_table.json"
  "story_table.json"
  "story_review_meta_table.json"
  "roguelike_topic_table.json"
  "story_review_table.json"
)

# Télécharger les fichiers Excel
echo -e "${GREEN}Téléchargement des tables Excel...${NC}"
for file in "${EXCEL_FILES[@]}"; do
  echo "  - ${file}"
  curl -sL "${BASE_URL}/gamedata/excel/${file}" -o "${BASE_DIR}/gamedata/excel/${file}"
  if [ $? -eq 0 ]; then
    echo -e "    ${GREEN}✓${NC}"
  else
    echo -e "    ${RED}✗ Erreur${NC}"
  fi
done

# Télécharger story_variables.json
echo -e "${GREEN}Téléchargement de story_variables.json...${NC}"
curl -sL "${BASE_URL}/gamedata/story/story_variables.json" -o "${BASE_DIR}/gamedata/story/story_variables.json"
if [ $? -eq 0 ]; then
  echo -e "  ${GREEN}✓${NC}"
else
  echo -e "  ${RED}✗ Erreur${NC}"
fi

# Fonction pour télécharger récursivement les fichiers story
download_story_files() {
  local path=$1
  local url="${BASE_URL}/gamedata/story/${path}"
  
  echo -e "${GREEN}Scan du dossier: ${path}${NC}"
  
  # Récupérer la liste des fichiers via l'API GitHub
  local api_url="https://api.github.com/repos/ArknightsAssets/ArknightsGamedata/contents/${REPO_PATH}/gamedata/story/${path}"
  
  # Télécharger la liste des fichiers
  local files=$(curl -sL "$api_url" 2>/dev/null)
  
  if [ $? -ne 0 ] || [ -z "$files" ]; then
    echo -e "${RED}Erreur lors de la récupération de la liste${NC}"
    return
  fi
  
  # Parser et télécharger chaque fichier
  echo "$files" | grep -o '"name":"[^"]*"' | sed 's/"name":"//;s/"//' | while read -r item; do
    local item_path="${path}${item}"
    
    # Vérifier si c'est un dossier ou un fichier
    local is_dir=$(echo "$files" | grep "\"name\":\"$item\"" -A 5 | grep '"type":"dir"')
    
    if [ -n "$is_dir" ]; then
      # C'est un dossier, créer et explorer récursivement
      mkdir -p "${BASE_DIR}/gamedata/story/${item_path}/"
      download_story_files "${item_path}/"
    else
      # C'est un fichier, télécharger
      if [[ "$item" == *.txt ]] || [[ "$item" == *.json ]]; then
        echo "  → ${item_path}"
        mkdir -p "$(dirname "${BASE_DIR}/gamedata/story/${item_path}")"
        curl -sL "${BASE_URL}/gamedata/story/${item_path}" -o "${BASE_DIR}/gamedata/story/${item_path}"
      fi
    fi
  done
}

# Télécharger tous les fichiers story
echo -e "${BLUE}Téléchargement des fichiers story (cela peut prendre du temps)...${NC}"
download_story_files ""

echo -e "${GREEN}=== Téléchargement terminé ! ===${NC}"
echo -e "${BLUE}Les données sont dans: ${BASE_DIR}/${NC}"
echo ""
echo -e "${GREEN}Prochaines étapes :${NC}"
echo "1. Modifiez js/util.js pour utiliser les données locales"
echo "2. Relancez le serveur HTTP"
