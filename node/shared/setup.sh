#!/bin/sh
set -eu
if [ -f /etc/alpine-release ]; then
    apk add --no-cache libstdc++
else
    apt-get update
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends libstdc++6
    rm -rf /var/lib/apt/lists/*
fi
cd /opt/opsolving/node/bin
ln -s ../lib/node_modules/npm/bin/npm-cli.js npm
ln -s ../lib/node_modules/npm/bin/npx-cli.js npx
