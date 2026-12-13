#!/bin/bash
# image/workos-access.ts, no Docker: allowlisted users must come out as Factory admins.
# @mastra/factory >= 0.33 lets only an org admin create the project and connect GitHub, and
# WorkOS gives the personal org Factory bootstraps for a new sign-in the default `member` role,
# so without this the deployer cannot finish setup. The allowlist already limits who can sign in
# (and they all get a shell in the local sandbox), so admin adds no reach.
#   test/access_test.sh   (needs node >= 22.6)
cd "$(dirname "$0")/.."
exec node --experimental-strip-types --no-warnings test/access_test.mjs
