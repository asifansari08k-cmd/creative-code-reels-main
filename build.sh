#!/usr/bin/env bash
set -euo pipefail

rm -rf _site
mkdir -p _site

PROJECTS=(
  "floating-flower-garden"
  "gypsophila-golden"
  "christmas-tree-sentences"
  "sorry-portrait"
  "love-letter-portrait"
  "i-miss-you-universe"
  "love-words-flower"
  "love-heart-td"
  "particle-rose-bouquet"
  "code-sakura"
  "her-garden"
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

  # Extra node_modules copy ho gaya ho to hata dein
  rm -rf "_site/$proj/node_modules"
done

# code-sakura ke liye direct folder URL support
if [ -f "_site/code-sakura/code-sakura.html" ] && [ ! -f "_site/code-sakura/index.html" ]; then
  cp "_site/code-sakura/code-sakura.html" "_site/code-sakura/index.html"
fi

# Root Gallery Page generate karein
cat << 'EOF' > _site/index.html
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>All Projects Gallery</title>
  <style>
    body { font-family: system-ui, sans-serif; background: #0f172a; color: #f8fafc; padding: 32px; margin: 0; }
    h1 { text-align: center; margin-bottom: 24px; }
    .grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(220px, 1fr)); gap: 16px; max-width: 1000px; margin: auto; }
    a { display: block; padding: 18px; background: #1e293b; color: #38bdf8; text-decoration: none; border-radius: 10px; font-weight: 600; text-align: center; transition: 0.2s; }
    a:hover { background: #334155; transform: translateY(-2px); }
  </style>
</head>
<body>
  <h1>Projects Gallery</h1>
  <div class="grid">
    <a href="./floating-flower-garden/">Floating Flower Garden</a>
    <a href="./gypsophila-golden/">Gypsophila Golden</a>
    <a href="./christmas-tree-sentences/">Christmas Tree Sentences</a>
    <a href="./sorry-portrait/">Sorry Portrait</a>
    <a href="./love-letter-portrait/">Love Letter Portrait</a>
    <a href="./i-miss-you-universe/">I Miss You Universe</a>
    <a href="./love-words-flower/">Love Words Flower</a>
    <a href="./love-heart-td/">Love Heart TD</a>
    <a href="./particle-rose-bouquet/">Particle Rose Bouquet</a>
    <a href="./code-sakura/">Code Sakura</a>
    <a href="./her-garden/">Her Garden</a>
    <a href="./one-tree-four-seasons/">One Tree Four Seasons</a>
  </div>
</body>
</html>
EOF

echo "=== All 12 projects ready in _site ==="