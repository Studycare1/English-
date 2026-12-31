#!/bin/bash
python3 - << 'PYEOF'
import re
for file in ['eng/index.html', 'eng/home.html']:
    s = open(file).read()
    if 'SC_QUEUE_PUSH = function' in s:
        print('already:', file)
        continue
    marker = '<script src="app.js"></script>'
    if marker not in s:
        print('marker not found:', file)
        continue
    inject = '''<script>
window.SC_QUEUE_PUSH = function(type, data) {
  window.__scQueue = window.__scQueue || [];
  window.__scQueue.push([type, data]);
};
</script>
<script src="app.js"></script>'''
    s = s.replace(marker, inject, 1)
    open(file, 'w').write(s)
    print('patched:', file)
PYEOF
