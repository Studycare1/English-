#!/usr/bin/env python3
"""
StudyCare Error Detector — Pure stdlib (no bs4 needed)
Run: python3 ~/English-/eng/error_detector.py
"""

import os
import sys
import re
import urllib.request
import urllib.error

URL = "https://studycare1.github.io/English-/eng/"
ROOT = os.path.expanduser("~/English-/eng")

def banner(t):
    print("\n" + "=" * 60)
    print(t)
    print("=" * 60)

def fetch(url, timeout=15):
    req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
    try:
        with urllib.request.urlopen(req, timeout=timeout) as r:
            return r.status, r.read().decode("utf-8", errors="ignore")
    except urllib.error.HTTPError as e:
        return e.code, ""
    except Exception as e:
        return None, str(e)

def check_structure():
    banner("📁 1. FILE STRUCTURE CHECK")
    if not os.path.exists(ROOT):
        print(f"❌ Folder nahi mila: {ROOT}")
        return False

    nested = os.path.join(ROOT, "eng")
    problem = False

    if os.path.isdir(nested):
        files = os.listdir(nested)
        print(f"⚠️  NESTED FOLDER MILA: {nested}")
        print(f"    {len(files)} files andar hain:")
        for f in files[:15]:
            print(f"      - {f}")
        problem = True
    else:
        print("✅ Koi nested eng/ folder nahi — structure theek")

    root_files = os.listdir(ROOT)
    print(f"\n📄 Root mein {len(root_files)} files:")
    for f in root_files:
        print(f"   - {f}")

    critical = ["index.html", "app.js", "home.html", "questions.js"]
    print("\n🔑 Critical files:")
    for c in critical:
        in_root = os.path.exists(os.path.join(ROOT, c))
        in_nested = os.path.exists(os.path.join(ROOT, "eng", c))
        if in_root:
            print(f"   ✅ {c} -> root mein")
        elif in_nested:
            print(f"   ⚠️ {c} -> nested eng/ mein")
            problem = True
        else:
            print(f"   ❌ {c} -> kahin nahi mila")

    return problem

def check_live():
    banner("🌐 2. LIVE SITE CHECK")
    status, html = fetch(URL)
    if status is None:
        print(f"❌ Site reachable nahi: {html}")
        return False

    print(f"HTTP Status: {status}")
    print(f"Content size: {len(html)} chars")

    # Title extract
    m = re.search(r"<title[^>]*>(.*?)</title>", html, re.I | re.S)
    title = m.group(1).strip() if m else "NO TITLE"
    print(f"Title: {title}")

    if "StudyCare" in html or "अध्याय" in html:
        print("✅ Page load ho raha hai")
    else:
        print("❌ Page content galat — 404 ya wrong file")

    # Scripts
    print("\n📜 Scripts check:")
    scripts = re.findall(r'<script[^>]+src=["\']([^"\']+)["\']', html, re.I)
    for src in scripts:
        full = src if src.startswith("http") else URL + src.lstrip("/")
        st, _ = fetch(full, timeout=10)
        icon = "✅" if st == 200 else "❌"
        print(f"   {icon} {src} ({st})")

    # CSS
    print("\n📎 CSS check:")
    css = re.findall(r'<link[^>]+href=["\']([^"\']+\.css[^"\']*)["\']', html, re.I)
    for href in css:
        full = href if href.startswith("http") else URL + href.lstrip("/")
        st, _ = fetch(full, timeout=10)
        icon = "✅" if st == 200 else "❌"
        print(f"   {icon} {href} ({st})")

    # Chapter text
    chapters = re.findall(r"Chapter\s+\d+", html)
    print(f"\n📚 Chapter text occurrences: {len(chapters)}")

    return status == 200

def check_js():
    banner("🔍 3. JS PATTERN CHECK (app.js)")
    app = os.path.join(ROOT, "app.js")
    if not os.path.exists(app):
        print("⚠️  app.js nahi mila — skip")
        return

    with open(app, "r", encoding="utf-8", errors="ignore") as f:
        js = f.read()

    patterns = {
        "addEventListener": "Event listener use ho raha hai",
        "onclick": "Inline onclick use ho raha hai",
        "localStorage": "localStorage use ho raha hai",
        "fetch(": "fetch() use ho raha hai",
        "querySelectorAll": "querySelectorAll use ho raha hai",
    }
    for p, desc in patterns.items():
        print(f"   {'✅' if p in js else '❌'} {p} -> {desc}")

    if "querySelectorAll" in js and "addEventListener" not in js:
        print("\n⚠️  WARNING: querySelectorAll hai lekin addEventListener nahi")
        print("   Event delegation use karo (neeche fix diya hai)")

    if "fetch(" in js:
        urls = re.findall(r'fetch\([\'"]([^\'"]+)[\'"]', js)
        print(f"\n   fetch() URLs: {urls}")
        for u in urls:
            full = u if u.startswith("http") else URL + u.lstrip("/")
            st, _ = fetch(full, timeout=10)
            icon = "✅" if st == 200 else "❌"
            print(f"      {icon} {u} ({st})")

def print_summary(problem, live_ok):
    banner("🎯 SUMMARY")
    if problem:
        print("❌ PROBLEM: Nested eng/eng folder hai")
        print("   Fix: mv eng/* . && rmdir eng")
    else:
        print("✅ Structure theek hai")

    if not live_ok:
        print("❌ Live site mein issue hai")
    else:
        print("✅ Live site OK")

    print("""
📌 AGAR CLICK NAHI HOTA:
   1. F12 -> Console -> chapter click karo
   2. Red error copy karo
   3. app.js mein yeh pattern dhundo:

   ❌ PURANA (click kaam nahi karega):
      document.querySelectorAll('.chapter-btn').forEach(...)

   ✅ NAYA (event delegation):
      document.addEventListener('click', (e) => {
          const btn = e.target.closest('.chapter-btn');
          if (!btn) return;
          openChapter(btn.dataset.chapter);
      });

📌 GIT PUSH (agar change kiya):
   cd ~/English-/eng
   git add -A
   git commit -m "fix: ..."
   git push
""")

if __name__ == "__main__":
    problem = check_structure()
    live_ok = check_live()
    check_js()
    print_summary(problem, live_ok)
