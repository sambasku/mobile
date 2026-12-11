#!/usr/bin/env node
/**
 * Gagal jika APK/AAB membawa total DEX >= ambang Play Product Requirements
 * untuk app (10 MB). Di atas ambang itu Play mewajibkan coverage R8 >= 25%.
 *
 * Pakai sebelum upload ke Play (atau setelah build release lokal).
 *
 * Usage:
 *   node scripts/assert-dex-under-limit.mjs [path-ke.apk|path-ke.aab]
 */
import { existsSync, mkdtempSync, rmSync, writeFileSync, readdirSync, statSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, basename } from "node:path";
import { spawnSync } from "node:child_process";

/** Ambang Play: app dengan DEX > 10 MB wajib coverage R8 25%. */
export const DEX_LIMIT_BYTES = 10 * 1024 * 1024;

/** Warning dini supaya ada buffer sebelum kena aturan coverage. */
export const DEX_WARN_BYTES = 8 * 1024 * 1024;

/**
 * @param {string} archivePath
 * @returns {{ entries: string[], totalBytes: number }}
 */
export function listDexEntries(archivePath) {
  const listed = spawnSync("unzip", ["-Z1", archivePath], {
    encoding: "utf8",
    maxBuffer: 20 * 1024 * 1024,
  });
  if (listed.status !== 0) {
    throw new Error(listed.stderr?.toString() || `unzip -Z1 failed for ${archivePath}`);
  }
  const names = listed.stdout
    .split("\n")
    .map((s) => s.trim())
    .filter((n) => /(^|\/)classes[0-9]*\.dex$/i.test(n));
  return names;
}

/**
 * @param {string} archivePath
 * @param {string[]} dexNames
 * @returns {number}
 */
export function sumDexBytes(archivePath, dexNames) {
  if (dexNames.length === 0) {
    throw new Error(`No classes*.dex found in ${archivePath}`);
  }
  const dir = mkdtempSync(join(tmpdir(), "sambasku-dex-"));
  try {
    let total = 0;
    for (const name of dexNames) {
      const extract = spawnSync(
        "unzip",
        ["-p", archivePath, name],
        { encoding: "buffer", maxBuffer: 64 * 1024 * 1024 },
      );
      if (extract.status !== 0) {
        throw new Error(
          extract.stderr?.toString() || `failed to extract ${name}`,
        );
      }
      const out = join(dir, basename(name));
      writeFileSync(out, extract.stdout);
      total += extract.stdout.length;
    }
    // Touch dir so empty-tmp cleanup stays honest if extract somehow empty.
    void readdirSync(dir);
    void statSync(dir);
    return total;
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
}

/**
 * @param {number} totalBytes
 * @param {number} [limitBytes]
 * @param {number} [warnBytes]
 * @returns {{ ok: boolean, warn: boolean, totalBytes: number, limitBytes: number }}
 */
export function evaluateDexSize(
  totalBytes,
  limitBytes = DEX_LIMIT_BYTES,
  warnBytes = DEX_WARN_BYTES,
) {
  return {
    ok: totalBytes < limitBytes,
    warn: totalBytes >= warnBytes && totalBytes < limitBytes,
    totalBytes,
    limitBytes,
  };
}

function formatMb(bytes) {
  return `${(bytes / 1024 / 1024).toFixed(2)} MB`;
}

function main(argv) {
  const archivePath =
    argv[2] ??
    "build/app/outputs/bundle/productionRelease/app-production-release.aab";

  if (!existsSync(archivePath)) {
    console.error(`Archive not found: ${archivePath}`);
    process.exit(1);
  }

  const dexNames = listDexEntries(archivePath);
  const totalBytes = sumDexBytes(archivePath, dexNames);
  const result = evaluateDexSize(totalBytes);

  console.log(`Archive: ${archivePath}`);
  for (const n of dexNames) {
    console.log(`  dex: ${n}`);
  }
  console.log(`Total DEX: ${formatMb(totalBytes)} (${totalBytes} bytes)`);
  console.log(`Limit: ${formatMb(result.limitBytes)} (Play app threshold)`);

  if (!result.ok) {
    console.error(
      `FAIL: DEX >= ${formatMb(result.limitBytes)}. Play requires >= 25% R8 coverage (optimize/shrink/obfuscate). Shrink deps or raise coverage before upload.`,
    );
    process.exit(1);
  }

  if (result.warn) {
    console.error(
      `WARN: DEX >= ${formatMb(DEX_WARN_BYTES)}. Masih lulus, tapi buffer ke ambang 10 MB menipis.`,
    );
  } else {
    console.log("OK: DEX under Play app threshold (coverage rule not required).");
  }
}

const entry = process.argv[1] ? basename(process.argv[1]) : "";
if (entry === "assert-dex-under-limit.mjs") {
  main(process.argv);
}
