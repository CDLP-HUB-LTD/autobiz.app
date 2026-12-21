#!/bin/sh
set -eu

project_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$project_root"

smoke_dir=$(mktemp -d "${TMPDIR:-/tmp}/autobiz-video-smoke.XXXXXX")
cp node_modules/hyperframes/dist/vendor/npm/gsap@3.15.0/dist/gsap.min.js "$smoke_dir/"
cat > "$smoke_dir/index.html" <<'HTML'
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=320, height=180">
  <title>Autobiz video render check</title>
  <script src="./gsap.min.js"></script>
  <style>
    body { margin: 0; }
    #root {
      width: 320px; height: 180px; display: grid; place-items: center;
      background: #3730a3; color: white; font: 24px sans-serif;
    }
  </style>
</head>
<body>
  <div id="root" data-composition-id="smoke" data-start="0"
       data-duration="1" data-width="320" data-height="180">
    <span id="title" class="clip" data-start="0" data-duration="1" data-track-index="0">Autobiz</span>
  </div>
  <script>
    const timeline = gsap.timeline({ paused: true });
    timeline.fromTo('#title', { opacity: 0.5 }, { opacity: 1, duration: 1 }, 0);
    window.__timelines = window.__timelines || {};
    window.__timelines.smoke = timeline;
  </script>
</body>
</html>
HTML

output="$smoke_dir/autobiz-smoke.mp4"
HYPERFRAMES_NO_TELEMETRY=1 HYPERFRAMES_RENDER_LOCK_DIR="$smoke_dir/locks" \
  npm run hyperframes -- render "$smoke_dir" --output "$output" \
    --fps 24 --quality draft --strict

ffprobe=$(node -p 'require("ffprobe-static").path')
stream=$("$ffprobe" -v error -select_streams v:0 \
  -show_entries stream=codec_name,width,height -of csv=p=0 "$output")
test "$stream" = 'h264,320,180'
printf 'Verified %s (%s)\n' "$output" "$stream"
