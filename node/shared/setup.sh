#!/bin/sh
set -eu
if [ -f /etc/alpine-release ]; then
    set -- libstdc++
    case "$NODE_VERSION" in 26.*) set -- "$@" libatomic ;; esac
    apk add --no-cache "$@"
else
    set -- libstdc++6
    case "$NODE_VERSION" in 26.*) set -- "$@" libatomic1 ;; esac
    apt-get update
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends "$@"
    rm -rf /var/lib/apt/lists/*
fi
cd /opt/opsolving/node/bin
ln -s ../lib/node_modules/npm/bin/npm-cli.js npm
ln -s ../lib/node_modules/npm/bin/npx-cli.js npx
