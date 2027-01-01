#!/bin/bash
cd ~/English-/eng

echo "=========================================="
echo "🔍 WHERE IS THE APP LOGIC?"
echo "=========================================="

for f in index.html home.html app.js sc_firebase.js chat.js questions.js admin.js; do
    if [ -f "$f" ]; then
        lines=$(wc -l < "$f")
        echo ""
        echo "📄 $f ($lines lines)"
        echo "   addEventListener: $(grep -c 'addEventListener' "$f" 2>/dev/null || echo 0)"
        echo "   onclick:          $(grep -c 'onclick' "$f" 2>/dev/null || echo 0)"
        echo "   openChapter:      $(grep -c 'openChapter' "$f" 2>/dev/null || echo 0)"
        echo "   querySelector:    $(grep -c 'querySelector' "$f" 2>/dev/null || echo 0)"
        echo "   <script src=:     $(grep -c '<script.*src' "$f" 2>/dev/null || echo 0)"
    else
        echo ""
        echo "⚠️  $f MISSING"
    fi
done

echo ""
echo "=========================================="
echo "📜 ALL <script> TAGS IN index.html"
echo "=========================================="
grep -n "<script" index.html 2>/dev/null

echo ""
echo "=========================================="
echo "📜 ALL <script> TAGS IN home.html"
echo "=========================================="
grep -n "<script" home.html 2>/dev/null

echo ""
echo "=========================================="
echo "🎯 CHAPTER BUTTONS IN index.html"
echo "=========================================="
grep -n "chapter-btn\|Chapter 04\|अध्याय" index.html 2>/dev/null | head -10

echo ""
echo "=========================================="
echo "🎯 CHAPTER BUTTONS IN home.html"
echo "=========================================="
grep -n "chapter-btn\|Chapter 04\|अध्याय" home.html 2>/dev/null | head -10
