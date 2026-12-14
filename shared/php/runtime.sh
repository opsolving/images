#!/bin/sh
set -eu
if [ -f /etc/alpine-release ]; then
    xargs apk add --no-cache git unzip zip wget icu-data-full imagemagick < /runtime-packages
else
    apt-get update
    DEBIAN_FRONTEND=noninteractive xargs apt-get install -y --no-install-recommends git unzip zip wget < /runtime-packages
    rm -rf /var/lib/apt/lists/*
fi
rm /runtime-packages
