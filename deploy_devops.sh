#!/bin/bash
# ============================================================
# Script de déploiement automatique GitHub via SSH
# Projet  : DevOps
# Auteur  : Khalid Pro
# ============================================================

set -e

# === Variables ===
GIT_USER="khalidPro2025"
REPO_NAME="devops"
SSH_KEY_PATH="$HOME/.ssh/id_ed25519"
SSH_PUB_KEY="$HOME/.ssh/id_ed25519.pub"
REMOTE_URL="git@github.com:${GIT_USER}/${REPO_NAME}.git"
BRANCH="main"

echo ""
echo "[INIT] Déploiement automatique de $REPO_NAME vers GitHub..."
echo "================================================================"

# === Étape 1 : Création du dossier SSH si nécessaire ===
mkdir -p "$HOME/.ssh"
chmod 700 "$HOME/.ssh"

# === Étape 2 : Vérification de la clé SSH ===
if [ ! -f "$SSH_KEY_PATH" ]; then
    echo "[SSH] Clé SSH non trouvée, création d'une nouvelle clé..."
    ssh-keygen -t ed25519 -C "$GIT_USER@github.com" -f "$SSH_KEY_PATH" -N ""
fi

# === Étape 3 : Démarrage de l'agent SSH et ajout de la clé ===
echo "[SSH] Chargement de la clé SSH dans l'agent..."
eval "$(ssh-agent -s)" >/dev/null
ssh-add "$SSH_KEY_PATH"

# === Étape 4 : Test de connexion SSH à GitHub ===
echo "[TEST] Vérification de la connexion SSH à GitHub..."
SSH_TEST_OUTPUT=$(ssh -T git@github.com 2>&1 || true)

if echo "$SSH_TEST_OUTPUT" | grep -q "Hi $GIT_USER!"; then
    echo "[SSH] Authentification GitHub OK."
elif echo "$SSH_TEST_OUTPUT" | grep -q "successfully authenticated"; then
    echo "[SSH] Authentification GitHub OK."
else
    echo "[SSH] Connexion échouée ! Copie ta clé publique dans GitHub :"
    echo "-------------------------------------------------"
    cat "$SSH_PUB_KEY"
    echo "-------------------------------------------------"
    echo "Lien : https://github.com/settings/keys"
    exit 1
fi

# === Étape 5 : Initialisation du dépôt local si nécessaire ===
if [ ! -d ".git" ]; then
    echo "[GIT] Initialisation d'un dépôt Git..."
    git init
    git branch -M $BRANCH
fi

# === Étape 6 : Configuration du remote ===
echo "[GIT] Configuration du remote origin..."
git remote remove origin 2>/dev/null || true
git remote add origin "$REMOTE_URL"

# === Étape 7 : Ajout et commit des fichiers ===
echo "[GIT] Ajout des fichiers..."
git add .

if git diff-index --quiet HEAD --; then
    echo "[GIT] Aucun changement à commit."
else
    COMMIT_MSG="Deploy DevOps - $(date '+%Y-%m-%d %H:%M:%S')"
    echo "[GIT] Commit : $COMMIT_MSG"
    git commit -m "$COMMIT_MSG"
fi

# === Étape 8 : Push vers GitHub ===
echo "[GIT] Push vers GitHub..."
git push -u origin "$BRANCH"

echo ""
echo "================================================================"
echo "Déploiement $REPO_NAME terminé avec succès."
echo "URL GitHub : https://github.com/${GIT_USER}/${REPO_NAME}"
echo "Clé SSH : $(basename "$SSH_KEY_PATH")"
echo "Date : $(date)"
echo "================================================================"
