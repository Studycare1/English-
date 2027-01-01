#!/bin/bash
cd ~/English-/eng

echo "=========================================="
echo "🔍 index.html mein 'questions' word"
echo "=========================================="
grep -n "questions" index.html | head -40

echo ""
echo "=========================================="
echo "🔍 index.html mein 'questions =' assignment"
echo "=========================================="
grep -n "questions\s*=" index.html | grep -v "questionsContainer" | head -20

echo ""
echo "=========================================="
echo "🔍 app.js mein questions declaration"
echo "=========================================="
grep -n "^let questions\|^const questions\|^var questions" app.js

echo ""
echo "=========================================="
echo "🔍 app.js mein questions.length (data check)"
echo "=========================================="
grep -n "questions.length\|questions\[" app.js | head -5

echo ""
echo "=========================================="
echo "🔍 app.js syntax check (node)"
echo "=========================================="
node --check app.js && echo "✅ OK" || echo "❌ ERROR"

echo ""
echo "=========================================="
echo "🔍 index.html inline script 5 (line ~287+)"
echo "=========================================="
sed -n '287,330p' index.html
