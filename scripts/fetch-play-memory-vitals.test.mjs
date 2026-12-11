import assert from "node:assert/strict";
import test from "node:test";

import {
  buildTimelineSpec,
  normalizeToMb,
  summarizeRows,
  verdictAnon,
} from "./fetch-play-memory-vitals.mjs";

test("timeline spans requested days in LA calendar parts", () => {
  const spec = buildTimelineSpec(7);
  assert.equal(spec.aggregationPeriod, "DAILY");
  assert.equal(spec.startTime.timeZone.id, "America/Los_Angeles");
  assert.equal(spec.endTime.timeZone.id, "America/Los_Angeles");
});

test("normalize KiB and bytes to MiB", () => {
  assert.ok(Math.abs(normalizeToMb(194276) - 194276 / 1024) < 0.01);
  assert.ok(Math.abs(normalizeToMb(2284) - 2284 / 1024) < 0.01);
  assert.ok(Math.abs(normalizeToMb(2 * 1024 * 1024 * 1024) - 2048) < 0.01);
  assert.equal(normalizeToMb(128), 128);
  assert.equal(normalizeToMb(null), null);
});

test("summarizeRows maps dimensions and metrics", () => {
  const rows = summarizeRows(
    [
      {
        dimensions: [
          { dimension: "appState", stringValue: "FOREGROUND" },
          { dimension: "deviceRamBucket", int64Value: "4000" },
        ],
        metrics: [
          {
            metric: "anonRssAndSwapMemoryUsageP90",
            decimalValue: { value: String(1500 * 1024 * 1024) },
          },
        ],
      },
    ],
    "anonRssAndSwapMemoryUsageP90",
  );
  assert.equal(rows[0].appState, "FOREGROUND");
  assert.equal(rows[0].deviceRamBucket, 4000);
  assert.equal(rows[0].anonRssAndSwapMemoryUsageP90, 1500 * 1024 * 1024);
});

test("verdict PASS under 4GB foreground threshold", () => {
  const v = verdictAnon(1800, 4000, "FOREGROUND");
  assert.equal(v.status, "PASS");
  assert.equal(v.thresholdMb, 2048);
});

test("verdict FAIL over 4GB foreground threshold", () => {
  const v = verdictAnon(2100, 4000, "FOREGROUND");
  assert.equal(v.status, "FAIL");
});
