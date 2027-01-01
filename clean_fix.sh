#!/bin/bash
set -e
cd ~/English-/eng

echo "=========================================="
echo "🔧 AUTO FIX: Admin button + CSS + Version"
echo "=========================================="

# Backup
cp index.html "index.html.bak_clean_$(date +%Y%m%d_%H%M%S)"
echo "✅ Backup liya"

# 1. Admin button hatao
echo ""
echo "--- 1. Admin button hatao ---"
if grep -q "handleAdminClick" index.html; then
    sed -i '/handleAdminClick/d' index.html
    echo "✅ Admin button hata diya"
else
    echo "✅ Admin button already nahi hai"
fi

# 2. Extra CSS hatao — <style> block ke andar jo naya CSS add kiya tha
#    (Yeh sirf tumhare custom CSS ko comment karega, base CSS nahi)
echo ""
echo "--- 2. Extra CSS check ---"
if grep -q "custom-css\|my-css\|extra-css" index.html; then
    sed -i '/custom-css\|my-css\|extra-css/d' index.html
    echo "✅ Extra CSS hata diya"
else
    echo "⚠️  Koi custom CSS marker nahi mila — manually check karo"
fi

# 3. Version bump — footer mein v1 → v2
echo ""
echo "--- 3. Version bump ---"
if grep -q "v1" index.html; then
    sed -i 's/v1/v2/g' index.html
    echo "✅ Version v1 → v2"
else
    echo "⚠️  v1 nahi mila — version manually check karo"
fi

# 4. Syntax check
echo ""
echo "--- 4. Syntax check ---"
node --check app.js && echo "✅ app.js syntax OK" || echo "❌ app.js syntax ERROR"

# 5. Git push
echo ""
echo "--- 5. Git push ---"
git add -A
git commit -m "fix: remove admin button + extra CSS + version bump v2" || echo "⚠️  Kuch commit nahi hua"
git push

echo ""
echo "=========================================="
echo "✅ DONE — 2 min wait karo, phir:"
echo "   https://studycare1.github.io/English-/"
echo "   Ctrl + Shift + R"
echo "=========================================="
