import { spawnSync } from 'node:child_process';
import { existsSync, readdirSync } from 'node:fs';
import { basename, dirname, delimiter, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { createRequire } from 'node:module';

const require = createRequire(import.meta.url);
const projectRoot = resolve(dirname(fileURLToPath(import.meta.url)), '..');
process.env.PLAYWRIGHT_BROWSERS_PATH = '0';
const ffmpeg = require('ffmpeg-static');
const ffprobe = require('ffprobe-static').path;
const { chromium } = require('playwright');
const playwrightRoot = dirname(require.resolve('playwright-core/package.json'));
const { browsers } = require(resolve(playwrightRoot, 'browsers.json'));
const { revision } = browsers.find(({ name }) => name === 'chromium-headless-shell');
const headlessInstall = resolve(playwrightRoot, '.local-browsers', `chromium_headless_shell-${revision}`);
const headlessBinary = process.platform === 'win32' ? 'chrome-headless-shell.exe' : 'chrome-headless-shell';
const bundledHeadless = existsSync(headlessInstall)
  ? readdirSync(headlessInstall, { recursive: true })
      .find(path => basename(path) === headlessBinary)
  : undefined;
const browser = process.env.HYPERFRAMES_BROWSER_PATH
  || (bundledHeadless ? resolve(headlessInstall, bundledHeadless) : chromium.executablePath());
const localNodeBin = resolve(projectRoot, 'node_modules/.bin');
const cli = resolve(projectRoot, 'node_modules/.bin/hyperframes');

const result = spawnSync(cli, process.argv.slice(2), {
  cwd: projectRoot,
  stdio: 'inherit',
  env: {
    ...process.env,
    HYPERFRAMES_FFMPEG_PATH: ffmpeg,
    HYPERFRAMES_FFPROBE_PATH: ffprobe,
    HYPERFRAMES_BROWSER_PATH: browser,
    PLAYWRIGHT_BROWSERS_PATH: '0',
    PATH: [localNodeBin, dirname(ffmpeg), dirname(ffprobe), process.env.PATH]
      .filter(Boolean)
      .join(delimiter),
  },
});

if (result.error) {
  console.error(result.error.message);
  process.exit(1);
}
process.exit(result.status ?? 1);
