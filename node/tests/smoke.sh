#!/usr/bin/env bash
set -euo pipefail
docker run --rm -i --network none --pull=never "$1" sh -eu <<'SCRIPT'
test "$(node -p 'process.versions.node')" = "$NODE_VERSION"
test "$(command -v node)" = /opt/opsolving/node/bin/node
npm --version
npx --version
mkdir -p /tmp/example
echo '{"name":"example","version":"1.0.0"}' > /tmp/example/package.json
echo 'module.exports = 42' > /tmp/example/index.js
echo '{"name":"check","version":"1.0.0","private":true}' > package.json
npm install --offline --no-audit --no-fund /tmp/example
node -e 'require("assert").strictEqual(require("example"), 42)'
SCRIPT
