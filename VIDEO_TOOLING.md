# Video and browser tooling

The mobile project includes three project-local Codex skills under `.agents/skills/`.

- `hyperframes` and `hyperframes-cli` for HTML-to-video authoring and rendering. [HeyGen skills](https://github.com/heygen-com/hyperframes/tree/main/skills)
- `webapp-testing` for browser testing with Python Playwright. [Anthropic skill](https://github.com/anthropics/skills/tree/main/skills/webapp-testing)

## Requirements

- Node.js 22.19 or newer for HyperFrames. The npm dependencies include Node 22.19 for the launcher.
- Python 3.9 or newer with `venv` support.
- An npm registry and browser downloads available during setup.

Install the Node dependencies and browser from the project root.

```sh
npm ci
npm run playwright:install
npm run hyperframes -- doctor --json
```

Install Edge TTS and Python Playwright in an isolated environment.

```sh
python3 -m venv .venv-video
. .venv-video/bin/activate
python -m pip install -r requirements-video.txt
PLAYWRIGHT_BROWSERS_PATH=0 python -m playwright install chromium
```

When running Python Playwright scripts, keep `PLAYWRIGHT_BROWSERS_PATH=0` set
for that command or shell session so it finds the downloaded Chromium.

`ffmpeg-static` and `ffprobe-static` are installed with the Node dependencies.
Run HyperFrames through `npm run hyperframes -- <command>` so it uses the
project-local Node runtime and FFmpeg binaries.

Installing the customized `autobiz-explainer-video` skill requires the original
skill folder with its scripts, references, assets, and shared guardrails.

## MP4 smoke test

Run `sh scripts/check-video-render.sh` from the project root to render a
one-second composition and verify its H.264 video stream with FFprobe. The
script prints the temporary MP4 path on success.

The launcher prefers the project-local Chromium headless shell. Set
`HYPERFRAMES_BROWSER_PATH` to select another compatible browser executable.
The render starts a temporary server on localhost. If an agent shell blocks
localhost or Chromium startup on macOS, run the smoke test in Terminal.
