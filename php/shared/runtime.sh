#!/bin/sh
set -eu
if [ -f /etc/alpine-release ]; then
    xargs apk add --no-cache git unzip zip wget icu-data-full imagemagick < /runtime-packages
else
    . /etc/os-release
    case "$VERSION_ID" in
        12) readline=libreadline8 ;;
        13) readline=libreadline8t64 ;;
    esac
    apt-get update
    DEBIAN_FRONTEND=noninteractive xargs apt-get install -y --no-install-recommends git unzip zip wget "$readline" < /runtime-packages
    rm -rf /var/lib/apt/lists/*
fi
rm /runtime-packages
