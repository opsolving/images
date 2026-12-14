#!/bin/sh
set -eu
if [ -f /etc/alpine-release ]; then
    apk add --no-cache libbz2 libffi gdbm libncursesw libuuid readline sqlite-libs xz-libs zlib zstd-libs
else
    . /etc/os-release
    suffix=''
    if [ "$VERSION_ID" = 13 ]; then suffix=t64; fi
    apt-get update
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        libbz2-1.0 libffi8 "libgdbm6$suffix" liblzma5 libncursesw6 "libreadline8$suffix" \
        libsqlite3-0 "libssl3$suffix" libuuid1 libzstd1 zlib1g
    rm -rf /var/lib/apt/lists/*
fi
