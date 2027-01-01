#!/bin/bash
cd ~/English-/eng

echo "===== 1. Git status ====="
git status

echo ""
echo "===== 2. Remote branch ====="
git ls-remote origin

echo ""
echo "===== 3. Recent commits (last 10) ====="
git log --oneline -10

echo ""
echo "===== 4. Files in root (tracked) ====="
git ls-files | head -40

echo ""
echo "===== 5. Is eng_backup tracked? ====="
git ls-files | grep -i backup

echo ""
echo "===== 6. Fetch live site ====="
curl -sI "https://studycare1.github.io/English-/eng/" | head -20

echo ""
echo "===== 7. Fetch index.html directly ====="
curl -sI "https://studycare1.github.io/English-/eng/index.html" | head -20
