#!/usr/bin/env bash
set -e
REPO_NAME="pico-ops"
git init -q
git add README.md config.json code.py setup.sh deploy.sh lib .gitignore
git commit -m "Release PicoOps: Multi-OS Pocket Admin Tool with libraries & scripts"
git branch -M main

if command -v gh &> /dev/null && gh auth status &> /dev/null; then
    gh repo create "$REPO_NAME" --public --source=. --remote=origin --push
    echo "[SUCCESS] Published $REPO_NAME to GitHub!"
else
    read -p "Paste your GitHub repository URL: " REPO_URL
    if [ -n "$REPO_URL" ]; then
        git remote add origin "$REPO_URL"
        git push -u origin main
        echo "[SUCCESS] Pushed to $REPO_URL!"
    fi
fi
