// Upstream's package.json pins every @mastra package to one set of versions, and the
// pinned @mastra/factory (0.29.0) is old. @mastra/factory 0.34.0 requires @mastra/core
// 1.89.0 exactly (and code-sdk 1.23.1, auth-workos 1.7.2, platform-workspace 2.0.1), so
// the whole set moves together. Fails the build if upstream's file no longer has these keys.
import { readFileSync, writeFileSync } from 'node:fs';

const bumps = {
  dependencies: {
    '@mastra/auth-workos': '1.7.2',
    '@mastra/code-sdk': '1.23.1',
    '@mastra/core': '1.89.0',
    '@mastra/e2b': '0.19.1',
    '@mastra/factory': '0.34.0',
    '@mastra/libsql': '1.34.0',
    '@mastra/memory': '1.44.0',
    '@mastra/pg': '1.40.1',
    '@mastra/platform-workspace': '2.0.1',
    '@mastra/redis-streams': '0.10.0',
  },
  devDependencies: {
    '@mastra/deployer': '1.89.0',
    mastra: '1.43.0',
  },
};

const pkg = JSON.parse(readFileSync('package.json', 'utf8'));
for (const [section, pins] of Object.entries(bumps)) {
  for (const [name, version] of Object.entries(pins)) {
    if (!(name in (pkg[section] ?? {}))) throw new Error(`bump-deps: upstream ${section} has no ${name}`);
    pkg[section][name] = version;
  }
}
writeFileSync('package.json', JSON.stringify(pkg, null, 2) + '\n');
