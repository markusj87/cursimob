#!/usr/bin/env node
import { readFileSync, readdirSync, statSync } from "node:fs";
import { join } from "node:path";

const ROOT = process.cwd();
const LIMIT = 500;
const SCAN_DIRS = [
  "apps/mobile/lib",
  "apps/api/src",
  "apps/worker/src",
  "packages",
];
const IGNORE = [
  /\.freezed\.dart$/,
  /\.g\.dart$/,
  /app_localizations/,
  /[\\/]generated[\\/]/,
  /[\\/]node_modules[\\/]/,
  /[\\/]dist[\\/]/,
];

/** @param {string} dir */
function walk(dir, violations) {
  for (const entry of readdirSync(dir)) {
    const path = join(dir, entry);
    const st = statSync(path);
    if (st.isDirectory()) {
      if (entry === "node_modules" || entry === "dist") {
        continue;
      }
      walk(path, violations);
      continue;
    }
    if (!/\.(ts|dart)$/.test(entry)) {
      continue;
    }
    if (IGNORE.some((pattern) => pattern.test(path))) {
      continue;
    }
    const lines = readFileSync(path, "utf8").split("\n").length;
    if (lines > LIMIT) {
      violations.push({ path, lines });
    }
  }
}

const violations = [];
for (const dir of SCAN_DIRS) {
  walk(join(ROOT, dir), violations);
}

if (violations.length > 0) {
  console.error("Files over 500 lines:");
  for (const violation of violations.sort((a, b) => b.lines - a.lines)) {
    console.error(`  ${violation.lines}\t${violation.path}`);
  }
  process.exit(1);
}

console.log("All hand-written source files are within 500 lines.");
