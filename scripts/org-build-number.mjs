#!/usr/bin/env node
// Reserve-style build number from org variable APP_BUILD_NUMBER.
// read: print integer from env APP_BUILD_NUMBER (workflow injects vars.APP_BUILD_NUMBER).
// bump: PATCH org variable to --next= value via GH_ORG_VARIABLES_TOKEN.

import { pathToFileURL } from 'node:url';

export const PLAY_VERSION_CODE_LIMIT = 2_100_000_000;
export const ORG_VAR_NAME = 'APP_BUILD_NUMBER';

/** @param {string | undefined} raw */
export function parseBuildNumber(raw) {
  const trimmed = (raw ?? '').trim();
  if (!trimmed) {
    throw new Error(`${ORG_VAR_NAME} is empty`);
  }
  if (!/^\d+$/.test(trimmed)) {
    throw new Error(`${ORG_VAR_NAME} must be digits only, got: '${trimmed}'`);
  }
  const n = Number(trimmed);
  if (!Number.isSafeInteger(n)) {
    throw new Error(`${ORG_VAR_NAME} out of safe integer range`);
  }
  validateBuildNumber(n);
  return n;
}

/** @param {number} n */
export function validateBuildNumber(n) {
  if (!Number.isInteger(n) || n < 1) {
    throw new Error(`build number must be a positive integer, got: ${n}`);
  }
  if (n >= PLAY_VERSION_CODE_LIMIT) {
    throw new Error(
      `build number ${n} must be below the Play limit of ${PLAY_VERSION_CODE_LIMIT}`,
    );
  }
}

/** @param {string} org */
export function orgVariablePatchUrl(org) {
  if (!org?.trim()) {
    throw new Error('GITHUB_ORG is empty');
  }
  return `https://api.github.com/orgs/${encodeURIComponent(org.trim())}/actions/variables/${ORG_VAR_NAME}`;
}

/**
 * @param {{ org: string, token: string, nextValue: number, fetchFn?: typeof fetch }} opts
 */
export async function bumpOrgBuildNumber({ org, token, nextValue, fetchFn = fetch }) {
  validateBuildNumber(nextValue);
  if (!token?.trim()) {
    throw new Error('GH_ORG_VARIABLES_TOKEN is empty');
  }
  const url = orgVariablePatchUrl(org);
  const res = await fetchFn(url, {
    method: 'PATCH',
    headers: {
      Authorization: `Bearer ${token.trim()}`,
      Accept: 'application/vnd.github+json',
      'X-GitHub-Api-Version': '2022-11-28',
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ value: String(nextValue) }),
  });
  const text = await res.text();
  if (!res.ok) {
    throw new Error(`PATCH ${ORG_VAR_NAME} → ${res.status} ${text.slice(0, 500)}`);
  }
  return nextValue;
}

function parseNextArg(argv) {
  for (let i = 0; i < argv.length; i++) {
    const arg = argv[i];
    if (arg === '--next' && argv[i + 1]) {
      return parseBuildNumber(argv[i + 1]);
    }
    if (arg.startsWith('--next=')) {
      return parseBuildNumber(arg.slice('--next='.length));
    }
  }
  throw new Error('bump requires --next=<integer>');
}

async function main() {
  const mode = process.argv[2];
  if (mode === 'read') {
    const n = parseBuildNumber(process.env.APP_BUILD_NUMBER);
    console.log(String(n));
    return;
  }
  if (mode === 'bump') {
    const next = parseNextArg(process.argv.slice(3));
    const org = process.env.GITHUB_ORG;
    const token = process.env.GH_ORG_VARIABLES_TOKEN;
    await bumpOrgBuildNumber({ org, token, nextValue: next });
    console.error(`reserved next ${ORG_VAR_NAME}=${next}`);
    return;
  }
  throw new Error(`usage: org-build-number.mjs read | bump --next=<integer>`);
}

const isDirectRun =
  process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href;

if (isDirectRun) {
  main().catch((err) => {
    console.error(err.message);
    process.exit(1);
  });
}