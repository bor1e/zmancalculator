import { mkdirSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const rootDir = dirname(dirname(fileURLToPath(import.meta.url)));

for (const [dir, type] of [
  [join(rootDir, "dist", "esm"), "module"],
  [join(rootDir, "dist", "cjs"), "commonjs"],
]) {
  mkdirSync(dir, { recursive: true });
  writeFileSync(join(dir, "package.json"), JSON.stringify({ type }, null, 2) + "\n", "utf8");
}
