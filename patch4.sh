#!/bin/bash

python3 - << 'PYEOF'
for file in ['eng/index.html', 'eng/home.html']:
    s = open(file).read()
    changed = False

    # 1) count wala document filter karo + string created_at sort fix
    old_block = """      const arr = [];
      snap.forEach(doc => { arr.push({ id: doc.id, ...doc.data() }); });
      arr.sort((a, b) => {
        const ta = a.created_at?.toMillis?.() || 0;
        const tb = b.created_at?.toMillis?.() || 0;
        return tb - ta;
      });"""

    new_block = """      const arr = [];
      snap.forEach(doc => {
        const d = doc.data();
        // count wala document (visits/english) skip karo
        if (d.count !== undefined && !d.visitor_id && !d.user_name && !d.name) return;
        arr.push({ id: doc.id, ...d });
      });
      arr.sort((a, b) => {
        const ta = a.created_at?.toMillis?.() || (a.created_at ? new Date(a.created_at).getTime() : 0);
        const tb = b.created_at?.toMillis?.() || (b.created_at ? new Date(b.created_at).getTime() : 0);
        return tb - ta;
      });"""

    if old_block in s:
        s = s.replace(old_block, new_block)
        changed = True
        print('visitors filter+sort patched:', file)
    else:
        print('old block NOT found:', file)

    # 2) visitor key ko flexible banao (visitor_id / deviceHash / user_name / name)
    old_key = "const key = h.visitor_id || 'unknown';"
    new_key = "const key = h.visitor_id || h.deviceHash || h.fpVisitorId || h.user_name || h.name || h.id || 'unknown';"
    if old_key in s:
        s = s.replace(old_key, new_key)
        changed = True
        print('visitor key patched:', file)

    # 3) naam display flexible
    old_name = "escapeHtml(v.info.user_name || 'Anonymous')"
    new_name = "escapeHtml(v.info.user_name || v.info.name || 'Anonymous')"
    if old_name in s:
        s = s.replace(old_name, new_name)
        changed = True
        print('visitor name patched:', file)

    # 4) device line add karo agar nahi hai
    old_line = "'👤 Name: ' + escapeHtml(v.info.user_name || v.info.name || 'Anonymous') + '<br>' +"
    new_line = "'👤 Name: ' + escapeHtml(v.info.user_name || v.info.name || 'Anonymous') + '<br>' +\n          deviceLine(d) + '<br>' +"
    if old_line in s and 'deviceLine(d)' not in s[s.find(old_line):s.find(old_line)+200]:
        s = s.replace(old_line, new_line)
        changed = True
        print('deviceLine added:', file)

    if changed:
        open(file, 'w').write(s)
        print('SAVED:', file)
PYEOF
