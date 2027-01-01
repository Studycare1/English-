#!/bin/bash
cd ~/English-/eng

echo "===== 1. index.html kahan hai? ====="
find . -name "index.html" -not -path "./.git/*"

echo ""
echo "===== 2. Git remote kya hai? ====="
git remote -v

echo ""
echo "===== 3. Current branch ====="
git branch --show-current

echo ""
echo "===== 4. Git mein index.html tracked hai? ====="
git ls-files | grep -i "index.html"

echo ""
echo "===== 5. Root mein kya-kya hai? ====="
ls -la

echo ""
echo "===== 6. Last commit ====="
git log --oneline -5
