#!/bin/bash
# Capture MealSwipe App Store assets
# Screenshots: 1260x2736 (6.9" iPhone — required for App Store Connect)
# Preview video: 886x1920 @ 30fps H.264

set -e

MARKETING_DIR="$(cd "$(dirname "$0")" && pwd)"
OUTPUT_DIR="$MARKETING_DIR/output"
SS_WIDTH=1260
SS_HEIGHT=2736
VID_WIDTH=886
VID_HEIGHT=1920

mkdir -p "$OUTPUT_DIR"

FILES=(
  "screenshot-1-home.html:screenshot-1.png"
  "screenshot-2-swipe.html:screenshot-2.png"
  "screenshot-3-detail.html:screenshot-3.png"
  "screenshot-4-filters.html:screenshot-4.png"
  "screenshot-5-cta.html:screenshot-5.png"
)

# ── Try Playwright (Python) ──
if python3 -c "import playwright" 2>/dev/null; then
  echo "Using Playwright..."

  # Screenshots
  for entry in "${FILES[@]}"; do
    src="${entry%%:*}"
    dst="${entry##*:}"
    echo "  Capturing $src -> $dst (${SS_WIDTH}x${SS_HEIGHT})"
    python3 -c "
from playwright.sync_api import sync_playwright
with sync_playwright() as p:
    browser = p.chromium.launch()
    page = browser.new_page(viewport={'width': $SS_WIDTH, 'height': $SS_HEIGHT}, device_scale_factor=1)
    page.goto('file://$MARKETING_DIR/$src')
    page.wait_for_timeout(3000)
    page.screenshot(path='$OUTPUT_DIR/$dst', full_page=False)
    browser.close()
"
  done

  # Preview poster frame
  echo "  Capturing preview poster (${VID_WIDTH}x${VID_HEIGHT})"
  python3 -c "
from playwright.sync_api import sync_playwright
with sync_playwright() as p:
    browser = p.chromium.launch()
    page = browser.new_page(viewport={'width': $VID_WIDTH, 'height': $VID_HEIGHT}, device_scale_factor=1)
    page.goto('file://$MARKETING_DIR/preview-video.html')
    page.wait_for_timeout(2000)
    page.screenshot(path='$OUTPUT_DIR/preview-poster.png', full_page=False)
    browser.close()
"

  echo ""
  echo "Screenshots saved to $OUTPUT_DIR/"
  ls -lh "$OUTPUT_DIR"/*.png
  echo ""
  echo "FOR THE PREVIEW VIDEO:"
  echo "  1. Open preview-video.html in Chrome"
  echo "  2. DevTools > Device toolbar > ${VID_WIDTH}x${VID_HEIGHT}, DPR 1"
  echo "  3. Screen record with QuickTime (25 seconds, one loop)"
  echo "  4. Export as H.264 .mov, 30fps"
  echo "  5. Upload to App Store Connect (6.9\" preview slot)"
  exit 0
fi

# ── Fallback: manual ──
echo "============================================"
echo "  Manual Capture Instructions"
echo "============================================"
echo ""
echo "Install Playwright for automatic capture:"
echo "  pip install playwright && playwright install chromium"
echo ""
echo "Or capture manually in Chrome:"
echo ""
echo "SCREENSHOTS (${SS_WIDTH} x ${SS_HEIGHT}):"
echo "  1. Open each screenshot-*.html in Chrome"
echo "  2. DevTools (Cmd+Opt+I) > Device toolbar (Cmd+Shift+M)"
echo "  3. Set: ${SS_WIDTH} x ${SS_HEIGHT}, DPR: 1"
echo "  4. Right-click page > 'Capture screenshot'"
echo "  5. Rename files as screenshot-1.png through screenshot-5.png"
echo ""
echo "PREVIEW VIDEO (${VID_WIDTH} x ${VID_HEIGHT}):"
echo "  1. Open preview-video.html in Chrome"
echo "  2. Set device toolbar: ${VID_WIDTH} x ${VID_HEIGHT}, DPR: 1"
echo "  3. QuickTime > File > New Screen Recording"
echo "  4. Record one full loop (~22 seconds)"
echo "  5. Export as H.264 .mov"
echo ""
echo "APP STORE CONNECT SPECS:"
echo "  Screenshots: PNG/JPEG, ${SS_WIDTH}x${SS_HEIGHT} (6.9\" display)"
echo "  Video: H.264 .mov/.mp4, ${VID_WIDTH}x${VID_HEIGHT}, 30fps, 15-30s, <500MB"
exit 1
