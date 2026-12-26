#!/usr/bin/env bash
set -euo pipefail

rm -rf _site
mkdir -p _site

PROJECTS=(
  "floating-flower-garden"
  "gypsophila-golden"
  "christmas-tree-sentences"
  "i-miss-you-universe"
  "love-words-flower"
  "love-heart-td"
  "particle-rose-bouquet"
  "code-sakura"
  "one-tree-four-seasons"
)

for proj in "${PROJECTS[@]}"; do
  if [ ! -d "$proj" ]; then
    echo "Skipping missing folder: $proj"
    continue
  fi

  echo "=== Building $proj ==="
  mkdir -p "_site/$proj"

  if [ -f "$proj/package.json" ]; then
    HAS_BUILD=$(node -e "const p=require('./$proj/package.json'); console.log(p.scripts && p.scripts.build ? 'yes' : 'no')")
    HAS_VITE=$(node -e "const p=require('./$proj/package.json'); const d={...(p.dependencies||{}),...(p.devDependencies||{})}; console.log(d.vite ? 'yes' : 'no')")

    if [ "$HAS_BUILD" = "yes" ]; then
      (
        cd "$proj"
        npm install --legacy-peer-deps --no-audit --no-fund
        if [ "$HAS_VITE" = "yes" ]; then
          npx vite build --base="/$proj/"
        else
          npm run build
        fi
      )
      if [ -d "$proj/dist" ]; then
        cp -r "$proj/dist/." "_site/$proj/"
      elif [ -d "$proj/build" ]; then
        cp -r "$proj/build/." "_site/$proj/"
      else
        cp -r "$proj/." "_site/$proj/"
      fi
    else
      cp -r "$proj/." "_site/$proj/"
    fi
  else
    cp -r "$proj/." "_site/$proj/"
  fi

  rm -rf "_site/$proj/node_modules"
done

# code-sakura ke liye direct folder URL support
if [ -f "_site/code-sakura/code-sakura.html" ] && [ ! -f "_site/code-sakura/index.html" ]; then
  cp "_site/code-sakura/code-sakura.html" "_site/code-sakura/index.html"
fi

# Sabhi built projects me @arpita_techai branding ko MAGMA se replace karein
node -e '
const fs = require("fs");
const path = require("path");
const exts = new Set([".html", ".htm", ".js", ".mjs", ".cjs", ".css", ".svg", ".json", ".txt"]);

function walk(dir) {
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) {
      walk(full);
    } else if (exts.has(path.extname(entry.name).toLowerCase())) {
      const content = fs.readFileSync(full, "utf8");
      const updated = content
        .replace(/@?arpita[._\-\s]*techai/gi, "MAGMA")
        .replace(/@?arpita[._\-\s]*tech/gi, "MAGMA")
        .replace(/arpita/gi, "MAGMA");
      if (updated !== content) {
        fs.writeFileSync(full, updated, "utf8");
        console.log("Updated branding in:", full);
      }
    }
  }
}

walk("_site");
'

# Root Gallery Page generate karein (MAGMA branding ke saath)
cat << 'EOF' > _site/index.html
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>MAGMA</title>
  <style>
    body { font-family: system-ui, sans-serif; background: #0f172a; color: #f8fafc; padding: 32px; margin: 0; }
    h1 { text-align: center; margin-bottom: 24px; letter-spacing: 2px; }
    .grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(220px, 1fr)); gap: 16px; max-width: 1000px; margin: auto; }
    a { display: block; padding: 18px; background: #1e293b; color: #38bdf8; text-decoration: none; border-radius: 10px; font-weight: 600; text-align: center; transition: 0.2s; }
    a:hover { background: #334155; transform: translateY(-2px); }
    footer { text-align: center; margin-top: 32px; color: #94a3b8; font-size: 14px; }
  </style>
</head>
<body>
  <h1>MAGMA</h1>
  <div class="grid">
    <a href="./floating-flower-garden/">Floating Flower Garden</a>
    <a href="./gypsophila-golden/">Gypsophila Golden</a>
    <a href="./christmas-tree-sentences/">Christmas Tree Sentences</a>
    <a href="./i-miss-you-universe/">I Miss You Universe</a>
    <a href="./love-words-flower/">Love Words Flower</a>
    <a href="./love-heart-td/">Love Heart TD</a>
    <a href="./particle-rose-bouquet/">Particle Rose Bouquet</a>
    <a href="./code-sakura/">Code Sakura</a>
    <a href="./one-tree-four-seasons/">One Tree Four Seasons</a>
  </div>
  <footer>made by MAGMA</footer>
</body>
</html>
EOF

echo "=== All 9 MAGMA projects ready in _site ==="