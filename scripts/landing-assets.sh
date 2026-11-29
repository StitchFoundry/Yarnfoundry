#!/usr/bin/env bash
# Generates the landing page images from the real engine (no mock-ups):
#   landing/img/gallery-*.svg   printable chart pages for a few words
#   landing/img/social-card.png 1200x630 card (needs ImageMagick)
# Usage: scripts/landing-assets.sh   (run from the repo root)
set -euo pipefail
cd "$(dirname "$0")/.."
cargo build --release -p yarnfoundry-cli
cli=target/release/yarnfoundry-cli
out=landing/img
work=$(mktemp -d)
mkdir -p "$out"
for word in WELCOME LOVE HOME HELLO MITTENS COZY; do
  slug=$(echo "$word" | tr 'A-Z' 'a-z')
  "$cli" text "$word" "$work/$slug.yarnfoundry" --rows 14 --bold
  "$cli" print "$work/$slug.yarnfoundry" "$out/gallery-$slug.svg" --title "$word" --page 2
done
"$cli" print "$work/welcome.yarnfoundry" "$work/card-chart.png" --page 2 --dpi 110
convert -size 1200x630 xc:'#1f2a55' \
  \( "$work/card-chart.png" -resize x520 \) -gravity east -geometry +50+0 -composite \
  -gravity northwest -fill '#e8b923' -pointsize 64 -annotate +60+170 'YarnFoundry' \
  -fill white -pointsize 34 -annotate +60+270 'Type a word.\nGet a knitting chart.' \
  "$out/social-card.png"
rm -rf "$work"
echo "wrote $out"
