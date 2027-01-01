#!/bin/bash
# StudyCare Firebase patch script

for file in index.html home.html; do
  if [ ! -f "$file" ]; then
    echo "SKIP: $file not found"
    continue
  fi

  # Backup
  cp "$file" "$file.bak2"

  # 1) line 247 ke neeche firebase-helpers.js add karo (agar already nahi hai)
  if ! grep -q "firebase-helpers.js" "$file"; then
    sed -i 's|<script src="app.js"></script>|<script src="app.js"></script>\n<script type="module" src="firebase-helpers.js"></script>|' "$file"
    echo "PATCH 1 done: $file"
  else
    echo "PATCH 1 already: $file"
  fi

  # 2) naam save ke neeche scSaveUserName add karo
  if ! grep -q "scSaveUserName" "$file"; then
    sed -i 's|setSavedName(name);|setSavedName(name);\n    if (window.scSaveUserName) window.scSaveUserName(name);|' "$file"
    echo "PATCH 2 done: $file"
  else
    echo "PATCH 2 already: $file"
  fi

  # 3) purana abacus visitor counter hatao
  if grep -q "abacus.jasoncameron.dev" "$file"; then
    python3 - "$file" << 'PYEOF'
import sys, re
f = sys.argv[1]
s = open(f).read()
old = re.search(r'<script>\s*\(function \(\) \{\s*var NS.*?</script>', s, re.S)
if old:
    new = '''<script type="module">
  const el = document.getElementById('sc-visitors-num');
  try {
    const count = await window.scGetVisitors();
    el.textContent = count != null ? count.toLocaleString() : '—';
  } catch (e) { el.textContent = '—'; }
</script>'''
    s = s[:old.start()] + new + s[old.end():]
    open(f, 'w').write(s)
    print("PATCH 3 done: " + f)
else:
    print("PATCH 3: abacus script not found in " + f)
PYEOF
  else
    echo "PATCH 3 already: $file"
  fi
done

echo "ALL DONE. Backups: *.bak2"
