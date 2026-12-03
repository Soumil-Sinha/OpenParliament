//
//  api.test.js
//  OpenParliament Server
//
//  End-to-end checks against a running server and a seeded database:
//      npm run db:setup && npm start   (in one terminal)
//      npm test                        (in another)
//

import assert from 'node:assert/strict';
import { randomUUID } from 'node:crypto';
import { test } from 'node:test';

const BASE = process.env.API_URL ?? 'http://localhost:8080';
const device = randomUUID();

async function call(method, path, headers = {}) {
    const response = await fetch(`${BASE}${path}`, { method, headers });
    const text = await response.text();
    return { status: response.status, body: text ? JSON.parse(text) : undefined };
}

test('health reports a connected database', async () => {
    const { status, body } = await call('GET', '/api/health');
    assert.equal(status, 200);
    assert.equal(body.database, 'connected');
});

test('snapshot returns every collection with nested records', async () => {
    const { status, body } = await call('GET', '/api/snapshot');
    assert.equal(status, 200);
    assert.ok(body.mps.length >= 20, `expected at least 20 members, got ${body.mps.length}`);
    assert.ok(body.bills.length >= 12, `expected at least 12 bills, got ${body.bills.length}`);
    assert.ok(body.schemes.length >= 12, `expected at least 12 schemes, got ${body.schemes.length}`);
    assert.ok(body.speeches.length >= 80, `expected at least 80 speeches, got ${body.speeches.length}`);

    const longest = Math.max(...body.mps.map((mp) => mp.attendanceHistory.length));
    assert.equal(longest, 12, 'the dataset covers twelve sessions');
    assert.ok(body.mps.every((mp) => mp.attendanceHistory.length > 0 && mp.attendanceHistory.length <= longest));
    assert.ok(body.mps.some((mp) => mp.house === 'rajya_sabha'), 'both Houses are represented');
    assert.ok(body.bills.every((bill) => bill.stageHistory.length > 0));
    assert.ok(body.schemes.every((scheme) => scheme.years.length > 0));
});

test('member profile nests committees, attendance and engagements', async () => {
    const { status, body } = await call('GET', '/api/mps/mp-bora');
    assert.equal(status, 200);
    assert.equal(body.house, 'rajya_sabha');
    assert.deepEqual(body.committees, ['Standing Committee on Water Resources']);
    assert.equal(body.attendanceHistory.length, 5, 'joined in Monsoon 2024');
    assert.equal(body.attendanceHistory[0].session, 'Monsoon 2024');
    assert.deepEqual(body.engagements, [{ billID: 'bill-water', role: 'sponsor' }]);
});

test('bill detail lists stages in order and its schemes', async () => {
    const { status, body } = await call('GET', '/api/bills/bill-urban');
    assert.equal(status, 200);
    assert.equal(body.stage, 'introduced');
    assert.deepEqual(body.linkedSchemeIDs, ['scheme-rivers', 'scheme-urban']);
    assert.equal(body.keyPoints.length, 4);
});

test('scheme years run oldest first, with optional audit finding', async () => {
    const gig = await call('GET', '/api/schemes/scheme-gig');
    assert.deepEqual(gig.body.years.map((year) => year.label), ['FY25', 'FY26']);
    assert.equal(gig.body.cagFinding, null);

    const health = await call('GET', '/api/schemes/scheme-health');
    assert.equal(health.body.years.length, 5);
    assert.match(health.body.cagFinding.reference, /^CAG Report No\./);
});

test('unknown records return 404', async () => {
    assert.equal((await call('GET', '/api/bills/does-not-exist')).status, 404);
    assert.equal((await call('GET', '/api/mps/does-not-exist')).status, 404);
    assert.equal((await call('GET', '/api/nowhere')).status, 404);
});

test('wrong method returns 405', async () => {
    assert.equal((await call('POST', '/api/bills')).status, 405);
});

test('speeches filter by member and by bill', async () => {
    let { body } = await call('GET', '/api/speeches?mp=mp-raghavan');
    assert.ok(body.length > 0);
    assert.ok(body.every((speech) => speech.mpID === 'mp-raghavan'));

    ({ body } = await call('GET', '/api/speeches?bill=bill-health'));
    assert.ok(body.length >= 5);
    assert.ok(body.every((speech) => speech.billID === 'bill-health'));
    const dates = body.map((speech) => speech.date);
    assert.deepEqual(dates, [...dates].sort().reverse(), 'most recent first');
});

test('full-text search stems words and ranks speeches', async () => {
    const { status, body } = await call('GET', '/api/search?q=floods');
    assert.equal(status, 200);
    assert.ok(body.speeches.length > 0, 'stemmed match on flood/floods');
    assert.ok(body.speeches.every((speech) => typeof speech.rank === 'number' && speech.highlight.length > 0));
    const ranks = body.speeches.map((speech) => speech.rank);
    assert.deepEqual(ranks, [...ranks].sort((a, b) => b - a), 'best match first');
});

test('search spans bills, members and schemes', async () => {
    const water = await call('GET', '/api/search?q=water');
    assert.ok(water.body.bills.some((bill) => bill.id === 'bill-water'));

    const kerala = await call('GET', '/api/search?q=Kerala');
    assert.deepEqual(kerala.body.mps.map((mp) => mp.id).sort(), ['mp-menon', 'mp-raghavan']);

    const nutrition = await call('GET', '/api/search?q=nutrition');
    assert.ok(nutrition.body.schemes.some((scheme) => scheme.id === 'scheme-nutrition'));
});

test('search treats wildcards literally and needs a query', async () => {
    assert.equal((await call('GET', '/api/search')).status, 400);
    assert.equal((await call('GET', '/api/search?q=a')).status, 400);
    const { status, body } = await call('GET', `/api/search?q=${encodeURIComponent('%_%')}`);
    assert.equal(status, 200);
    assert.equal(body.mps.length, 0);
    assert.equal(body.schemes.length, 0);
});

test('follow and unfollow round-trip through the database', async () => {
    const headers = { 'X-Device-ID': device };
    assert.equal((await call('PUT', '/api/follows/bill-dpdp', headers)).status, 204);
    assert.equal((await call('PUT', '/api/follows/bill-dpdp', headers)).status, 204); // idempotent
    let { body } = await call('GET', '/api/follows', headers);
    assert.deepEqual(body.map((row) => row.billID), ['bill-dpdp']);

    const stats = await call('GET', '/api/stats/followers');
    assert.ok(stats.body['bill-dpdp'] >= 1, 'follower count includes this device');
    assert.equal(Object.keys(stats.body).length >= 12, true, 'every bill has a count');

    assert.equal((await call('DELETE', '/api/follows/bill-dpdp', headers)).status, 204);
    ({ body } = await call('GET', '/api/follows', headers));
    assert.equal(body.length, 0);
});

test('following an unknown bill is rejected', async () => {
    const headers = { 'X-Device-ID': device };
    assert.equal((await call('PUT', '/api/follows/bill-nope', headers)).status, 404);
});

test('follow requests need a device id', async () => {
    assert.equal((await call('GET', '/api/follows')).status, 400);
    assert.equal((await call('PUT', '/api/follows/bill-dpdp', { 'X-Device-ID': 'nope' })).status, 400);
});
