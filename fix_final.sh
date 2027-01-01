#!/bin/bash
set -e
cd ~/English-/eng

echo "=========================================="
echo "🔧 FIX: questions ko window par attach karo"
echo "=========================================="

# Backup
cp app.js "app.js.bak_fix_$(date +%Y%m%d_%H%M%S)"
echo "✅ Backup liya"

# Check if window.questions already exists
if grep -q "window\.questions" app.js; then
    echo "✅ window.questions already hai — skip"
else
    # Add window.questions = questions; after the closing ];
    # Find the line with "];" that closes questions array
    # Simple: append after line 1967 (before admin section)
    # Better: use python to insert after first "];"
    python3 - << 'PY'
with open('app.js', 'r', encoding='utf-8') as f:
    lines = f.readlines()

# Find first line that is exactly "];" (closes questions array)
insert_at = None
for i, line in enumerate(lines):
    if line.strip() == '];':
        insert_at = i + 1
        break

if insert_at is None:
    print("❌ questions closing ]; nahi mila")
    exit(1)

# Insert window.questions line
lines.insert(insert_at, "\n// ✅ FIX: questions ko window par attach karo (index.html IIFE se accessible)\nwindow.questions = questions;\n")
print(f"✅ Line {insert_at+1} par 'window.questions = questions;' insert kiya")

with open('app.js', 'w', encoding='utf-8') as f:
    f.writelines(lines)
PY
fi

echo ""
echo "=========================================="
echo "🔍 Verify"
echo "=========================================="
grep -n "window.questions" app.js
node --check app.js && echo "✅ app.js syntax OK" || echo "❌ syntax ERROR"

echo ""
echo "=========================================="
echo "✅ DONE — Ab push karo:"
echo "=========================================="
echo "   git add -A"
echo "   git commit -m 'fix: attach questions to window for index.html access'"
echo "   git push"
