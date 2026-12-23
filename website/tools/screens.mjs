// Converts store-screen/<locale>/01.png to 05.png into WebP files of two sizes
// under assets/img/screens/<locale>/. Needs ImageMagick. Run: node website/tools/screens.mjs
import { execFileSync } from "node:child_process";
import { existsSync, mkdirSync, readdirSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const source = join(root, "store-screen");
for (const locale of readdirSync(source)) {
  const out = join(root, "assets/img/screens", locale);
  mkdirSync(out, { recursive: true });
  for (const name of ["01", "02", "03", "04", "05"]) {
    const png = join(source, locale, `${name}.png`);
    if (!existsSync(png)) throw new Error(`missing ${png}`);
    for (const [suffix, width] of [["", 360], ["@2x", 720]]) {
      execFileSync("magick", [png, "-resize", `${width}x`, "-strip", "-quality", "80", join(out, `${name}${suffix}.webp`)]);
    }
  }
  console.log(`converted ${locale}`);
}
