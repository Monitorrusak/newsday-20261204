// Entry for make.fun news-image-20261204: the world news of Friday 4 December 2026 in one image.
// The picture is drawn ahead of time by tools/render.ps1 and committed as entry.png;
// this program only copies it, byte for byte, to the output folder (no network, standard library only).
import { copyFileSync, mkdirSync, statSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const here = dirname(fileURLToPath(import.meta.url));
const outDir = process.env.MAKEFUN_OUTPUT_DIR || "/output";

const src = join(here, "entry.png");
const bytes = statSync(src).size;
// The gate takes at most 1 MiB; say so loudly rather than hand in a file it would refuse.
if (bytes > 1048576) console.error(`entry.png is ${bytes} bytes, over the 1 MiB limit`);

mkdirSync(outDir, { recursive: true });
copyFileSync(src, join(outDir, "entry.png"));
