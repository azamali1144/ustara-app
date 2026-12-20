// Bundles each entry in netlify/src into one self-contained file in
// netlify/functions, so the host needs no node_modules (AWS Lambda, under
// Netlify, cannot require() the ES modules firebase-admin pulls in).
import { build } from "esbuild";
import { readdirSync, rmSync } from "node:fs";

const entries = readdirSync("netlify/src").filter((f) => f.endsWith(".ts")).map((f) => `netlify/src/${f}`);
rmSync("netlify/functions", { recursive: true, force: true });
await build({
  entryPoints: entries,
  outdir: "netlify/functions",
  bundle: true,
  platform: "node",
  target: "node22",
  format: "esm",
  outExtension: { ".js": ".mjs" },
  // Lets bundled CommonJS code require() Node's built-in modules.
  banner: { js: "import { createRequire as __cr } from 'node:module'; const require = __cr(import.meta.url);" },
  minify: true,
  keepNames: true,
  legalComments: "none",
  logLevel: "warning",
  // Optional native speed-ups some libraries try to load.
  external: ["bufferutil", "utf-8-validate", "encoding"],
});
console.log(`Bundled ${entries.length} functions into netlify/functions`);
