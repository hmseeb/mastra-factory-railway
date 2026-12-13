import assert from 'node:assert/strict';
import { restrictWorkosAuth } from '../image/workos-access.ts';

const user = (over = {}) => ({
  id: 'u1', workosId: 'u1', email: 'owner@example.com', metadata: { emailVerified: true },
  memberships: [{ organizationId: 'org_1', status: 'active', role: { slug: 'member' }, roles: [{ slug: 'member' }] }],
  ...over,
});
const make = (u) => {
  const auth = { authenticateToken: async () => u, isOrganizationAdmin: async () => false };
  restrictWorkosAuth(auth, 'owner@example.com');
  return auth;
};
let fail = 0;
const t = async (name, fn) => { try { await fn(); console.log('ok  ', name); } catch (e) { fail = 1; console.log('FAIL', name, '-', e.message); } };

await t('allowlisted user in an existing org gets the admin role', async () => {
  const u = await make(user()).authenticateToken('x');
  assert.equal(u.organizationId, 'org_1');
  assert.equal(u.role, 'admin');
});
await t('provider reports allowlisted user as org admin (first sign-in bootstrap)', async () => {
  assert.equal(await make(user({ memberships: [] })).isOrganizationAdmin('org_new', 'u1'), true);
});
await t('user off the allowlist is still refused', async () => {
  assert.equal(await make(user({ email: 'evil@example.com' })).authenticateToken('x'), null);
});
await t('unverified email is still refused', async () => {
  assert.equal(await make(user({ metadata: { emailVerified: false } })).authenticateToken('x'), null);
});
process.exit(fail);
