#!/bin/bash
cd ~/English-/eng

echo "========== INDEX.HTML FULL SCRIPT SECTION =========="
sed -n '287,700p' index.html

echo ""
echo "========== APP.JS STRUCTURE (first 20 + last 50) =========="
head -20 app.js
echo "......"
tail -50 app.js

echo ""
echo "========== APP.JS: all top-level declarations =========="
grep -n "^let \|^const \|^var \|^function \|^async function " app.js

echo ""
echo "========== APP.JS: line 1-10 =========="
sed -n '1,10p' app.js

echo ""
echo "========== APP.JS: closing brackets check =========="
python3 - << 'PY'
with open('app.js') as f:
    js = f.read()
print("Total length:", len(js))
print("Open {:", js.count('{'), "Close }:", js.count('}'))
print("Open [:", js.count('['), "Close ]:", js.count(']'))
print("Open (:", js.count('('), "Close ):", js.count(')'))
print("Last 100 chars:", repr(js[-100:]))
PY

echo ""
echo "========== QUESTIONS COUNT IN APP.JS =========="
python3 - << 'PY'
import re
with open('app.js') as f:
    js = f.read()
m = re.search(r'let questions = \[(.*?)\];', js, re.S)
if m:
    body = m.group(1)
    print("Questions block found, length:", len(body))
    print("id: count:", body.count('id:'))
else:
    print("❌ questions block NOT found")
PY
