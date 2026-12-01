import assert from 'node:assert/strict';
import test from 'node:test';

import {
  ORG_VAR_NAME,
  PLAY_VERSION_CODE_LIMIT,
  bumpOrgBuildNumber,
  orgVariablePatchUrl,
  parseBuildNumber,
  validateBuildNumber,
} from './org-build-number.mjs';

test('parseBuildNumber accepts positive integers', () => {
  assert.equal(parseBuildNumber('84'), 84);
  assert.equal(parseBuildNumber('  100  '), 100);
});

test('parseBuildNumber rejects empty, non-digit, and out of range', () => {
  assert.throws(() => parseBuildNumber(''), new RegExp(`${ORG_VAR_NAME} is empty`));
  assert.throws(() => parseBuildNumber('1.2'), /digits only/);
  assert.throws(() => parseBuildNumber('abc'), /digits only/);
  assert.throws(
    () => parseBuildNumber(String(PLAY_VERSION_CODE_LIMIT)),
    /below the Play limit/,
  );
});

test('validateBuildNumber enforces Play upper bound', () => {
  assert.throws(() => validateBuildNumber(0), /positive integer/);
  assert.throws(
    () => validateBuildNumber(PLAY_VERSION_CODE_LIMIT),
    /below the Play limit/,
  );
});

test('orgVariablePatchUrl encodes org slug', () => {
  assert.equal(
    orgVariablePatchUrl('sambasku'),
    `https://api.github.com/orgs/sambasku/actions/variables/${ORG_VAR_NAME}`,
  );
});

test('bumpOrgBuildNumber PATCHes GitHub API', async () => {
  let captured;
  const fetchFn = async (url, init) => {
    captured = { url, init };
    return { ok: true, text: async () => '' };
  };
  await bumpOrgBuildNumber({
    org: 'sambasku',
    token: 'pat',
    nextValue: 86,
    fetchFn,
  });
  assert.equal(captured.url, orgVariablePatchUrl('sambasku'));
  assert.equal(captured.init.method, 'PATCH');
  assert.match(captured.init.headers.Authorization, /^Bearer pat$/);
  assert.deepEqual(JSON.parse(captured.init.body), { value: '86' });
});

test('bumpOrgBuildNumber surfaces API errors', async () => {
  const fetchFn = async () => ({
    ok: false,
    status: 403,
    text: async () => 'Forbidden',
  });
  await assert.rejects(
    () =>
      bumpOrgBuildNumber({
        org: 'sambasku',
        token: 'pat',
        nextValue: 2,
        fetchFn,
      }),
    /403/,
  );
});