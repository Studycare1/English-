#!/usr/bin/env python3
"""
StudyCare Error Detector + Auto Fix
Run: python3 ~/English-/eng/error_detector.py
"""

import os
import sys
import requests
from bs4 import BeautifulSoup

URL = "https://studycare1.github.io/English-/eng/"
ROOT = os.path.expanduser("~/English-/eng")

def banner(t):
    print("\n" + "=" * 60)
    print(t)
    print("=" * 60)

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
        if len(files) > 15:
            print(f"      ... +{len(files)-15} more")
        problem = True
    else:
        print("✅ Koi nested eng/ folder nahi")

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
            print(f"   ⚠️ {c} -> nested eng/ mein (MOVE KARNA HAI)")
            problem = True
        else:
            print(f"   ❌ {c} -> kahin nahi mila")

    return problem

def auto_fix():
    banner("🔧 2. AUTO FIX")
    nested = os.path.join(ROOT, "eng")
    if not os.path.isdir(nested):
        print("✅ Fix ki zaroorat nahi")
        return

    import shutil
    moved = 0
    for item in os.listdir(nested):
        src = os.path.join(nested, item)
        dst = os.path.join(ROOT, item)
        if os.path.exists(dst):
            print(f"   ⏭️  Skip (already exists): {item}")
            continue
        shutil.move(src, dst)
        moved += 1
        print(f"   ✅ Moved: {item}")

    try:
        os.rmdir(nested)
        print("✅ Nested eng/ folder hata diya")
    except OSError as e:
        print(f"⚠️  Nested folder delete nahi hua: {e}")

    print(f"\n🎉 Total {moved} files move hue")

def check_live():
    banner("🌐 3. LIVE SITE CHECK")
    try:
        r = requests.get(URL, timeout=15)
        print(f"HTTP Status: {r.status_code}")
        print(f"Content size: {len(r.text)} chars")

        soup = BeautifulSoup(r.text, "html.parser")
        title = soup.title.string if soup.title else "NO TITLE"
        print(f"Title: {title}")

        if "StudyCare" in r.text or "अध्याय" in r.text:
            print("✅ Page load ho raha hai")
        else:
            print("❌ Page content galat — 404 ya wrong file")

        print("\n📜 Scripts check:")
        for s in soup.find_all("script", src=True):
            src = s["src"]
            full = src if src.startswith("http") else URL + src.lstrip("/")
            try:
                sr = requests.get(full, timeout=10)
                icon = "✅" if sr.status_code == 200 else "❌"
                print(f"   {icon} {src} ({sr.status_code})")
            except Exception as e:
                print(f"   ❌ {src} -> {e}")

        print("\n📎 CSS check:")
        for l in soup.find_all("link", rel="stylesheet"):
            href = l.get("href", "")
            full = href if href.startswith("http") else URL + href.lstrip("/")
            try:
                lr = requests.get(full, timeout=10)
                icon = "✅" if lr.status_code == 200 else "❌"
                print(f"   {icon} {href} ({lr.status_code})")
            except Exception as e:
                print(f"   ❌ {href} -> {e}")

        chapters = soup.find_all(string=lambda t: t and "Chapter" in t)
        print(f"\n📚 Chapter text occurrences: {len(chapters)}")

    except Exception as e:
        print(f"❌ Live check fail: {e}")

def check_js_patterns():
    banner("🔍 4. JS PATTERN CHECK (app.js)")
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
        print("   Event delegation use karo — neeche fix diya hai")

    if "fetch(" in js:
        import re
        urls = re.findall(r'fetch\([\'"]([^\'"]+)[\'"]', js)
        print(f"\n   fetch() URLs mile: {urls}")

def print_summary(problem, live_ok):
    banner("🎯 SUMMARY")
    if problem:
        print("❌ PROBLEM: Nested eng/eng folder hai")
        print("   Fix: python3 error_detector.py --fix")
    else:
        print("✅ Structure theek hai")

    if not live_ok:
        print("❌ Live site mein issue hai")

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

📌 GIT PUSH:
   cd ~/English-/eng
   git add -A
   git commit -m "fix: flatten eng/eng"
   git push
""")

if __name__ == "__main__":
    problem = check_structure()
    live_ok = True

    if "--fix" in sys.argv and problem:
        auto_fix()
        print("\n⏳ 2 min wait karo, phir git push karo")

    try:
        check_live()
    except Exception:
        live_ok = False

    check_js_patterns()
    print_summary(problem, live_ok)
