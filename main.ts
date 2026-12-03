// Entry for make.fun "Sum up 3 December's world news in one image" (news-image-20261203).
// The picture is drawn ahead of time by tools/render.ps1 and committed as entry.png;
// this program only places those exact bytes in the output folder.
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';

const outDir = process.env.MAKEFUN_OUTPUT_DIR || '/output';
const image = readFileSync(new URL('./entry.png', import.meta.url));

mkdirSync(outDir, { recursive: true });
writeFileSync(join(outDir, 'entry.png'), image);
