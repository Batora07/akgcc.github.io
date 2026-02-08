#!/usr/bin/env python3
"""
Script pour télécharger les données nécessaires au mode story d'Arknights
Usage: python3 download-story-data.py [en|jp|kr|cn]
"""

import os
import sys
import urllib.request
import json
from pathlib import Path

# Couleurs pour le terminal
class Colors:
    GREEN = '\033[0;32m'
    BLUE = '\033[0;34m'
    RED = '\033[0;31m'
    YELLOW = '\033[1;33m'
    NC = '\033[0m'

def log(message, color=Colors.NC):
    print(f"{color}{message}{Colors.NC}")

# Mapping des langues
LANG_MAP = {
    'en': ('en_US', 'en'),
    'jp': ('ja_JP', 'jp'),
    'kr': ('ko_KR', 'kr'),
    'cn': ('zh_CN', 'cn')
}

# Fichiers Excel nécessaires
EXCEL_FILES = [
    'character_table.json',
    'char_patch_table.json',
    'uniequip_table.json',
    'story_table.json',
    'story_review_meta_table.json',
    'roguelike_topic_table.json',
    'story_review_table.json'
]

def download_file(url, dest_path):
    """Télécharge un fichier"""
    try:
        os.makedirs(os.path.dirname(dest_path), exist_ok=True)
        urllib.request.urlretrieve(url, dest_path)
        return True
    except Exception as e:
        log(f"  ✗ Erreur: {e}", Colors.RED)
        return False

def get_github_dir_contents(repo_path):
    """Récupère la liste des fichiers d'un dossier GitHub"""
    api_url = f"https://api.github.com/repos/ArknightsAssets/ArknightsGamedata/contents/{repo_path}"
    try:
        with urllib.request.urlopen(api_url) as response:
            return json.loads(response.read().decode())
    except Exception as e:
        log(f"Erreur API: {e}", Colors.RED)
        return []

def download_story_recursive(base_url, repo_path, local_base, current_path=""):
    """Télécharge récursivement tous les fichiers story"""
    full_repo_path = f"{repo_path}/gamedata/story/{current_path}".rstrip('/')
    contents = get_github_dir_contents(full_repo_path)
    
    if not contents:
        return
    
    for item in contents:
        name = item['name']
        item_type = item['type']
        
        if item_type == 'dir':
            # C'est un dossier, explorer récursivement
            new_path = f"{current_path}{name}/" if current_path else f"{name}/"
            log(f"  📁 {new_path}", Colors.BLUE)
            download_story_recursive(base_url, repo_path, local_base, new_path)
        elif item_type == 'file':
            # C'est un fichier
            if name.endswith('.txt') or name.endswith('.json'):
                file_path = f"{current_path}{name}"
                url = f"{base_url}/gamedata/story/{file_path}"
                dest = os.path.join(local_base, "gamedata/story", file_path)
                
                print(f"  → {file_path}... ", end='', flush=True)
                if download_file(url, dest):
                    print(f"{Colors.GREEN}✓{Colors.NC}")
                else:
                    print(f"{Colors.RED}✗{Colors.NC}")

def main():
    # Obtenir la langue depuis les arguments
    lang = sys.argv[1] if len(sys.argv) > 1 else 'en'
    
    if lang not in LANG_MAP:
        log(f"Langue non supportée: {lang}", Colors.RED)
        log("Utilisez: en, jp, kr, ou cn", Colors.YELLOW)
        sys.exit(1)
    
    server, repo_path = LANG_MAP[lang]
    base_url = f"https://raw.githubusercontent.com/ArknightsAssets/ArknightsGamedata/master/{repo_path}"
    base_dir = f"gamedata/{server}"
    
    log(f"\n=== Téléchargement des données Story pour {lang.upper()} ({server}) ===\n", Colors.BLUE)
    
    # Créer les dossiers
    os.makedirs(f"{base_dir}/gamedata/excel", exist_ok=True)
    os.makedirs(f"{base_dir}/gamedata/story", exist_ok=True)
    
    # Télécharger les fichiers Excel
    log("📥 Téléchargement des tables Excel...", Colors.GREEN)
    for excel_file in EXCEL_FILES:
        print(f"  → {excel_file}... ", end='', flush=True)
        url = f"{base_url}/gamedata/excel/{excel_file}"
        dest = f"{base_dir}/gamedata/excel/{excel_file}"
        if download_file(url, dest):
            print(f"{Colors.GREEN}✓{Colors.NC}")
        else:
            print(f"{Colors.RED}✗{Colors.NC}")
    
    # Télécharger story_variables.json
    log("\n📥 Téléchargement de story_variables.json...", Colors.GREEN)
    url = f"{base_url}/gamedata/story/story_variables.json"
    dest = f"{base_dir}/gamedata/story/story_variables.json"
    print(f"  → story_variables.json... ", end='', flush=True)
    if download_file(url, dest):
        print(f"{Colors.GREEN}✓{Colors.NC}")
    else:
        print(f"{Colors.RED}✗{Colors.NC}")
    
    # Télécharger tous les fichiers story
    log("\n📥 Téléchargement des fichiers story (cela peut prendre plusieurs minutes)...", Colors.GREEN)
    log("ℹ️  Ce processus va faire de nombreuses requêtes à l'API GitHub", Colors.YELLOW)
    download_story_recursive(base_url, repo_path, base_dir)
    
    log(f"\n=== Téléchargement terminé ! ===", Colors.GREEN)
    log(f"📂 Les données sont dans: {base_dir}/", Colors.BLUE)
    log(f"\n✨ Prochaine étape: Modifier js/util.js pour utiliser les données locales", Colors.YELLOW)

if __name__ == '__main__':
    main()
