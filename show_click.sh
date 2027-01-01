#!/bin/bash
cd ~/English-/eng

echo "=========================================="
echo "🔍 index.html: makePart + btn.onclick (lines 528-580)"
echo "=========================================="
sed -n '528,580p' index.html

echo ""
echo "=========================================="
echo "🔍 index.html: startQuiz function"
echo "=========================================="
grep -n "function startQuiz\|startQuiz =" index.html
sed -n "$(grep -n 'function startQuiz\|startQuiz =' index.html | head -1 | cut -d: -f1),+30p" index.html

echo ""
echo "=========================================="
echo "🔍 index.html: nameModal / pendingChapter"
echo "=========================================="
grep -n "pendingChapter\|nameModal" index.html
