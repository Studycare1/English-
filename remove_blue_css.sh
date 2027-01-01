#!/bin/bash
set -e
cd ~/English-/eng

echo "=========================================="
echo "🔧 BLUE CSS HATAO (line 10-43)"
echo "=========================================="

# Backup
cp index.html "index.html.bak_bluecss_$(date +%Y%m%d_%H%M%S)"
echo "✅ Backup liya"

# Line 10 ke <style> se line 43 ke </style> tak hatao
# Pehle confirm karo
echo ""
echo "--- Line 10-43 (jo hatana hai) ---"
sed -n '10,43p' index.html | head -5
echo "..."
sed -n '10,43p' index.html | tail -5

# Delete lines 10-43
sed -i '10,43d' index.html
echo "✅ Lines 10-43 delete kar diye (blue CSS)"

# Verify
echo ""
echo "--- Ab line 1-20 ---"
sed -n '1,20p' index.html

# Syntax check
node --check app.js && echo "✅ app.js OK" || echo "❌ app.js ERROR"

# Push
git add -A
git commit -m "fix: remove blue CSS block (line 10-43), keep original purple CSS"
git push

echo ""
echo "=========================================="
echo "✅ DONE — 2 min wait karo, phir:"
echo "   https://studycare1.github.io/English-/"
echo "   Ctrl + Shift + R"
echo "=========================================="
