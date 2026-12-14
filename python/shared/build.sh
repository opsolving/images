#!/bin/sh
set -eu
version=$1
sha256=$2
prefix=/opt/opsolving/python
if [ -f /etc/alpine-release ]; then
    apk add --no-cache build-base linux-headers bzip2-dev libffi-dev gdbm-dev \
        ncurses-dev openssl-dev readline-dev sqlite-dev util-linux-dev xz-dev \
        xz zlib-dev zstd-dev
    export CFLAGS="-O2 -std=gnu17 -DTHREAD_STACK_SIZE=0x100000 -fstack-protector-strong"
else
    apt-get update
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        build-essential libbz2-dev libffi-dev libgdbm-dev liblzma-dev libncurses-dev \
        libreadline-dev libsqlite3-dev libssl-dev libzstd-dev pkg-config uuid-dev xz-utils zlib1g-dev
    rm -rf /var/lib/apt/lists/*
fi
curl -fsSL --retry 5 "https://www.python.org/ftp/python/$version/Python-$version.tar.xz" -o python.tar.xz
echo "$sha256  python.tar.xz" | sha256sum -c -
tar -xJf python.tar.xz --strip-components=1
export LDFLAGS="-Wl,-rpath,$prefix/lib -Wl,--strip-all"
./configure --prefix="$prefix" --enable-shared --without-static-libpython \
    --enable-loadable-sqlite-extensions --without-system-libmpdec --with-ensurepip=install
make -s -j"$(nproc)"
make -s install
cd "$prefix/bin"
ln -sf python3 python
ln -sf pip3 pip
ln -sf python3-config python-config
rm -rf /build "$prefix/share/man"
find "$prefix/lib" -type d \( -name test -o -name tests -o -name idle_test -o -name __pycache__ \) -prune -exec rm -rf '{}' +
