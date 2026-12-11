#!/usr/bin/env node
/**
 * Ambil P90 Memory + Bitmap dari Play Developer Reporting API.
 * Ini sumber resmi yang sama dengan Android vitals di Play Console.
 *
 * Env:
 *   PLAY_STORE_SERVICE_ACCOUNT_JSON  - JSON key (sama secret CI)
 *   PLAY_PACKAGE_NAME                - default com.iamutaki.sambasku
 *   PLAY_VITALS_DAYS                 - window hari (default 28)
 *
 * Scope: playdeveloperreporting (bukan androidpublisher).
 * SA butuh izin Play "View app information (read-only)" + API
 * "Google Play Developer Reporting API" enabled di GCP.
 *
 * Usage:
 *   PLAY_STORE_SERVICE_ACCOUNT_JSON="$(cat sa.json)" \
 *     node scripts/fetch-play-memory-vitals.mjs
 */
import crypto from "node:crypto";
import { pathToFileURL } from "node:url";
import { basename } from "node:path";

const SCOPE = "https://www.googleapis.com/auth/playdeveloperreporting";
const TOKEN_URL = "https://oauth2.googleapis.com/token";
const REPORTING = "https://playdeveloperreporting.googleapis.com/v1beta1";

/** Ambang app (anon RSS+swap P90) dari Product Requirements - mobile/tablet. */
export const APP_ANON_RSS_THRESHOLDS_MB = {
  // deviceRamBucket di API = MB; kita map ke tier Play yang umum.
  3200: { foreground: null, background: null }, // 0-4 GB band bawah - docs: dash
  4000: { foreground: 2048, background: 1024 },
  6000: { foreground: 2304, background: 1280 },
  8000: { foreground: 2304, background: 1536 },
  12000: { foreground: 3328, background: 1792 },
  16000: { foreground: 4352, background: 2048 },
};

export function parseServiceAccount(raw) {
  if (!raw || !raw.trim()) {
    throw new Error("PLAY_STORE_SERVICE_ACCOUNT_JSON is empty");
  }
  let sa;
  try {
    sa = JSON.parse(raw.replace(/^\uFEFF/, ""));
  } catch {
    throw new Error("PLAY_STORE_SERVICE_ACCOUNT_JSON is not valid JSON");
  }
  if (!sa.client_email || !sa.private_key) {
    throw new Error("service account JSON is missing client_email or private_key");
  }
  return sa;
}

function base64url(value) {
  return Buffer.from(value).toString("base64url");
}

export function signServiceAccountJwt(
  serviceAccount,
  nowSeconds = Math.floor(Date.now() / 1000),
) {
  const header = base64url(JSON.stringify({ alg: "RS256", typ: "JWT" }));
  const claim = base64url(
    JSON.stringify({
      iss: serviceAccount.client_email,
      scope: SCOPE,
      aud: TOKEN_URL,
      iat: nowSeconds - 60,
      exp: nowSeconds + 3600,
    }),
  );
  const unsigned = `${header}.${claim}`;
  const signature = crypto
    .sign("RSA-SHA256", Buffer.from(unsigned), serviceAccount.private_key)
    .toString("base64url");
  return `${unsigned}.${signature}`;
}

async function accessToken(serviceAccount) {
  const assertion = signServiceAccountJwt(serviceAccount);
  const res = await fetch(TOKEN_URL, {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion,
    }),
  });
  const text = await res.text();
  if (!res.ok) {
    throw new Error(`oauth token → ${res.status} ${text.slice(0, 500)}`);
  }
  const json = JSON.parse(text);
  if (!json.access_token) throw new Error("oauth token response has no access_token");
  return json.access_token;
}

async function api(token, method, url, body) {
  const res = await fetch(url, {
    method,
    headers: {
      Authorization: `Bearer ${token}`,
      ...(body === undefined ? {} : { "Content-Type": "application/json" }),
    },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  const text = await res.text();
  if (!res.ok) {
    throw new Error(`${method} ${url} → ${res.status} ${text.slice(0, 800)}`);
  }
  return text ? JSON.parse(text) : {};
}

export function laDateParts(daysAgo, now = new Date()) {
  // Timeline API default timezone America/Los_Angeles.
  const fmt = new Intl.DateTimeFormat("en-CA", {
    timeZone: "America/Los_Angeles",
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
  });
  const d = new Date(now.getTime() - daysAgo * 24 * 60 * 60 * 1000);
  const parts = Object.fromEntries(
    fmt.formatToParts(d).filter((p) => p.type !== "literal").map((p) => [p.type, p.value]),
  );
  return {
    year: Number(parts.year),
    month: Number(parts.month),
    day: Number(parts.day),
    timeZone: { id: "America/Los_Angeles" },
  };
}

export function buildTimelineSpec(days = 28, endDaysAgo = 1) {
  // end harus <= freshness Play (sering T-1 di timezone America/Los_Angeles).
  // endDaysAgo=0 sering 400: end_date > current freshness.
  const end = Math.max(1, endDaysAgo);
  const start = Math.max(end + 1, days);
  return {
    aggregationPeriod: "DAILY",
    startTime: laDateParts(start),
    endTime: laDateParts(end),
  };
}

export function decimalToNumber(value) {
  if (value == null) return null;
  if (typeof value === "number") return value;
  if (typeof value === "string") return Number(value);
  if (typeof value === "object" && value.value != null) return Number(value.value);
  return Number(value);
}

export function summarizeRows(rows, metricKey) {
  const out = [];
  for (const row of rows ?? []) {
    const dims = Object.fromEntries(
      (row.dimensions ?? []).map((d) => [d.dimension, d.stringValue ?? d.int64Value ?? d.value]),
    );
    const metrics = Object.fromEntries(
      (row.metrics ?? []).map((m) => [m.metric, decimalToNumber(m.decimalValue ?? m.value)]),
    );
    out.push({
      appState: dims.appState ?? null,
      deviceRamBucket: dims.deviceRamBucket != null ? Number(dims.deviceRamBucket) : null,
      [metricKey]: metrics[metricKey] ?? null,
      distinctUsers: metrics.distinctUsers ?? null,
    });
  }
  return out;
}

/**
 * Normalisasi nilai P90 API → MiB.
 * Observasi live Reporting API SambasKu: anon ~1.4e5–2e5, bitmap ~2e3
 * = KiB (sama unit dumpsys). Bukan bytes mentah.
 */
export function normalizeToMb(raw) {
  if (raw == null || Number.isNaN(raw)) return null;
  if (raw >= 50_000_000) return raw / (1024 * 1024); // bytes
  if (raw >= 512) return raw / 1024; // KiB → MiB
  return raw; // sudah MiB kecil
}

export function verdictAnon(p90Mb, ramBucketMb, appState) {
  const tier =
    APP_ANON_RSS_THRESHOLDS_MB[ramBucketMb] ??
    nearestTier(ramBucketMb);
  if (!tier) return { status: "UNKNOWN", thresholdMb: null };
  const key = String(appState || "").toUpperCase().includes("BACK")
    ? "background"
    : "foreground";
  const thresholdMb = tier[key];
  if (thresholdMb == null) return { status: "NO_THRESHOLD", thresholdMb: null };
  if (p90Mb == null) return { status: "NO_DATA", thresholdMb };
  return {
    status: p90Mb <= thresholdMb ? "PASS" : "FAIL",
    thresholdMb,
  };
}

function nearestTier(ramBucketMb) {
  if (ramBucketMb == null) return null;
  const keys = Object.keys(APP_ANON_RSS_THRESHOLDS_MB)
    .map(Number)
    .sort((a, b) => a - b);
  let best = keys[0];
  for (const k of keys) {
    if (Math.abs(k - ramBucketMb) < Math.abs(best - ramBucketMb)) best = k;
  }
  return APP_ANON_RSS_THRESHOLDS_MB[best];
}

async function queryMetricSet(token, packageName, metricSet, metrics, dimensions) {
  const name = `apps/${packageName}/${metricSet}`;
  const url = `${REPORTING}/${name}:query`;
  const days = Number(process.env.PLAY_VITALS_DAYS || 28);
  const body = {
    timelineSpec: buildTimelineSpec(days),
    metrics,
    userCohort: "OS_PUBLIC",
  };
  // Breakdown appState+deviceRamBucket sering kosong (sampel tipis).
  // Default: aggregate harian tanpa dimensions.
  if (dimensions?.length) body.dimensions = dimensions;
  return api(token, "POST", url, body);
}

function attachDays(rawRows, summarized) {
  return summarized.map((s, i) => {
    const t = rawRows?.[i]?.startTime;
    const day = t
      ? `${t.year}-${String(t.month).padStart(2, "0")}-${String(t.day).padStart(2, "0")}`
      : null;
    return { day, ...s };
  });
}

async function main() {
  const packageName = process.env.PLAY_PACKAGE_NAME || "com.iamutaki.sambasku";
  const serviceAccount = parseServiceAccount(
    process.env.PLAY_STORE_SERVICE_ACCOUNT_JSON,
  );
  const token = await accessToken(serviceAccount);
  const wantDims = process.env.PLAY_VITALS_DIMENSIONS === "1";
  const dimensions = wantDims ? ["appState", "deviceRamBucket"] : undefined;

  const anon = await queryMetricSet(
    token,
    packageName,
    "anonRssAndSwapMemoryUsageMetricSet",
    ["anonRssAndSwapMemoryUsageP90", "distinctUsers"],
    dimensions,
  );
  const bitmap = await queryMetricSet(
    token,
    packageName,
    "bitmapMemoryUsageMetricSet",
    ["bitmapMemoryUsageP90", "distinctUsers"],
    dimensions,
  );

  const anonRows = attachDays(
    anon.rows,
    summarizeRows(anon.rows, "anonRssAndSwapMemoryUsageP90"),
  ).map((r) => {
    const p90Mb = normalizeToMb(r.anonRssAndSwapMemoryUsageP90);
    // Aggregate tanpa ram bucket: bandingkan ke ambang 4GB FG (paling ketat umum).
    const ram = r.deviceRamBucket ?? 4000;
    const state = r.appState ?? "FOREGROUND";
    const v = verdictAnon(p90Mb, ram, state);
    return { ...r, p90Mb, ...v };
  });
  const bitmapRows = attachDays(
    bitmap.rows,
    summarizeRows(bitmap.rows, "bitmapMemoryUsageP90"),
  ).map((r) => ({
    ...r,
    p90Mb: normalizeToMb(r.bitmapMemoryUsageP90),
  }));

  const anonP90s = anonRows.map((r) => r.p90Mb).filter((x) => x != null);
  const bitP90s = bitmapRows.map((r) => r.p90Mb).filter((x) => x != null);
  const summary = {
    anonDays: anonRows.length,
    anonP90MaxMb: anonP90s.length ? Math.max(...anonP90s) : null,
    anonP90LatestMb: anonRows.at(-1)?.p90Mb ?? null,
    bitmapDays: bitmapRows.length,
    bitmapP90MaxMb: bitP90s.length ? Math.max(...bitP90s) : null,
    // Ambang ketat 4GB foreground = 2048 MiB (overall tanpa breakdown).
    overallVs4gFg: anonP90s.length
      ? Math.max(...anonP90s) <= 2048
        ? "PASS"
        : "FAIL"
      : "NO_DATA",
  };

  const report = {
    packageName,
    fetchedAt: new Date().toISOString(),
    days: Number(process.env.PLAY_VITALS_DAYS || 28),
    summary,
    anonRssAndSwap: anonRows,
    bitmap: bitmapRows,
  };
  console.log(JSON.stringify(report, null, 2));

  if (summary.overallVs4gFg === "FAIL") {
    console.error("FAIL: anon RSS+swap P90 max above 4GB foreground threshold (2048 MiB)");
    process.exit(2);
  }
  if (summary.overallVs4gFg === "NO_DATA") {
    console.error("WARN: no anon RSS+swap rows in window");
    process.exit(3);
  }
}

const entry = process.argv[1] ? basename(process.argv[1]) : "";
if (entry === "fetch-play-memory-vitals.mjs") {
  main().catch((err) => {
    console.error(err.message);
    process.exit(1);
  });
}
