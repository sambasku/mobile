import assert from "node:assert/strict";
import test from "node:test";

import {
  DEX_LIMIT_BYTES,
  DEX_WARN_BYTES,
  evaluateDexSize,
} from "./assert-dex-under-limit.mjs";

test("under warn threshold is ok without warn", () => {
  const r = evaluateDexSize(6.64 * 1024 * 1024);
  assert.equal(r.ok, true);
  assert.equal(r.warn, false);
  assert.equal(r.limitBytes, DEX_LIMIT_BYTES);
});

test("between warn and limit is ok with warn", () => {
  const r = evaluateDexSize(DEX_WARN_BYTES);
  assert.equal(r.ok, true);
  assert.equal(r.warn, true);
});

test("at limit fails (coverage rule would apply)", () => {
  const r = evaluateDexSize(DEX_LIMIT_BYTES);
  assert.equal(r.ok, false);
  assert.equal(r.warn, false);
});

test("above limit fails", () => {
  const r = evaluateDexSize(DEX_LIMIT_BYTES + 1);
  assert.equal(r.ok, false);
});
