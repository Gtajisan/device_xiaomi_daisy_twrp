#!/bin/bash
DAISY=/home/runner/workspace/device_xiaomi_daisy
echo "=========================================="
echo "  TWRP Device Tree — xiaomi/daisy"
echo "  Branch: $(cd $DAISY && git rev-parse --abbrev-ref HEAD)"
echo "  Commits: $(cd $DAISY && git rev-list --count HEAD)"
echo "=========================================="
echo ""
echo "--- Recent commits ---"
cd $DAISY && git log --oneline -10
echo ""
echo "--- Pending changes ---"
cd $DAISY && git status --short
echo ""
echo "Press Ctrl+C to stop."
while true; do
  sleep 30
  echo "[$(date '+%H:%M:%S')] daisy – $(cd $DAISY && git log --oneline -1)"
done
