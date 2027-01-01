#!/bin/bash
cd ~/English-/eng

echo "=========================================="
echo "🔍 CHAPTER CLICK HANDLER DHUNDO"
echo "=========================================="

echo ""
echo "--- index.html: makePart function ---"
grep -n "function makePart\|makePart =" index.html

echo ""
echo "--- index.html: chapters variable ---"
grep -n "chapters" index.html | head -20

echo ""
echo "--- index.html: onclick handlers ---"
grep -n "onclick" index.html | head -25

echo ""
echo "--- index.html: openChapter / startTest / loadChapter ---"
grep -n "openChapter\|startTest\|loadChapter\|showChapter\|selectChapter" index.html

echo ""
echo "=========================================="
echo "🔍 app.js MEIN KYA HAI (first 5 + last 5 lines)"
echo "=========================================="
head -5 app.js
echo "..."
tail -5 app.js

echo ""
echo "=========================================="
echo "🔍 app.js mein 'function' dhundo"
echo "=========================================="
grep -n "^function \|^const .* = function\|^let .* = function\|=> {" app.js | head -20
