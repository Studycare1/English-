#!/bin/bash
set -e
cd ~/English-/eng

echo "=========================================="
echo "🔧 EXTRA CSS HATAO"
echo "=========================================="

# Backup
cp index.html "index.html.bak_css_$(date +%Y%m%d_%H%M%S)"
echo "✅ Backup liya"

# Line 10 aur 44 ke <style> blocks dekho
echo ""
echo "--- Line 10 ke aas-paas ---"
sed -n '8,20p' index.html

echo ""
echo "--- Line 44 ke aas-paas ---"
sed -n '42,55p' index.html

echo ""
echo "=========================================="
echo "⚠️  MANUAL CHECK KARO"
echo "=========================================="
echo "Upar ke dono <style> blocks dekho."
echo "Jo naya CSS tumne add kiya tha (admin panel, extra colors, etc.)"
echo "woh hatao — manually ya batao kaunsa block hai."
