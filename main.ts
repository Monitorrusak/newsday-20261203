// Entry for make.fun "Sum up 3 December's world news in one image" (news-image-20261203).
// The picture is drawn ahead of time by tools/render.ps1 and committed as entry.png;
// this program only places those exact bytes in the output folder.
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';

const outDir = process.env.MAKEFUN_OUTPUT_DIR || '/output';
const image = readFileSync(new URL('./entry.png', import.meta.url));

mkdirSync(outDir, { recursive: true });
writeFileSync(join(outDir, 'entry.png'), image);

// Warn (never fail) when the picture breaks the gate's limits: a PNG of at most 1 MiB and 1024x1024 pixels.
const problems: string[] = [];
const PNG_SIGNATURE = [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a];
if (image.length > 1024 * 1024) problems.push(`${image.length} bytes is over 1 MiB`);
if (image.length < 24 || !PNG_SIGNATURE.every((v, i) => image[i] === v)) {
  problems.push('not a PNG file');
} else {
  const width = image.readUInt32BE(16);
  const height = image.readUInt32BE(20);
  if (width < 1 || height < 1 || width > 1024 || height > 1024) problems.push(`${width}x${height} pixels is outside 1..1024`);
}
for (const p of problems) console.error(`main.ts: entry.png ${p}`);
