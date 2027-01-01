#!/bin/bash
set -e
cd ~/English-/eng

echo "=========================================="
echo "🔧 CSS FIX: Blue hatao, Purple rakho"
echo "=========================================="

# Backup
cp index.html "index.html.bak_cssfix_$(date +%Y%m%d_%H%M%S)"
echo "✅ Backup liya"

# Blue CSS lines dhundo (e0f2fe, bae6fd, 7dd3fc, 0284c7)
echo ""
echo "--- Blue CSS lines ---"
grep -n "e0f2fe\|bae6fd\|7dd3fc\|0284c7\|075985" index.html | head -20

# Blue CSS block ko comment karo (line 10-43 ke beech)
# Pehle confirm karo ki blue CSS line 10-43 mein hai
echo ""
echo "--- Line 10-50 ---"
sed -n '10,50p' index.html | head -10

# Blue CSS lines ko comment karo (// nahi, CSS mein /* */ use karo)
# Simple: jo lines blue colors contain karti hain, unko /* */ se wrap karo
python3 - << 'PY'
with open('index.html', 'r', encoding='utf-8') as f:
    lines = f.readlines()

# Blue CSS markers
blue_markers = ['e0f2fe', 'bae6fd', '7dd3fc', '0284c7', '075985']

# Find blue CSS lines (within style block)
in_style = False
blue_start = None
blue_end = None

for i, line in enumerate(lines):
    if '<style>' in line:
        in_style = True
    if '</style>' in line:
        in_style = False
        break
    if in_style and any(m in line for m in blue_markers):
        if blue_start is None:
            blue_start = i
        blue_end = i

if blue_start is not None:
    # Comment out blue CSS block
    lines.insert(blue_end + 1, '*/ /* BLUE CSS REMOVED */\n')
    lines.insert(blue_start, '/* BLUE CSS REMOVED\n')
    print(f"✅ Blue CSS commented: lines {blue_start+1}-{blue_end+1}")
else:
    print("⚠️  Blue CSS markers nahi mile")

with open('index.html', 'w', encoding='utf-8') as f:
    f.writelines(lines)
PY

# Syntax check
node --check app.js && echo "✅ app.js OK" || echo "❌ app.js ERROR"

# Push
git add -A
git commit -m "fix: comment out blue CSS, keep original purple theme"
git push

echo ""
echo "=========================================="
echo "✅ DONE — 2 min wait karo, phir:"
echo "   https://studycare1.github.io/English-/"
echo "   Ctrl + Shift + R"
echo "=========================================="
