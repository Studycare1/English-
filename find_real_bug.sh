#!/bin/bash
cd ~/English-/eng

echo "=========================================="
echo "🔍 1. app.js mein questions variable"
echo "=========================================="
grep -n "^let questions\|^const questions\|^var questions\|questions =" app.js | head -5

echo ""
echo "=========================================="
echo "🔍 2. app.js ka last 30 lines (syntax check)"
echo "=========================================="
tail -30 app.js

echo ""
echo "=========================================="
echo "🔍 3. index.html script order (line 280-300)"
echo "=========================================="
sed -n '280,300p' index.html

echo ""
echo "=========================================="
echo "🔍 4. index.html mein studentName / setSavedName"
echo "=========================================="
grep -n "studentName\|setSavedName\|renderUserBadge" index.html | head -20

echo ""
echo "=========================================="
echo "🔍 5. app.js syntax check (node)"
echo "=========================================="
if command -v node &> /dev/null; then
    node --check app.js && echo "✅ app.js syntax OK" || echo "❌ app.js syntax ERROR"
else
    echo "⚠️  node nahi hai — manual check karo"
fi

echo ""
echo "=========================================="
echo "🔍 6. index.html inline script syntax check"
echo "=========================================="
# Extract inline scripts and check
python3 - << 'PYEOF'
import re
with open('index.html', 'r', encoding='utf-8', errors='ignore') as f:
    html = f.read()
scripts = re.findall(r'<script(?:\s+[^>]*)?>(.*?)</script>', html, re.S)
print(f"Total inline scripts: {len(scripts)}")
for i, s in enumerate(scripts):
    if 'let questions' in s or 'const questions' in s:
        print(f"  Script {i}: contains questions declaration!")
    if 'questions.forEach' in s or 'questions.filter' in s:
        print(f"  Script {i}: uses questions variable")
PYEOF
