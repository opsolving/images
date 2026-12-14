#!/bin/sh
set -eu
version=$1
sha256=$2
curl -fsSL --retry 5 "https://go.dev/dl/go$version.linux-amd64.tar.gz" -o /tmp/go.tgz
echo "$sha256  /tmp/go.tgz" | sha256sum -c -
mkdir /opt/opsolving/go
cd /opt/opsolving/go
tar -xzf /tmp/go.tgz --strip-components=1
rm -rf /tmp/go.tgz test doc
