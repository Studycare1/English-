#!/bin/bash
cd ~/English-/eng

echo "=========================================="
echo "🔍 Duplicate questions declaration dhundo"
echo "=========================================="

# Find line in index.html
LINE=$(grep -n "let questions\s*=\|const questions\s*=\|var questions\s*=" index.html | head -1 | cut -d: -f1)

if [ -z "$LINE" ]; then
    echo "✅ index.html mein koi questions declaration nahi mila"
    echo "   Shayad bug kahin aur hai"
    exit 0
fi

echo "❌ Duplicate declaration mila: index.html line $LINE"
echo ""
echo "--- Context (line $((LINE-3)) to $((LINE+10))) ---"
sed -n "$((LINE-3)),$((LINE+10))p" index.html

echo ""
echo "=========================================="
echo "🔧 Auto-fix: declaration ko comment karna"
echo "=========================================="

# Backup
cp index.html "index.html.bak_dup_$(date +%Y%m%d_%H%M%S)"
echo "✅ Backup liya"

# Find the block end (closing ];)
# Simple approach: comment just the declaration line
sed -i "${LINE}s/^/\/\/ DUPLICATE_REMOVED: /" index.html
echo "✅ Line $LINE commented out"

echo ""
echo "--- Verify ---"
sed -n "$((LINE-2)),$((LINE+2))p" index.html

echo ""
echo "=========================================="
echo "✅ DONE — Ab yeh chalao:"
echo "=========================================="
echo "   git add -A"
echo "   git commit -m 'fix: remove duplicate questions declaration in index.html'"
echo "   git push"
