#!/bin/bash

python3 - << 'PYEOF'
import re

files = ['eng/index.html', 'eng/home.html']

for file in files:
    s = open(file).read()
    changed = False

    # 1) renderHistory ko Firebase se connect karo
    old_rh = '''  async function renderHistory() {
    const list = loadHistory();
    if (currentTab === 'users') renderUsers(list);
    else if (currentTab === 'tests') renderTests(list);
    else await renderVisitors(list);
  }'''

    new_rh = '''  async function renderHistory() {
    const list = loadHistory();
    if (currentTab === 'users') {
      const fbUsers = window.scGetUsers ? await window.scGetUsers() : [];
      renderUsersFB(fbUsers, list);
    } else if (currentTab === 'tests') {
      const fbTests = window.scGetTests ? await window.scGetTests() : [];
      renderTestsFB(fbTests, list);
    } else {
      await renderVisitors(list);
    }
  }'''

    if old_rh in s:
        s = s.replace(old_rh, new_rh)
        changed = True
        print('renderHistory patched:', file)
    else:
        print('renderHistory NOT found (already patched?):', file)

    # 2) renderUsersFB aur renderTestsFB add karo (agar nahi hai)
    if 'function renderUsersFB' not in s:
        fb_funcs = '''
  function renderUsersFB(fbUsers, localList) {
    const users = {};
    fbUsers.forEach(u => {
      const name = u.name || 'अज्ञात';
      if (!users[name]) users[name] = { tests: 0, sumPct: 0, devices: new Set(), last: u };
      users[name].tests++;
      if (u.pct != null) users[name].sumPct += u.pct;
      if (u.deviceHash) users[name].devices.add(u.deviceHash);
      users[name].last = u;
    });
    if (Object.keys(users).length === 0) { renderUsers(localList); return; }
    const userNames = Object.keys(users).sort((a, b) => users[b].tests - users[a].tests);
    let html = '<div class="history-summary">👥 Total Users: ' + userNames.length +
               ' | 📝 Total Tests: ' + fbUsers.length + '</div>';
    html += '<h3 style="font-size:15px;color:#764ba2;margin:10px 0 8px">👤 Users (click to view full detail)</h3>';
    userNames.forEach(name => {
      const u = users[name];
      const avg = u.tests ? Math.round(u.sumPct / u.tests) : 0;
      const d = u.last.device || {};
      html += '<div class="user-card" data-name="' + escapeHtml(name) + '">' +
        '<div><div class="u-name">👤 ' + escapeHtml(name) + '</div>' +
        '<div class="u-meta">📱 ' + escapeHtml(d.model || '-') + ' | ' + escapeHtml(d.os || '-') + '</div>' +
        '<div class="u-meta">Devices: ' + u.devices.size + ' | Last: ' + escapeHtml(u.last.time || '-') + '</div></div>' +
        '<div class="u-stats">' + u.tests + ' tests<br><b>' + avg + '%</b> avg</div></div>';
    });
    historyContent.innerHTML = html;
    historyContent.querySelectorAll('.user-card').forEach(el => {
      el.onclick = () => showUserDetail(el.dataset.name);
    });
  }

  function renderTestsFB(fbTests, localList) {
    if (!fbTests.length) { renderTests(localList); return; }
    const avgPct = Math.round(fbTests.reduce((s, h) => s + (h.pct || 0), 0) / fbTests.length);
    let html = '<div class="history-summary">📝 Total Tests: ' + fbTests.length + ' | औसत स्कोर: ' + avgPct + '%</div>';
    fbTests.slice(0, 100).forEach((h, i) => {
      html += '<div class="history-item">' +
        '<b>' + (i + 1) + '.</b> 👤 <b>' + escapeHtml(h.name || 'अज्ञात') + '</b> — ' + escapeHtml(h.chapter || '-') + '<br>' +
        'स्कोर: <b>' + (h.score ?? '-') + '/' + (h.total ?? '-') + '</b> (' + (h.pct ?? 0) + '%)<br>' +
        '<span style="color:#888;font-size:12px">🕒 ' + escapeHtml(h.time || '-') + '</span>' +
        '</div>';
    });
    historyContent.innerHTML = html;
  }

'''
        # renderHistory ke just pehle daalo
        marker = '  async function renderHistory() {'
        if marker in s:
            s = s.replace(marker, fb_funcs + marker, 1)
            changed = True
            print('renderUsersFB/TestsFB added:', file)
        else:
            print('renderHistory marker NOT found for funcs:', file)
    else:
        print('renderUsersFB already present:', file)

    # 3) registerVisitor mein logVisit add karo
    if "SC_QUEUE_PUSH('logVisit'" not in s:
        old_vis = "saveHistory(list);"
        # registerVisitor ke andar wala saveHistory(list) — pehla occurrence dhundo
        idx = s.find('function registerVisitor()')
        if idx != -1:
            vis_section = s[idx:idx+3000]
            if old_vis in vis_section:
                new_vis = """saveHistory(list);
        window.SC_QUEUE_PUSH && window.SC_QUEUE_PUSH('logVisit', {
          name: getSavedName() || 'Visitor',
          visitor_id: info.deviceHash || info.fpVisitorId || 'unknown',
          deviceHash: info.deviceHash,
          ip: info.ip,
          page: location.pathname,
          device: info,
          created_at: new Date().toISOString()
        });"""
                vis_section_new = vis_section.replace(old_vis, new_vis, 1)
                s = s[:idx] + vis_section_new + s[idx+3000:]
                changed = True
                print('logVisit added:', file)
            else:
                print('saveHistory not found in registerVisitor:', file)
        else:
            print('registerVisitor not found:', file)
    else:
        print('logVisit already present:', file)

    # 4) renderVisitors created_at fix
    old_time = "const timeStr = v.info.created_at?.toDate ? new Date(v.info.created_at.toDate()).toLocaleString('hi-IN') : '-';"
    new_time = """const timeStr = v.info.created_at
          ? (v.info.created_at.toDate ? new Date(v.info.created_at.toDate()).toLocaleString('hi-IN') : new Date(v.info.created_at).toLocaleString('hi-IN'))
          : '-';"""
    if old_time in s:
        s = s.replace(old_time, new_time)
        changed = True
        print('created_at fix:', file)

    if changed:
        open(file, 'w').write(s)
        print('SAVED:', file)
PYEOF
