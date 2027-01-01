#!/bin/bash
cd ~/English-/eng

echo "===== CSS files dhundo ====="
ls -la *.css 2>/dev/null || echo "Koi .css file nahi"

echo ""
echo "===== index.html mein CSS links ====="
grep -n "\.css" index.html

echo ""
echo "===== <style> blocks ====="
grep -n "<style" index.html
