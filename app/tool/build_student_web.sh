#!/usr/bin/env bash
# Builds the student web app (Modo Aula) and bundles it inside the teacher
# app, so the teacher's device can serve it with no internet (no CDN).
#
#   bash tool/build_student_web.sh      (from app/, before building the app)
#
# Files are copied flat into assets/student_web/: "canvaskit/canvaskit.wasm"
# becomes "canvaskit__canvaskit.wasm" (one asset folder in pubspec.yaml).
# LiveController.bundledStudentAsset maps the paths back.
set -euo pipefail
cd "$(dirname "$0")/.."

OUT=build/student_web
DEST=assets/student_web

# Empty the bundle first, or the web build would include the previous one.
rm -rf "$DEST"
mkdir -p "$DEST"
touch "$DEST/.keep"

MSYS_NO_PATHCONV=1 flutter build web \
  -t lib/main_student.dart \
  --release \
  --no-web-resources-cdn \
  --no-source-maps \
  --base-href / \
  -o "$OUT"

(cd "$OUT" && find . -type f) | sed 's|^\./||' | while read -r f; do
  case "$f" in
    .last_build_id|flutter_service_worker.js|version.json|manifest.json) continue ;;
    icons/*|favicon.png) ;;
    # Only used by --wasm builds, debugging symbols or experiments.
    canvaskit/skwasm*|canvaskit/wimp*|*.symbols|canvaskit/experimental_*) continue ;;
    # The student never opens the database nor the curriculum.
    sqlite3.wasm|drift_worker.js|assets/assets/curriculum/*) continue ;;
    # The teacher app's own bundle inside the web build is not needed.
    assets/assets/student_web/*) continue ;;
  esac
  cp "$OUT/$f" "$DEST/${f//\//__}"
done
rm -f "$DEST/.keep"
du -sh "$DEST"
