import { cp, copyFile, mkdir } from "node:fs/promises";
import { resolve } from "node:path";
import { fileURLToPath } from "node:url";

const root = resolve(fileURLToPath(new URL("..", import.meta.url)));
const output = resolve(root, "dist");

await mkdir(output, { recursive: true });
await Promise.all([
  copyFile(resolve(root, "products.json"), resolve(output, "products.json")),
  cp(resolve(root, "images"), resolve(output, "images"), { recursive: true, force: true })
]);
